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

	try := func() []byte {
		conn, err := net.DialTimeout("tcp", fwd.Addr(), 5*time.Second)
		if err != nil {
			t.Fatal(err)
		}
		defer conn.Close()
		_ = conn.SetDeadline(time.Now().Add(5 * time.Second))
		_, _ = conn.Write([]byte("vless-request"))
		got, _ := io.ReadAll(conn)
		return got
	}
	if got := try(); len(got) != 0 {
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
	// Inside the cooldown the next attempt fails locally: the gateway sees nothing.
	try()
	mu.Lock()
	n := accepted
	mu.Unlock()
	if n != 1 {
		t.Fatalf("gateway saw %d connections, want 1", n)
	}
	fwd.ResetBackoff()
	try()
	mu.Lock()
	n = accepted
	mu.Unlock()
	if n != 2 {
		t.Fatalf("after reset gateway saw %d connections, want 2", n)
	}
}
