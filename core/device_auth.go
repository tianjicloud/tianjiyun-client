package core

import (
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"encoding/base64"
	"fmt"
	"math/big"
	"net"
	"strconv"
	"sync"

	"core/deviceauth"

	"github.com/metacubex/mihomo/config"
	"github.com/metacubex/mihomo/log"
)

const deviceAuthField = "tianji-device-auth"

// DeviceAuthSetParams carries the device certificate and, where the key is
// exportable, the raw P-256 scalar the outer mTLS layer signs with; an empty
// cert clears the state. A hardware key's signing callback is not yet wired.
type DeviceAuthSetParams struct {
	CertChainPem string `json:"certChainPem"`
	PrivateKey   string `json:"privateKey"`
}

type deviceAuthState struct {
	sync.Mutex
	certChainPEM []byte
	sign         deviceauth.Signer
	forwarders   map[string]*deviceauth.Forwarder
	locals       map[string]string
}

var deviceAuthReg = &deviceAuthState{
	forwarders: map[string]*deviceauth.Forwarder{},
	locals:     map[string]string{},
}

func handleSetDeviceAuth(params DeviceAuthSetParams) error {
	if params.CertChainPem == "" {
		deviceAuthReg.clear()
		return nil
	}
	raw, err := decodeScalar(params.PrivateKey)
	if err != nil {
		return &MethodError{Code: "invalid_arguments", Message: "private key must be a base64 P-256 scalar"}
	}
	priv := new(ecdsa.PrivateKey)
	priv.Curve = elliptic.P256()
	priv.D = new(big.Int).SetBytes(raw)
	priv.X, priv.Y = priv.Curve.ScalarBaseMult(raw)
	sign := func(digest []byte) ([]byte, error) { return ecdsa.SignASN1(rand.Reader, priv, digest) }

	cfg := deviceauth.Config{CertChainPEM: []byte(params.CertChainPem), Sign: sign}
	if _, err := cfg.TLSConfig(); err != nil {
		return &MethodError{Code: "invalid_arguments", Message: "device certificate: " + err.Error()}
	}
	deviceAuthReg.Lock()
	deviceAuthReg.certChainPEM = []byte(params.CertChainPem)
	deviceAuthReg.sign = sign
	deviceAuthReg.Unlock()
	return nil
}

func decodeScalar(s string) ([]byte, error) {
	if b, err := base64.StdEncoding.DecodeString(s); err == nil && len(b) > 0 {
		return b, nil
	}
	return base64.RawURLEncoding.DecodeString(s)
}

func (s *deviceAuthState) config() (deviceauth.Config, bool) {
	s.Lock()
	defer s.Unlock()
	if len(s.certChainPEM) == 0 || s.sign == nil {
		return deviceauth.Config{}, false
	}
	return deviceauth.Config{CertChainPEM: s.certChainPEM, Sign: s.sign}, true
}

func (s *deviceAuthState) clear() {
	s.Lock()
	defer s.Unlock()
	s.certChainPEM = nil
	s.sign = nil
	s.closeLocked(nil)
}

func (s *deviceAuthState) closeLocked(keep map[string]bool) {
	for addr, fwd := range s.forwarders {
		if keep[addr] {
			continue
		}
		_ = fwd.Close()
		delete(s.forwarders, addr)
		delete(s.locals, addr)
	}
}

// localFor returns the loopback address a gateway dial is rewritten to,
// starting the forwarder on first use and reusing it afterwards.
func (s *deviceAuthState) localFor(gateway string, cfg deviceauth.Config) (string, error) {
	s.Lock()
	defer s.Unlock()
	if local, ok := s.locals[gateway]; ok {
		return local, nil
	}
	fwd, err := deviceauth.NewForwarder(gateway, cfg)
	if err != nil {
		return "", err
	}
	s.forwarders[gateway] = fwd
	s.locals[gateway] = fwd.Addr()
	return fwd.Addr(), nil
}

// rewriteDeviceAuthProxies points every assured node at a local device-auth
// forwarder, so the inner protocol dials loopback plaintext while the tunnel to
// the gateway runs under the device certificate. Forwarders for gateways the
// new config no longer uses are closed.
func rewriteDeviceAuthProxies(raw *config.RawConfig) error {
	gateways := map[string]bool{}
	for _, proxy := range raw.Proxy {
		if truthyField(proxy[deviceAuthField]) {
			gateways[proxyAddr(proxy)] = true
		}
	}
	if len(gateways) == 0 {
		deviceAuthReg.Lock()
		deviceAuthReg.closeLocked(nil)
		deviceAuthReg.Unlock()
		return nil
	}

	cfg, ok := deviceAuthReg.config()
	if !ok {
		log.Warnln("assured nodes present but no device certificate; leaving them unrewritten")
		return nil
	}

	deviceAuthReg.Lock()
	deviceAuthReg.closeLocked(gateways)
	deviceAuthReg.Unlock()

	for _, proxy := range raw.Proxy {
		if !truthyField(proxy[deviceAuthField]) {
			continue
		}
		local, err := deviceAuthReg.localFor(proxyAddr(proxy), cfg)
		if err != nil {
			return fmt.Errorf("device-auth forwarder: %w", err)
		}
		host, portStr, err := net.SplitHostPort(local)
		if err != nil {
			return err
		}
		port, _ := strconv.Atoi(portStr)
		proxy["server"] = host
		proxy["port"] = port
		delete(proxy, deviceAuthField)
	}
	return nil
}

func proxyAddr(proxy map[string]any) string {
	return net.JoinHostPort(fmt.Sprint(proxy["server"]), fmt.Sprint(proxy["port"]))
}

func truthyField(v any) bool {
	switch t := v.(type) {
	case bool:
		return t
	case string:
		return t == "true" || t == "1"
	default:
		return false
	}
}
