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
