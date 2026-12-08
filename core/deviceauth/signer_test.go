package deviceauth

import (
	"bytes"
	"context"
	"crypto"
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"crypto/rsa"
	"crypto/sha256"
	"crypto/x509"
	"crypto/x509/pkix"
	"encoding/pem"
	"errors"
	"io"
	"math/big"
	"net"
	"sync/atomic"
	"testing"
	"time"

	"github.com/metacubex/tls"
)

type testPKI struct {
	caCert     *x509.Certificate
	caKey      *ecdsa.PrivateKey
	caPEM      string
	serverCert tls.Certificate
}

func newTestPKI(t *testing.T) *testPKI {
	t.Helper()
	caKey, err := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	if err != nil {
		t.Fatalf("generate CA key: %v", err)
	}
	caTmpl := &x509.Certificate{
		SerialNumber:          big.NewInt(1),
		Subject:               pkix.Name{CommonName: "Tianji Test CA"},
		NotBefore:             time.Now().Add(-time.Hour),
		NotAfter:              time.Now().Add(24 * time.Hour),
		KeyUsage:              x509.KeyUsageCertSign | x509.KeyUsageCRLSign,
		BasicConstraintsValid: true,
		IsCA:                  true,
	}
	caDER, err := x509.CreateCertificate(rand.Reader, caTmpl, caTmpl, &caKey.PublicKey, caKey)
	if err != nil {
		t.Fatalf("create CA cert: %v", err)
	}
	caCert, err := x509.ParseCertificate(caDER)
	if err != nil {
		t.Fatalf("parse CA cert: %v", err)
	}
	caPEM := string(pem.EncodeToMemory(&pem.Block{Type: "CERTIFICATE", Bytes: caDER}))

	srvKey, err := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	if err != nil {
		t.Fatalf("generate server key: %v", err)
	}
	srvTmpl := &x509.Certificate{
		SerialNumber: big.NewInt(2),
		Subject:      pkix.Name{CommonName: "gw.test.local"},
		DNSNames:     []string{"gw.test.local"},
		IPAddresses:  []net.IP{net.ParseIP("127.0.0.1")},
		NotBefore:    time.Now().Add(-time.Hour),
		NotAfter:     time.Now().Add(24 * time.Hour),
		KeyUsage:     x509.KeyUsageDigitalSignature,
		ExtKeyUsage:  []x509.ExtKeyUsage{x509.ExtKeyUsageServerAuth},
	}
	srvDER, err := x509.CreateCertificate(rand.Reader, srvTmpl, caCert, &srvKey.PublicKey, caKey)
	if err != nil {
		t.Fatalf("create server cert: %v", err)
	}
	return &testPKI{
		caCert: caCert,
		caKey:  caKey,
		caPEM:  caPEM,
		serverCert: tls.Certificate{
			Certificate: [][]byte{srvDER, caDER},
			PrivateKey:  srvKey,
		},
	}
}

func (p *testPKI) issueClientCert(t *testing.T, pub crypto.PublicKey, commonName string) string {
	t.Helper()
	tmpl := &x509.Certificate{
		SerialNumber: big.NewInt(100),
		Subject:      pkix.Name{CommonName: commonName},
		NotBefore:    time.Now().Add(-time.Hour),
		NotAfter:     time.Now().Add(24 * time.Hour),
		KeyUsage:     x509.KeyUsageDigitalSignature,
		ExtKeyUsage:  []x509.ExtKeyUsage{x509.ExtKeyUsageClientAuth},
	}
	der, err := x509.CreateCertificate(rand.Reader, tmpl, p.caCert, pub, p.caKey)
	if err != nil {
		t.Fatalf("issue client cert: %v", err)
	}
	return string(pem.EncodeToMemory(&pem.Block{Type: "CERTIFICATE", Bytes: der}))
}

func startMTLSServer(t *testing.T, pki *testPKI) (string, <-chan *x509.Certificate, func()) {
	t.Helper()
	clientCAs := x509.NewCertPool()
	clientCAs.AddCert(pki.caCert)

	cfg := &tls.Config{
		MinVersion:             tls.VersionTLS13,
		MaxVersion:             tls.VersionTLS13,
		Certificates:           []tls.Certificate{pki.serverCert},
		ClientAuth:             tls.RequireAndVerifyClientCert,
		ClientCAs:              clientCAs,
		SessionTicketsDisabled: true,
	}
	ln, err := tls.Listen("tcp", "127.0.0.1:0", cfg)
	if err != nil {
		t.Fatalf("listen mTLS server: %v", err)
	}
	peerCh := make(chan *x509.Certificate, 4)
	done := make(chan struct{})
	go func() {
		defer close(done)
		for {
			conn, err := ln.Accept()
			if err != nil {
				return
			}
			go func(c net.Conn) {
				defer c.Close()
				tlsConn := c.(*tls.Conn)
				if err := tlsConn.Handshake(); err != nil {
					return
				}
				state := tlsConn.ConnectionState()
				if len(state.PeerCertificates) > 0 {
					peerCh <- state.PeerCertificates[0]
				}
				buf := make([]byte, 64)
				n, err := tlsConn.Read(buf)
				if err != nil && !errors.Is(err, io.EOF) {
					return
				}
				_, _ = tlsConn.Write(append([]byte("ok:"), buf[:n]...))
			}(conn)
		}
	}()
	return ln.Addr().String(), peerCh, func() {
		_ = ln.Close()
		<-done
	}
}

func TestSingleKeyRequestSignAndMihomoMTLSHandshake(t *testing.T) {
	pki := newTestPKI(t)
	addr, peerCh, stop := startMTLSServer(t, pki)
	defer stop()

	deviceKey, err := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	if err != nil {
		t.Fatalf("generate device key: %v", err)
	}
	spkiDER, err := x509.MarshalPKIXPublicKey(&deviceKey.PublicKey)
	if err != nil {
		t.Fatalf("marshal SPKI: %v", err)
	}

	var callbackCalls atomic.Int32
	signer, err := NewP256CallbackSigner(spkiDER, func(digest []byte) ([]byte, error) {
		callbackCalls.Add(1)
		return ecdsa.SignASN1(rand.Reader, deviceKey, digest)
	})
	if err != nil {
		t.Fatalf("NewP256CallbackSigner: %v", err)
	}

	reqInput := []byte("TJ-SUB-1\nGET\nsub.example.net\n/s/token\ndev-1\n1700000000\nnonce\npub")
	reqSig, err := signer.SignMessageSHA256(reqInput)
	if err != nil {
		t.Fatalf("SignMessageSHA256: %v", err)
	}
	reqHash := sha256.Sum256(reqInput)
	if !ecdsa.VerifyASN1(&deviceKey.PublicKey, reqHash[:], reqSig) {
		t.Fatal("subscription request signature did not verify")
	}

	csrDER, err := x509.CreateCertificateRequest(rand.Reader, &x509.CertificateRequest{
		Subject: pkix.Name{CommonName: "dev-1"},
	}, signer)
	if err != nil {
		t.Fatalf("CreateCertificateRequest via callback signer: %v", err)
	}
	csr, err := x509.ParseCertificateRequest(csrDER)
	if err != nil {
		t.Fatalf("parse CSR: %v", err)
	}
	if err := csr.CheckSignature(); err != nil {
		t.Fatalf("CSR signature invalid: %v", err)
	}

	clientCertPEM := pki.issueClientCert(t, csr.PublicKey, "dev-1")

	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	conn, err := DialMTLS(ctx, addr, MTLSConfigOptions{
		ServerName:    "gw.test.local",
		RootCAPEM:     pki.caPEM,
		ClientCertPEM: clientCertPEM,
		Signer:        signer,
	})
	if err != nil {
		t.Fatalf("DialMTLS: %v", err)
	}
	defer conn.Close()

	state := conn.ConnectionState()
	if state.Version != tls.VersionTLS13 {
		t.Fatalf("expected TLS 1.3, got 0x%x", state.Version)
	}
	if _, err := conn.Write([]byte("ping")); err != nil {
		t.Fatalf("write over mTLS: %v", err)
	}
	reply := make([]byte, 32)
	n, err := conn.Read(reply)
	if err != nil && !errors.Is(err, io.EOF) {
		t.Fatalf("read over mTLS: %v", err)
	}
	if string(reply[:n]) != "ok:ping" {
		t.Fatalf("unexpected reply %q", string(reply[:n]))
	}

	select {
	case peer := <-peerCh:
		peerSPKI, err := x509.MarshalPKIXPublicKey(peer.PublicKey)
		if err != nil {
			t.Fatalf("marshal peer SPKI: %v", err)
		}
		if !bytes.Equal(peerSPKI, signer.PublicKeySPKI()) {
			t.Fatal("server observed client cert SPKI != signer SPKI")
		}
	case <-time.After(2 * time.Second):
		t.Fatal("timed out waiting for server peer cert")
	}

	if callbackCalls.Load() < 3 {
		t.Fatalf("expected >= 3 callback invocations (sub + CSR + mTLS), got %d", callbackCalls.Load())
	}
}

func TestSignerRejectsMismatchedCertAndCallbackFailure(t *testing.T) {
	pki := newTestPKI(t)
	addr, _, stop := startMTLSServer(t, pki)
	defer stop()

	keyA, _ := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	keyB, _ := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	spkiA, _ := x509.MarshalPKIXPublicKey(&keyA.PublicKey)

	signerA, err := NewP256CallbackSigner(spkiA, func(digest []byte) ([]byte, error) {
		return ecdsa.SignASN1(rand.Reader, keyA, digest)
	})
	if err != nil {
		t.Fatalf("NewP256CallbackSigner: %v", err)
	}

	certForB := pki.issueClientCert(t, &keyB.PublicKey, "dev-B")
	if _, err := BuildMihomoMTLSConfig(MTLSConfigOptions{
		ServerName:    "gw.test.local",
		RootCAPEM:     pki.caPEM,
		ClientCertPEM: certForB,
		Signer:        signerA,
	}); err == nil {
		t.Fatal("expected error when client cert public key differs from signer")
	}

	failingSigner, err := NewP256CallbackSigner(spkiA, func([]byte) ([]byte, error) {
		return nil, errors.New("keystore locked")
	})
	if err != nil {
		t.Fatalf("NewP256CallbackSigner: %v", err)
	}
	certForA := pki.issueClientCert(t, &keyA.PublicKey, "dev-A")
	ctx, cancel := context.WithTimeout(context.Background(), 3*time.Second)
	defer cancel()
	if _, err := DialMTLS(ctx, addr, MTLSConfigOptions{
		ServerName:    "gw.test.local",
		RootCAPEM:     pki.caPEM,
		ClientCertPEM: certForA,
		Signer:        failingSigner,
	}); err == nil {
		t.Fatal("expected handshake failure when signer callback returns error")
	}
}

func TestNewP256CallbackSignerRejectsNonP256(t *testing.T) {
	rsaKey, err := rsa.GenerateKey(rand.Reader, 2048)
	if err != nil {
		t.Fatalf("generate RSA key: %v", err)
	}
	spki, err := x509.MarshalPKIXPublicKey(&rsaKey.PublicKey)
	if err != nil {
		t.Fatalf("marshal RSA SPKI: %v", err)
	}
	if _, err := NewP256CallbackSigner(spki, func(d []byte) ([]byte, error) {
		return nil, nil
	}); err == nil {
		t.Fatal("expected non-P256 key to be rejected")
	}
}
