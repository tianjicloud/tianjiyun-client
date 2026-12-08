package deviceauth

import (
	"bytes"
	"context"
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"crypto/tls"
	"crypto/x509"
	"crypto/x509/pkix"
	"encoding/pem"
	"math/big"
	"net"
	"strings"
	"testing"
	"time"
)

type testCA struct {
	cert *x509.Certificate
	key  *ecdsa.PrivateKey
	der  []byte
}

func newCA(t *testing.T, cn string) testCA {
	t.Helper()
	key, err := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	if err != nil {
		t.Fatal(err)
	}
	tmpl := &x509.Certificate{
		SerialNumber:          big.NewInt(1),
		Subject:               pkix.Name{CommonName: cn},
		NotBefore:             time.Now().Add(-time.Hour),
		NotAfter:              time.Now().Add(time.Hour),
		IsCA:                  true,
		KeyUsage:              x509.KeyUsageCertSign,
		BasicConstraintsValid: true,
	}
	der, err := x509.CreateCertificate(rand.Reader, tmpl, tmpl, &key.PublicKey, key)
	if err != nil {
		t.Fatal(err)
	}
	cert, _ := x509.ParseCertificate(der)
	return testCA{cert: cert, key: key, der: der}
}

func (ca testCA) issue(t *testing.T, tmpl *x509.Certificate, pub any) []byte {
	t.Helper()
	der, err := x509.CreateCertificate(rand.Reader, tmpl, ca.cert, pub, ca.key)
	if err != nil {
		t.Fatal(err)
	}
	return der
}

func (ca testCA) pool() *x509.CertPool {
	p := x509.NewCertPool()
	p.AddCert(ca.cert)
	return p
}

func pemCert(der []byte) []byte {
	return pem.EncodeToMemory(&pem.Block{Type: "CERTIFICATE", Bytes: der})
}

func TestHandshakeMutualAuthAndPassthrough(t *testing.T) {
	serverCA := newCA(t, "server-ca")
	deviceCA := newCA(t, "device-ca")

	// Server leaf: wildcard *.divinations.top, signed by the server CA.
	serverKey, _ := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	serverDER := serverCA.issue(t, &x509.Certificate{
		SerialNumber: big.NewInt(2),
		Subject:      pkix.Name{CommonName: "gateway"},
		DNSNames:     []string{"*.divinations.top"},
		NotBefore:    time.Now().Add(-time.Hour),
		NotAfter:     time.Now().Add(time.Hour),
		KeyUsage:     x509.KeyUsageDigitalSignature,
		ExtKeyUsage:  []x509.ExtKeyUsage{x509.ExtKeyUsageServerAuth},
	}, &serverKey.PublicKey)

	// Device leaf: signed by the device CA, key held only by the test signer.
	deviceKey, _ := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	deviceDER := deviceCA.issue(t, &x509.Certificate{
		SerialNumber: big.NewInt(3),
		Subject:      pkix.Name{CommonName: "dv_test"},
		NotBefore:    time.Now().Add(-time.Hour),
		NotAfter:     time.Now().Add(time.Hour),
		KeyUsage:     x509.KeyUsageDigitalSignature,
		ExtKeyUsage:  []x509.ExtKeyUsage{x509.ExtKeyUsageClientAuth},
	}, &deviceKey.PublicKey)

	ln, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	defer ln.Close()

	type result struct {
		sni      string
		clientCN string
		echo     []byte
		err      error
	}
	done := make(chan result, 1)
	go func() {
		conn, aerr := ln.Accept()
		if aerr != nil {
			done <- result{err: aerr}
			return
		}
		srv := tls.Server(conn, &tls.Config{
			MinVersion: tls.VersionTLS13,
			Certificates: []tls.Certificate{{
				Certificate: [][]byte{serverDER},
				PrivateKey:  serverKey,
			}},
			ClientAuth: tls.RequireAndVerifyClientCert,
			ClientCAs:  deviceCA.pool(),
		})
		if herr := srv.Handshake(); herr != nil {
			done <- result{err: herr}
			return
		}
		st := srv.ConnectionState()
		buf := make([]byte, 5)
		srv.Read(buf)
		srv.Write(buf)
		srv.Close()
		done <- result{
			sni:      st.ServerName,
			clientCN: st.PeerCertificates[0].Subject.CommonName,
			echo:     buf,
		}
	}()

	raw, err := net.Dial("tcp", ln.Addr().String())
	if err != nil {
		t.Fatal(err)
	}

	cfg := Config{
		CertChainPEM: pemCert(deviceDER),
		Sign: func(digest []byte) ([]byte, error) {
			return ecdsa.SignASN1(rand.Reader, deviceKey, digest)
		},
		RootCAs: serverCA.pool(),
	}
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	conn, err := Handshake(ctx, raw, cfg)
	if err != nil {
		t.Fatalf("client handshake: %v", err)
	}
	defer conn.Close()

	if v := conn.ConnectionState().Version; v != tls.VersionTLS13 {
		t.Fatalf("version = %x, want TLS 1.3", v)
	}
	if _, err := conn.Write([]byte("hello")); err != nil {
		t.Fatal(err)
	}
	reply := make([]byte, 5)
	conn.Read(reply)

	res := <-done
	if res.err != nil {
		t.Fatalf("server: %v", res.err)
	}
	if res.clientCN != "dv_test" {
		t.Fatalf("client cert CN = %q, want dv_test", res.clientCN)
	}
	if !strings.HasSuffix(res.sni, ".divinations.top") {
		t.Fatalf("SNI = %q, want *.divinations.top", res.sni)
	}
	if !bytes.Equal(reply, []byte("hello")) {
		t.Fatalf("echo = %q, want hello", reply)
	}
}

func TestRandomSNIShape(t *testing.T) {
	seen := map[string]bool{}
	for i := 0; i < 200; i++ {
		sni, err := RandomSNI("divinations.top", nil)
		if err != nil {
			t.Fatal(err)
		}
		label, suffix, ok := strings.Cut(sni, ".")
		if !ok || suffix != "divinations.top" {
			t.Fatalf("bad sni %q", sni)
		}
		if len(label) < 8 || len(label) > 12 {
			t.Fatalf("label %q length %d out of 8-12", label, len(label))
		}
		for _, r := range label {
			if !strings.ContainsRune(sniAlphabet, r) {
				t.Fatalf("label %q has non-alnum %q", label, r)
			}
		}
		seen[label] = true
	}
	if len(seen) < 100 {
		t.Fatalf("labels not random enough: %d uniques", len(seen))
	}
}

func TestNilSignerRejected(t *testing.T) {
	_, err := Config{CertChainPEM: []byte("x")}.TLSConfig()
	if err == nil {
		t.Fatal("expected error for nil signer")
	}
}
