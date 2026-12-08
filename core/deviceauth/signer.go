package deviceauth

import (
	"bytes"
	"context"
	"crypto"
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/sha256"
	"crypto/x509"
	"encoding/pem"
	"errors"
	"fmt"
	"io"
	"net"

	"github.com/metacubex/mihomo/component/ca"
	"github.com/metacubex/tls"
)

type DigestCallback func(digest []byte) ([]byte, error)

type CallbackSigner struct {
	pub        *ecdsa.PublicKey
	spki       []byte
	signDigest DigestCallback
}

func NewP256CallbackSigner(spkiDER []byte, signDigest DigestCallback) (*CallbackSigner, error) {
	if len(spkiDER) == 0 {
		return nil, errors.New("deviceauth: empty public key SPKI")
	}
	if signDigest == nil {
		return nil, errors.New("deviceauth: nil sign callback")
	}
	parsed, err := x509.ParsePKIXPublicKey(spkiDER)
	if err != nil {
		return nil, fmt.Errorf("deviceauth: parse SPKI: %w", err)
	}
	ecPub, ok := parsed.(*ecdsa.PublicKey)
	if !ok || ecPub.Curve != elliptic.P256() {
		return nil, errors.New("deviceauth: public key must be ECDSA P-256")
	}
	canonicalSPKI, err := x509.MarshalPKIXPublicKey(ecPub)
	if err != nil {
		return nil, fmt.Errorf("deviceauth: marshal canonical SPKI: %w", err)
	}
	return &CallbackSigner{
		pub:        ecPub,
		spki:       canonicalSPKI,
		signDigest: signDigest,
	}, nil
}

func (s *CallbackSigner) Public() crypto.PublicKey {
	return s.pub
}

func (s *CallbackSigner) PublicKeySPKI() []byte {
	out := make([]byte, len(s.spki))
	copy(out, s.spki)
	return out
}

func (s *CallbackSigner) Sign(_ io.Reader, digest []byte, opts crypto.SignerOpts) ([]byte, error) {
	if opts != nil && opts.HashFunc() != crypto.SHA256 {
		return nil, fmt.Errorf("deviceauth: unsupported hash %v", opts.HashFunc())
	}
	if len(digest) != sha256.Size {
		return nil, fmt.Errorf("deviceauth: expected %d-byte SHA-256 digest, got %d", sha256.Size, len(digest))
	}
	sig, err := s.signDigest(digest)
	if err != nil {
		return nil, fmt.Errorf("deviceauth: callback sign failed: %w", err)
	}
	if len(sig) == 0 {
		return nil, errors.New("deviceauth: callback returned empty signature")
	}
	return sig, nil
}

func (s *CallbackSigner) SignMessageSHA256(message []byte) ([]byte, error) {
	sum := sha256.Sum256(message)
	return s.Sign(nil, sum[:], crypto.SHA256)
}

type MTLSConfigOptions struct {
	ServerName        string
	RootCAPEM         string
	ClientCertChain   [][]byte
	ClientCertPEM     string
	Signer            crypto.Signer
	DisableSessionRes bool
}

func BuildMihomoMTLSConfig(opt MTLSConfigOptions) (*tls.Config, error) {
	if opt.Signer == nil {
		return nil, errors.New("deviceauth: nil signer")
	}
	chainDER, err := resolveCertChainDER(opt.ClientCertChain, opt.ClientCertPEM)
	if err != nil {
		return nil, err
	}
	leaf, err := x509.ParseCertificate(chainDER[0])
	if err != nil {
		return nil, fmt.Errorf("deviceauth: parse client leaf certificate: %w", err)
	}
	if err := verifyLeafMatchesSigner(leaf, opt.Signer); err != nil {
		return nil, err
	}
	baseTLS := &tls.Config{
		ServerName:             opt.ServerName,
		MinVersion:             tls.VersionTLS13,
		MaxVersion:             tls.VersionTLS13,
		SessionTicketsDisabled: true,
	}
	tlsCfg, err := ca.GetTLSConfig(ca.Option{
		TLSConfig: baseTLS,
		ZeroTrust: true,
	})
	if err != nil {
		return nil, fmt.Errorf("deviceauth: build base tls config: %w", err)
	}
	if opt.RootCAPEM != "" {
		pool := x509.NewCertPool()
		if !pool.AppendCertsFromPEM([]byte(opt.RootCAPEM)) {
			return nil, errors.New("deviceauth: invalid RootCAPEM")
		}
		tlsCfg.RootCAs = pool
	}
	clientCert := &tls.Certificate{
		Certificate: chainDER,
		PrivateKey:  opt.Signer,
		Leaf:        leaf,
	}
	tlsCfg.GetClientCertificate = func(*tls.CertificateRequestInfo) (*tls.Certificate, error) {
		return clientCert, nil
	}
	return tlsCfg, nil
}

func DialMTLS(ctx context.Context, addr string, opt MTLSConfigOptions) (*tls.Conn, error) {
	tlsCfg, err := BuildMihomoMTLSConfig(opt)
	if err != nil {
		return nil, err
	}
	rawConn, err := (&net.Dialer{}).DialContext(ctx, "tcp", addr)
	if err != nil {
		return nil, err
	}
	tlsConn := tls.Client(rawConn, tlsCfg)
	if err := tlsConn.HandshakeContext(ctx); err != nil {
		_ = rawConn.Close()
		return nil, err
	}
	return tlsConn, nil
}

func resolveCertChainDER(rawChain [][]byte, pemChain string) ([][]byte, error) {
	if len(rawChain) > 0 {
		out := make([][]byte, len(rawChain))
		for i, der := range rawChain {
			out[i] = append([]byte(nil), der...)
		}
		return out, nil
	}
	if pemChain == "" {
		return nil, errors.New("deviceauth: missing client certificate chain")
	}
	var chain [][]byte
	rest := []byte(pemChain)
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
		return nil, errors.New("deviceauth: no CERTIFICATE blocks in ClientCertPEM")
	}
	return chain, nil
}

func verifyLeafMatchesSigner(leaf *x509.Certificate, signer crypto.Signer) error {
	leafSPKI, err := x509.MarshalPKIXPublicKey(leaf.PublicKey)
	if err != nil {
		return fmt.Errorf("deviceauth: marshal leaf SPKI: %w", err)
	}
	signerSPKI, err := x509.MarshalPKIXPublicKey(signer.Public())
	if err != nil {
		return fmt.Errorf("deviceauth: marshal signer SPKI: %w", err)
	}
	if !bytes.Equal(leafSPKI, signerSPKI) {
		return errors.New("deviceauth: client leaf public key does not match signer")
	}
	return nil
}
