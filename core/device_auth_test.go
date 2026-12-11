package core

import (
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"crypto/x509"
	"crypto/x509/pkix"
	"encoding/pem"
	"math/big"
	"net"
	"strconv"
	"testing"
	"time"

	"github.com/metacubex/mihomo/config"
)

func setTestDeviceAuth(t *testing.T) {
	t.Helper()
	key, _ := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	tmpl := &x509.Certificate{
		SerialNumber: big.NewInt(1),
		Subject:      pkix.Name{CommonName: "dv-test"},
		NotBefore:    time.Now().Add(-time.Hour),
		NotAfter:     time.Now().Add(time.Hour),
	}
	der, err := x509.CreateCertificate(rand.Reader, tmpl, tmpl, &key.PublicKey, key)
	if err != nil {
		t.Fatal(err)
	}
	deviceAuthReg.Lock()
	deviceAuthReg.certChainPEM = pem.EncodeToMemory(&pem.Block{Type: "CERTIFICATE", Bytes: der})
	deviceAuthReg.sign = func(d []byte) ([]byte, error) { return ecdsa.SignASN1(rand.Reader, key, d) }
	deviceAuthReg.Unlock()
	t.Cleanup(deviceAuthReg.clear)
}

func TestRewriteDeviceAuthProxies(t *testing.T) {
	setTestDeviceAuth(t)
	raw := &config.RawConfig{Proxy: []map[string]any{
		{"name": "assured", "type": "vless", "server": "198.51.100.9", "port": 443, "uuid": "x", deviceAuthField: true},
		{"name": "plain", "type": "vless", "server": "203.0.113.1", "port": 443, "uuid": "y"},
	}}
	if err := rewriteDeviceAuthProxies(raw); err != nil {
		t.Fatal(err)
	}

	assured := raw.Proxy[0]
	if assured["server"] != "127.0.0.1" {
		t.Fatalf("server = %v, want loopback", assured["server"])
	}
	if assured["port"] == 443 {
		t.Fatal("port was not rewritten to the forwarder")
	}
	if _, ok := assured[deviceAuthField]; ok {
		t.Fatal("device-auth marker was not stripped")
	}
	if raw.Proxy[1]["server"] != "203.0.113.1" {
		t.Fatal("a plain node must be left untouched")
	}

	addr := net.JoinHostPort(assured["server"].(string), strconv.Itoa(assured["port"].(int)))
	conn, err := net.DialTimeout("tcp", addr, 2*time.Second)
	if err != nil {
		t.Fatalf("forwarder is not listening on the rewritten port: %v", err)
	}
	conn.Close()
}

func TestRewriteWithoutCertificateLeavesNodes(t *testing.T) {
	deviceAuthReg.clear()
	raw := &config.RawConfig{Proxy: []map[string]any{
		{"name": "assured", "type": "vless", "server": "198.51.100.9", "port": 443, deviceAuthField: true},
	}}
	if err := rewriteDeviceAuthProxies(raw); err != nil {
		t.Fatal(err)
	}
	if raw.Proxy[0]["server"] != "198.51.100.9" {
		t.Fatal("without a certificate the node must stay pointed at the gateway")
	}
	if _, ok := raw.Proxy[0][deviceAuthField]; !ok {
		t.Fatal("the marker must remain so a later reload can rewrite it")
	}
}

func TestRewriteClosesStaleForwarders(t *testing.T) {
	setTestDeviceAuth(t)
	first := &config.RawConfig{Proxy: []map[string]any{
		{"name": "a", "type": "vless", "server": "198.51.100.9", "port": 443, deviceAuthField: true},
	}}
	if err := rewriteDeviceAuthProxies(first); err != nil {
		t.Fatal(err)
	}
	stale := net.JoinHostPort(first.Proxy[0]["server"].(string), strconv.Itoa(first.Proxy[0]["port"].(int)))

	second := &config.RawConfig{Proxy: []map[string]any{
		{"name": "b", "type": "vless", "server": "198.51.100.10", "port": 443, deviceAuthField: true},
	}}
	if err := rewriteDeviceAuthProxies(second); err != nil {
		t.Fatal(err)
	}
	if _, err := net.DialTimeout("tcp", stale, 500*time.Millisecond); err == nil {
		t.Fatal("the forwarder for the dropped gateway should have been closed")
	}
}
