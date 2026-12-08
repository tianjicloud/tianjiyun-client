// Package deviceauth builds the outer device-certificate mTLS layer the assured
// line wraps around VLESS; the device key stays behind the Signer (FFI).
package deviceauth

import (
	"context"
	"crypto"
	crand "crypto/rand"
	"crypto/tls"
	"crypto/x509"
	"encoding/pem"
	"errors"
	"fmt"
	"io"
	"net"
)

const defaultSNISuffix = "divinations.top"

const sniAlphabet = "abcdefghijklmnopqrstuvwxyz0123456789"

// Signer signs the TLS 1.3 CertificateVerify digest, which arrives already
// hashed: sign it as-is (ECDSA over the digest, ASN.1 DER), never hash again.
type Signer func(digest []byte) ([]byte, error)

type Config struct {
	CertChainPEM []byte
	Sign         Signer
	RootCAs      *x509.CertPool
	SNISuffix    string
	RandSource   io.Reader
}

type certSigner struct {
	pub  crypto.PublicKey
	sign Signer
}

func (s certSigner) Public() crypto.PublicKey { return s.pub }

func (s certSigner) Sign(_ io.Reader, digest []byte, _ crypto.SignerOpts) ([]byte, error) {
	return s.sign(digest)
}

func (c Config) clientCertificate() (tls.Certificate, error) {
	if c.Sign == nil {
		return tls.Certificate{}, errors.New("deviceauth: nil signer")
	}
	var chain [][]byte
	rest := c.CertChainPEM
	for {
		var block *pem.Block
		block, rest = pem.Decode(rest)
		if block == nil {
			break
		}
		if block.Type == "CERTIFICATE" {
			chain = append(chain, block.Bytes)
		}
	}
	if len(chain) == 0 {
		return tls.Certificate{}, errors.New("deviceauth: no certificate in chain")
	}
	leaf, err := x509.ParseCertificate(chain[0])
	if err != nil {
		return tls.Certificate{}, fmt.Errorf("deviceauth: parse leaf: %w", err)
	}
	return tls.Certificate{
		Certificate: chain,
		PrivateKey:  certSigner{pub: leaf.PublicKey, sign: c.Sign},
		Leaf:        leaf,
	}, nil
}

func (c Config) sniSuffix() string {
	if c.SNISuffix == "" {
		return defaultSNISuffix
	}
	return c.SNISuffix
}

func RandomSNI(suffix string, r io.Reader) (string, error) {
	if r == nil {
		r = crand.Reader
	}
	pick := make([]byte, 13)
	if _, err := io.ReadFull(r, pick); err != nil {
		return "", err
	}
	n := 8 + int(pick[0]%5)
	label := make([]byte, n)
	for i := 0; i < n; i++ {
		label[i] = sniAlphabet[int(pick[i+1])%len(sniAlphabet)]
	}
	return string(label) + "." + suffix, nil
}

// TLSConfig is TLS 1.3 only with the device cert as client cert and resumption
// disabled, because resumed or 0-RTT sessions must not skip re-authorization.
func (c Config) TLSConfig() (*tls.Config, error) {
	cert, err := c.clientCertificate()
	if err != nil {
		return nil, err
	}
	sni, err := RandomSNI(c.sniSuffix(), c.RandSource)
	if err != nil {
		return nil, err
	}
	return &tls.Config{
		MinVersion:             tls.VersionTLS13,
		MaxVersion:             tls.VersionTLS13,
		ServerName:             sni,
		RootCAs:                c.RootCAs,
		Certificates:           []tls.Certificate{cert},
		SessionTicketsDisabled: true,
	}, nil
}

func Client(rawConn net.Conn, c Config) (*tls.Conn, error) {
	cfg, err := c.TLSConfig()
	if err != nil {
		return nil, err
	}
	return tls.Client(rawConn, cfg), nil
}

func Handshake(ctx context.Context, rawConn net.Conn, c Config) (*tls.Conn, error) {
	conn, err := Client(rawConn, c)
	if err != nil {
		rawConn.Close()
		return nil, err
	}
	if err := conn.HandshakeContext(ctx); err != nil {
		conn.Close()
		return nil, err
	}
	return conn, nil
}
