package deviceauth

import (
	"bytes"
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"crypto/tls"
	"crypto/x509"
	"crypto/x509/pkix"
	"io"
	"math/big"
	"net"
	"sync"
	"sync/atomic"
	"testing"
	"time"
)

func TestForwarderTunnelsThroughDeviceAuth(t *testing.T) {
	serverCA := newCA(t, "server-ca")
	deviceCA := newCA(t, "device-ca")

	serverKey, _ := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	serverDER := serverCA.issue(t, &x509.Certificate{
		SerialNumber: big.NewInt(2),
		DNSNames:     []string{"*.divinations.top"},
		NotBefore:    time.Now().Add(-time.Hour),
		NotAfter:     time.Now().Add(time.Hour),
		KeyUsage:     x509.KeyUsageDigitalSignature,
		ExtKeyUsage:  []x509.ExtKeyUsage{x509.ExtKeyUsageServerAuth},
	}, &serverKey.PublicKey)

	deviceKey, _ := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	deviceDER := deviceCA.issue(t, &x509.Certificate{
		SerialNumber: big.NewInt(3),
		Subject:      pkix.Name{CommonName: "dv_test"},
		NotBefore:    time.Now().Add(-time.Hour),
		NotAfter:     time.Now().Add(time.Hour),
		KeyUsage:     x509.KeyUsageDigitalSignature,
		ExtKeyUsage:  []x509.ExtKeyUsage{x509.ExtKeyUsageClientAuth},
	}, &deviceKey.PublicKey)

	// Stand-in gateway: requires a client cert, then echoes (the "inner protocol").
	gate, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	defer gate.Close()
	go func() {
		for {
			raw, aerr := gate.Accept()
			if aerr != nil {
				return
			}
			srv := tls.Server(raw, &tls.Config{
				MinVersion:   tls.VersionTLS13,
				Certificates: []tls.Certificate{{Certificate: [][]byte{serverDER}, PrivateKey: serverKey}},
				ClientAuth:   tls.RequireAndVerifyClientCert,
				ClientCAs:    deviceCA.pool(),
			})
			go func() { _, _ = io.Copy(srv, srv) }()
		}
	}()

	fwd, err := NewForwarder(gate.Addr().String(), Config{
		CertChainPEM: pemCert(deviceDER),
		Sign:         func(d []byte) ([]byte, error) { return ecdsa.SignASN1(rand.Reader, deviceKey, d) },
		RootCAs:      serverCA.pool(),
	})
	if err != nil {
		t.Fatal(err)
	}
	defer fwd.Close()

	conn, err := net.DialTimeout("tcp", fwd.Addr(), 5*time.Second)
	if err != nil {
		t.Fatal(err)
	}
	defer conn.Close()

	msg := []byte("inner-vless-bytes")
	if _, err := conn.Write(msg); err != nil {
		t.Fatal(err)
	}
	got := make([]byte, len(msg))
	if _, err := io.ReadFull(conn, got); err != nil {
		t.Fatalf("read echo: %v", err)
	}
	if !bytes.Equal(got, msg) {
		t.Fatalf("echo = %q, want %q", got, msg)
	}
}

func TestNewForwarderRejectsBadConfig(t *testing.T) {
	if _, err := NewForwarder("127.0.0.1:1", Config{CertChainPEM: []byte("x")}); err == nil {
		t.Fatal("expected error for config without a signer")
	}
}

// A renewed certificate must reach new gateway connections without restarting
// the forwarder; this is how the hourly renewal takes effect.
func TestForwarderReadsRenewedCertificate(t *testing.T) {
	serverCA := newCA(t, "server-ca")
	deviceCA := newCA(t, "device-ca")
	serverKey, _ := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	serverDER := serverCA.issue(t, &x509.Certificate{
		SerialNumber: big.NewInt(2),
		DNSNames:     []string{"*.divinations.top"},
		NotBefore:    time.Now().Add(-time.Hour),
		NotAfter:     time.Now().Add(time.Hour),
		KeyUsage:     x509.KeyUsageDigitalSignature,
		ExtKeyUsage:  []x509.ExtKeyUsage{x509.ExtKeyUsageServerAuth},
	}, &serverKey.PublicKey)
	deviceKey, _ := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	issue := func(serial int64) []byte {
		return deviceCA.issue(t, &x509.Certificate{
			SerialNumber: big.NewInt(serial),
			Subject:      pkix.Name{CommonName: "dv_test"},
			NotBefore:    time.Now().Add(-time.Hour),
			NotAfter:     time.Now().Add(time.Hour),
			KeyUsage:     x509.KeyUsageDigitalSignature,
			ExtKeyUsage:  []x509.ExtKeyUsage{x509.ExtKeyUsageClientAuth},
		}, &deviceKey.PublicKey)
	}

	gate, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	defer gate.Close()
	serials := make(chan string, 4)
	go func() {
		for {
			raw, aerr := gate.Accept()
			if aerr != nil {
				return
			}
			srv := tls.Server(raw, &tls.Config{
				MinVersion:   tls.VersionTLS13,
				Certificates: []tls.Certificate{{Certificate: [][]byte{serverDER}, PrivateKey: serverKey}},
				ClientAuth:   tls.RequireAndVerifyClientCert,
				ClientCAs:    deviceCA.pool(),
			})
			go func() {
				if srv.Handshake() == nil {
					serials <- srv.ConnectionState().PeerCertificates[0].SerialNumber.String()
				}
				_, _ = io.Copy(srv, srv)
			}()
		}
	}()

	sign := func(d []byte) ([]byte, error) { return ecdsa.SignASN1(rand.Reader, deviceKey, d) }
	current := Config{CertChainPEM: pemCert(issue(3)), Sign: sign, RootCAs: serverCA.pool()}
	var mu sync.Mutex
	source := func() (Config, bool) {
		mu.Lock()
		defer mu.Unlock()
		return current, true
	}
	fwd, err := NewForwarderWithSource(gate.Addr().String(), current, source)
	if err != nil {
		t.Fatal(err)
	}
	defer fwd.Close()

	roundTrip := func() string {
		conn, err := net.DialTimeout("tcp", fwd.Addr(), 5*time.Second)
		if err != nil {
			t.Fatal(err)
		}
		defer conn.Close()
		if _, err := conn.Write([]byte("x")); err != nil {
			t.Fatal(err)
		}
		if _, err := io.ReadFull(conn, make([]byte, 1)); err != nil {
			t.Fatalf("read echo: %v", err)
		}
		select {
		case s := <-serials:
			return s
		case <-time.After(5 * time.Second):
			t.Fatal("gateway saw no client certificate")
			return ""
		}
	}
	if got := roundTrip(); got != "3" {
		t.Fatalf("first serial = %s, want 3", got)
	}
	mu.Lock()
	current.CertChainPEM = pemCert(issue(4))
	mu.Unlock()
	if got := roundTrip(); got != "4" {
		t.Fatalf("renewed serial = %s, want 4", got)
	}
}

// A refusing gateway answers through its decoy web server; the forwarder must
// back off instead of letting the client retry it in a tight loop.
func TestForwarderBacksOffOnDecoyReply(t *testing.T) {
	oldBase := backoffBase
	backoffBase = 300 * time.Millisecond
	t.Cleanup(func() { backoffBase = oldBase })

	serverCA := newCA(t, "server-ca")
	deviceCA := newCA(t, "device-ca")
	serverKey, _ := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	serverDER := serverCA.issue(t, &x509.Certificate{
		SerialNumber: big.NewInt(2),
		DNSNames:     []string{"*.divinations.top"},
		NotBefore:    time.Now().Add(-time.Hour),
		NotAfter:     time.Now().Add(time.Hour),
		KeyUsage:     x509.KeyUsageDigitalSignature,
		ExtKeyUsage:  []x509.ExtKeyUsage{x509.ExtKeyUsageServerAuth},
	}, &serverKey.PublicKey)
	deviceKey, _ := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	deviceDER := deviceCA.issue(t, &x509.Certificate{
		SerialNumber: big.NewInt(3),
		Subject:      pkix.Name{CommonName: "dv_test"},
		NotBefore:    time.Now().Add(-time.Hour),
		NotAfter:     time.Now().Add(time.Hour),
		KeyUsage:     x509.KeyUsageDigitalSignature,
		ExtKeyUsage:  []x509.ExtKeyUsage{x509.ExtKeyUsageClientAuth},
	}, &deviceKey.PublicKey)

	gate, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	defer gate.Close()
	var mu sync.Mutex
	accepted := 0
	go func() {
		for {
			raw, aerr := gate.Accept()
			if aerr != nil {
				return
			}
			mu.Lock()
			accepted++
			mu.Unlock()
			srv := tls.Server(raw, &tls.Config{
				MinVersion:   tls.VersionTLS13,
				Certificates: []tls.Certificate{{Certificate: [][]byte{serverDER}, PrivateKey: serverKey}},
				ClientAuth:   tls.RequireAndVerifyClientCert,
				ClientCAs:    deviceCA.pool(),
			})
			go func() {
				_, _ = srv.Read(make([]byte, 64))
				_, _ = srv.Write([]byte("HTTP/1.1 400 Bad Request\r\n\r\n"))
				_ = srv.Close()
			}()
		}
	}()

	events := make(chan BackoffEvent, 4)
	fwd, err := NewForwarder(gate.Addr().String(), Config{
		CertChainPEM: pemCert(deviceDER),
		Sign:         func(d []byte) ([]byte, error) { return ecdsa.SignASN1(rand.Reader, deviceKey, d) },
		RootCAs:      serverCA.pool(),
	})
	if err != nil {
		t.Fatal(err)
	}
	fwd.OnBackoff = func(e BackoffEvent) { events <- e }
	defer fwd.Close()

	try := func() ([]byte, error) {
		conn, err := net.DialTimeout("tcp", fwd.Addr(), 5*time.Second)
		if err != nil {
			return nil, err
		}
		defer conn.Close()
		_ = conn.SetDeadline(time.Now().Add(5 * time.Second))
		if _, err := conn.Write([]byte("vless-request")); err != nil {
			return nil, err
		}
		return io.ReadAll(conn)
	}
	got, err := try()
	if err != nil {
		t.Fatal(err)
	}
	if len(got) != 0 {
		t.Fatalf("decoy bytes leaked to the client: %q", got)
	}
	select {
	case e := <-events:
		if e != BackoffStarted {
			t.Fatalf("event = %v, want started", e)
		}
	case <-time.After(5 * time.Second):
		t.Fatal("no backoff event")
	}
	if fwd.backoff.Allow() {
		t.Fatal("a decoy reply must start a cooldown")
	}

	// A new connection during the cooldown waits it out instead of being
	// dropped, then reaches the gateway.
	done := make(chan error, 1)
	go func() {
		_, err := try()
		done <- err
	}()
	time.Sleep(75 * time.Millisecond)
	mu.Lock()
	n := accepted
	mu.Unlock()
	if n != 1 {
		t.Fatalf("gateway saw %d connections during the cooldown, want 1", n)
	}
	select {
	case err := <-done:
		if err != nil {
			t.Fatal(err)
		}
	case <-time.After(5 * time.Second):
		t.Fatal("queued connection did not run after the cooldown")
	}
	mu.Lock()
	n = accepted
	mu.Unlock()
	if n != 2 {
		t.Fatalf("after the cooldown gateway saw %d connections, want 2", n)
	}
	fwd.ResetBackoff()
}

// gatewayPKI bundles the certificates a stand-in gateway and a forwarder need.
type gatewayPKI struct {
	serverCA  testCA
	deviceCA  testCA
	serverKey *ecdsa.PrivateKey
	deviceKey *ecdsa.PrivateKey
	serverDER []byte
	deviceDER []byte
}

func newGatewayPKI(t *testing.T) gatewayPKI {
	t.Helper()
	serverCA := newCA(t, "server-ca")
	deviceCA := newCA(t, "device-ca")
	serverKey, _ := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	serverDER := serverCA.issue(t, &x509.Certificate{
		SerialNumber: big.NewInt(2),
		DNSNames:     []string{"*.divinations.top"},
		NotBefore:    time.Now().Add(-time.Hour),
		NotAfter:     time.Now().Add(time.Hour),
		KeyUsage:     x509.KeyUsageDigitalSignature,
		ExtKeyUsage:  []x509.ExtKeyUsage{x509.ExtKeyUsageServerAuth},
	}, &serverKey.PublicKey)
	deviceKey, _ := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	deviceDER := deviceCA.issue(t, &x509.Certificate{
		SerialNumber: big.NewInt(3),
		Subject:      pkix.Name{CommonName: "dv_test"},
		NotBefore:    time.Now().Add(-time.Hour),
		NotAfter:     time.Now().Add(time.Hour),
		KeyUsage:     x509.KeyUsageDigitalSignature,
		ExtKeyUsage:  []x509.ExtKeyUsage{x509.ExtKeyUsageClientAuth},
	}, &deviceKey.PublicKey)
	return gatewayPKI{
		serverCA:  serverCA,
		deviceCA:  deviceCA,
		serverKey: serverKey,
		deviceKey: deviceKey,
		serverDER: serverDER,
		deviceDER: deviceDER,
	}
}

func (g gatewayPKI) serverTLS() *tls.Config {
	return &tls.Config{
		MinVersion:   tls.VersionTLS13,
		Certificates: []tls.Certificate{{Certificate: [][]byte{g.serverDER}, PrivateKey: g.serverKey}},
		ClientAuth:   tls.RequireAndVerifyClientCert,
		ClientCAs:    g.deviceCA.pool(),
	}
}

func (g gatewayPKI) forwarderConfig() Config {
	return Config{
		CertChainPEM: pemCert(g.deviceDER),
		Sign:         func(d []byte) ([]byte, error) { return ecdsa.SignASN1(rand.Reader, g.deviceKey, d) },
		RootCAs:      g.serverCA.pool(),
	}
}

// The gateway shedding the first two sessions right after the handshake must
// not trip the whole-device backoff; the forwarder retries the same local
// connection with replay until the third session serves it.
func TestForwarderRetriesRateLimitedHandshake(t *testing.T) {
	pki := newGatewayPKI(t)
	gate, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	defer gate.Close()

	var mu sync.Mutex
	accepted := 0
	go func() {
		for {
			raw, aerr := gate.Accept()
			if aerr != nil {
				return
			}
			mu.Lock()
			accepted++
			which := accepted
			mu.Unlock()
			go func() {
				srv := tls.Server(raw, pki.serverTLS())
				if srv.Handshake() != nil {
					_ = srv.Close()
					return
				}
				if which <= 2 {
					_ = srv.Close()
					return
				}
				_, _ = io.Copy(srv, srv)
			}()
		}
	}()

	fwd, err := NewForwarder(gate.Addr().String(), pki.forwarderConfig())
	if err != nil {
		t.Fatal(err)
	}
	defer fwd.Close()

	events := make(chan BackoffEvent, 4)
	fwd.OnBackoff = func(e BackoffEvent) { events <- e }

	conn, err := net.DialTimeout("tcp", fwd.Addr(), 5*time.Second)
	if err != nil {
		t.Fatal(err)
	}
	defer conn.Close()
	_ = conn.SetDeadline(time.Now().Add(15 * time.Second))
	msg := []byte("vless-request-body")
	if _, err := conn.Write(msg); err != nil {
		t.Fatal(err)
	}
	got := make([]byte, len(msg))
	if _, err := io.ReadFull(conn, got); err != nil {
		t.Fatalf("read echo: %v", err)
	}
	if !bytes.Equal(got, msg) {
		t.Fatalf("echo = %q, want %q", got, msg)
	}

	select {
	case e := <-events:
		t.Fatalf("rate-limit closes must not back off, got event %v", e)
	default:
	}
	if fwd.backoff.Allow() == false {
		t.Fatal("a rate-limit shed must not cool the whole device down")
	}
	mu.Lock()
	total := accepted
	mu.Unlock()
	if total != 3 {
		t.Fatalf("gateway saw %d connections, want 3", total)
	}
}

// 600 local connections against a slow gateway: at most maxConcurrentAssured
// reach the gateway at once and the rest wait their turn instead of failing.
func TestForwarderQueuesBeyondConcurrencyCap(t *testing.T) {
	pki := newGatewayPKI(t)
	gate, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	defer gate.Close()

	var mu sync.Mutex
	inFlight, peak := 0, 0
	go func() {
		for {
			raw, aerr := gate.Accept()
			if aerr != nil {
				return
			}
			go func() {
				srv := tls.Server(raw, pki.serverTLS())
				if srv.Handshake() != nil {
					_ = srv.Close()
					return
				}
				mu.Lock()
				inFlight++
				if inFlight > peak {
					peak = inFlight
				}
				mu.Unlock()
				defer func() {
					mu.Lock()
					inFlight--
					mu.Unlock()
					_ = srv.Close()
				}()
				buf := make([]byte, 1)
				if _, rerr := io.ReadFull(srv, buf); rerr != nil {
					return
				}
				time.Sleep(150 * time.Millisecond)
				_, _ = srv.Write(buf)
			}()
		}
	}()

	fwd, err := NewForwarder(gate.Addr().String(), pki.forwarderConfig())
	if err != nil {
		t.Fatal(err)
	}
	defer fwd.Close()

	const total = 600
	var wg sync.WaitGroup
	var failed int64
	for i := 0; i < total; i++ {
		wg.Add(1)
		go func() {
			defer wg.Done()
			conn, derr := net.DialTimeout("tcp", fwd.Addr(), 10*time.Second)
			if derr != nil {
				atomic.AddInt64(&failed, 1)
				return
			}
			defer conn.Close()
			_ = conn.SetDeadline(time.Now().Add(30 * time.Second))
			if _, werr := conn.Write([]byte{42}); werr != nil {
				atomic.AddInt64(&failed, 1)
				return
			}
			b := make([]byte, 1)
			if _, rerr := io.ReadFull(conn, b); rerr != nil || b[0] != 42 {
				atomic.AddInt64(&failed, 1)
			}
		}()
	}
	wg.Wait()

	if n := atomic.LoadInt64(&failed); n != 0 {
		t.Fatalf("%d of %d connections failed", n, total)
	}
	mu.Lock()
	got := peak
	mu.Unlock()
	if got > maxConcurrentAssured {
		t.Fatalf("peak in-flight = %d, want <= %d", got, maxConcurrentAssured)
	}
	if got < 2 {
		t.Fatalf("peak in-flight = %d, expected concurrent sessions", got)
	}
}

// A gateway that never answers (dial fails) must eventually trip the
// whole-device backoff once the failure streak has no success behind it.
func TestForwarderFailsAfterPersistentNetworkErrors(t *testing.T) {
	oldDelays := assuredNetworkRetryDelays
	oldLimit := assuredNetworkFailureLimit
	assuredNetworkRetryDelays = nil
	assuredNetworkFailureLimit = 3
	t.Cleanup(func() {
		assuredNetworkRetryDelays = oldDelays
		assuredNetworkFailureLimit = oldLimit
	})

	pki := newGatewayPKI(t)
	dead, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	deadAddr := dead.Addr().String()
	_ = dead.Close()

	fwd, err := NewForwarder(deadAddr, pki.forwarderConfig())
	if err != nil {
		t.Fatal(err)
	}
	defer fwd.Close()

	events := make(chan BackoffEvent, 4)
	fwd.OnBackoff = func(e BackoffEvent) { events <- e }

	for i := 0; i < assuredNetworkFailureLimit; i++ {
		conn, derr := net.DialTimeout("tcp", fwd.Addr(), 5*time.Second)
		if derr != nil {
			t.Fatal(derr)
		}
		_ = conn.SetDeadline(time.Now().Add(5 * time.Second))
		_, _ = conn.Write([]byte("x"))
		_, _ = io.ReadAll(conn)
		_ = conn.Close()
	}

	select {
	case e := <-events:
		if e != BackoffStarted {
			t.Fatalf("event = %v, want started", e)
		}
	case <-time.After(5 * time.Second):
		t.Fatal("persistent network failures did not back off")
	}
	if fwd.backoff.Allow() {
		t.Fatal("a persistent network failure streak must cool down")
	}
}
