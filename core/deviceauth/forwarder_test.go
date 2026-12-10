package deviceauth

import (
	"bytes"
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"crypto/tls"
	"crypto/x509"
	"crypto/x509/pkix"
	"errors"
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

// 600 local connections against a slow gateway: at most maxConcurrentAssured
// reach the gateway at once and the rest wait their turn instead of failing.
func TestForwarderQueuesBeyondConcurrencyCap(t *testing.T) {
	resetAssuredLimits()
	t.Cleanup(resetAssuredLimits)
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

// A TPM signs one digest at a time, so a burst of connections must not pile up
// past the gateway's limit of 32 handshakes in flight from one IP.
func TestForwarderCapsHandshakesForSlowSigner(t *testing.T) {
	resetAssuredLimits()
	t.Cleanup(resetAssuredLimits)
	const gatewayLimit, total = 32, 100
	pki := newGatewayPKI(t)
	gate, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	defer gate.Close()

	var inFlight, refused atomic.Int64
	go func() {
		for {
			raw, aerr := gate.Accept()
			if aerr != nil {
				return
			}
			if inFlight.Add(1) > gatewayLimit {
				inFlight.Add(-1)
				refused.Add(1)
				_ = raw.Close()
				continue
			}
			go func() {
				srv := tls.Server(raw, pki.serverTLS())
				defer srv.Close()
				herr := srv.Handshake()
				inFlight.Add(-1)
				if herr == nil {
					_, _ = io.Copy(srv, srv)
				}
			}()
		}
	}()

	cfg := pki.forwarderConfig()
	var tpm sync.Mutex
	sign := cfg.Sign
	cfg.Sign = func(d []byte) ([]byte, error) {
		tpm.Lock()
		defer tpm.Unlock()
		time.Sleep(15 * time.Millisecond)
		return sign(d)
	}
	fwd, err := NewForwarder(gate.Addr().String(), cfg)
	if err != nil {
		t.Fatal(err)
	}
	defer fwd.Close()

	var wg sync.WaitGroup
	var failed atomic.Int64
	for i := 0; i < total; i++ {
		wg.Add(1)
		go func() {
			defer wg.Done()
			conn, derr := net.DialTimeout("tcp", fwd.Addr(), 10*time.Second)
			if derr != nil {
				failed.Add(1)
				return
			}
			defer conn.Close()
			_ = conn.SetDeadline(time.Now().Add(20 * time.Second))
			b := []byte{42}
			if _, werr := conn.Write(b); werr != nil {
				failed.Add(1)
				return
			}
			if _, rerr := io.ReadFull(conn, b); rerr != nil {
				failed.Add(1)
			}
		}()
	}
	wg.Wait()
	if f, r := failed.Load(), refused.Load(); f != 0 || r != 0 {
		t.Fatalf("failed=%d refused by the gateway=%d, want 0 and 0", f, r)
	}
}

// A success that lands after an outage verdict was read must invalidate it, so
// a connection that just recovered the line is not backed off by a stale one.
func TestNetworkFailuresSuccessInvalidatesOutage(t *testing.T) {
	oldLimit := assuredNetworkFailureLimit
	oldAfter := assuredNetworkFailureAfter
	assuredNetworkFailureLimit = 2
	assuredNetworkFailureAfter = 0
	t.Cleanup(func() {
		assuredNetworkFailureLimit = oldLimit
		assuredNetworkFailureAfter = oldAfter
	})

	var n networkFailures
	if outage, _ := n.failed(); outage {
		t.Fatal("one failure is not an outage")
	}
	outage, gen := n.failed()
	if !outage {
		t.Fatal("the streak should be an outage")
	}
	if !n.stillFailing(gen) {
		t.Fatal("with no success the verdict must stand")
	}
	n.succeeded()
	if n.stillFailing(gen) {
		t.Fatal("a success must invalidate an in-flight outage verdict")
	}
	if outage, _ := n.failed(); outage {
		t.Fatal("after a success the streak restarts")
	}
}

// A gateway that never answers (dial fails) must eventually trip the
// whole-device backoff once the failure streak has no success behind it.
func TestForwarderFailsAfterPersistentNetworkErrors(t *testing.T) {
	oldDelays := assuredNetworkRetryDelays
	oldLimit := assuredNetworkFailureLimit
	oldAfter := assuredNetworkFailureAfter
	assuredNetworkRetryDelays = nil
	assuredNetworkFailureLimit = 3
	assuredNetworkFailureAfter = 0
	t.Cleanup(func() {
		assuredNetworkRetryDelays = oldDelays
		assuredNetworkFailureLimit = oldLimit
		assuredNetworkFailureAfter = oldAfter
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

	// OnBackoff is not set here: assigning it after the listener started
	// would race with handle under -race.
	deadline := time.Now().Add(5 * time.Second)
	for fwd.backoff.Allow() {
		if time.Now().After(deadline) {
			t.Fatal("a persistent network failure streak must cool down")
		}
		time.Sleep(10 * time.Millisecond)
	}
}

func TestForwarderSuspectsAStalledHandshake(t *testing.T) {
	pki := newGatewayPKI(t)
	gate, err := tls.Listen("tcp", "127.0.0.1:0", pki.serverTLS())
	if err != nil {
		t.Fatal(err)
	}
	defer gate.Close()
	go func() {
		for {
			conn, err := gate.Accept()
			if err != nil {
				return
			}
			go func() { _, _ = io.Copy(io.Discard, conn); conn.Close() }()
		}
	}()

	stalled := make(chan struct{})
	cfg := pki.forwarderConfig()
	cfg.Sign = func([]byte) ([]byte, error) { <-stalled; return nil, errors.New("released") }
	ln, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	suspects := make(chan struct{}, 8)
	// Built by hand so OnSuspect is in place before the listener starts.
	fwd := &Forwarder{
		gateAddr:  gate.Addr().String(),
		source:    func() (Config, bool) { return cfg, true },
		ln:        ln,
		OnSuspect: func() { suspects <- struct{}{} },
	}
	go fwd.serve()
	defer fwd.Close()
	for i := 0; i < 4; i++ {
		conn, err := net.Dial("tcp", fwd.Addr())
		if err != nil {
			t.Fatal(err)
		}
		defer conn.Close()
	}
	select {
	case <-suspects:
	case <-time.After(suspectAfter + 5*time.Second):
		t.Error("a handshake that never finished raised no suspicion")
	}
	time.Sleep(200 * time.Millisecond)
	if len(suspects) != 0 {
		t.Errorf("%d more within suspectEvery, want one for the whole burst", len(suspects))
	}
	close(stalled)
	for len(assuredSlotChannel()) != 0 {
		time.Sleep(5 * time.Millisecond)
	}
}
