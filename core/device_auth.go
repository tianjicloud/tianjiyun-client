package core

import (
	"context"
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"encoding/base64"
	"errors"
	"fmt"
	"math/big"
	"net"
	"strconv"
	"sync"
	"sync/atomic"

	"core/deviceauth"

	"github.com/metacubex/mihomo/adapter/outboundgroup"
	"github.com/metacubex/mihomo/component/dialer"
	"github.com/metacubex/mihomo/config"
	"github.com/metacubex/mihomo/log"
	"github.com/metacubex/mihomo/tunnel"
)

const deviceAuthField = "tianji-device-auth"

// DeviceAuthSetParams carries the device certificate and its key: either the
// raw P-256 scalar of an exportable key, or the alias of a platform keystore
// key the registered DeviceSigner signs with. An empty cert clears the state.
type DeviceAuthSetParams struct {
	CertChainPem string `json:"certChainPem"`
	PrivateKey   string `json:"privateKey"`
	KeyAlias     string `json:"keyAlias"`
	// ResetBackoff lets a refused gateway be tried again at once (network
	// change, app foreground, a manual node test). A changed certificate
	// resets it regardless.
	ResetBackoff bool `json:"resetBackoff"`
}

// DeviceSigner signs a TLS 1.3 CertificateVerify digest with a platform key
// that never leaves its keystore (Android Keystore): the digest arrives
// already hashed and must be signed as-is, returning an ASN.1 DER signature.
type DeviceSigner interface {
	SignDigest(alias string, digest []byte) ([]byte, error)
}

var platformSigner atomic.Pointer[DeviceSigner]

// SetDeviceSigner registers the platform signer; nil unregisters it.
func SetDeviceSigner(s DeviceSigner) {
	if s == nil {
		platformSigner.Store(nil)
		return
	}
	platformSigner.Store(&s)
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

func init() {
	deviceauth.Logf = log.Warnln
	outboundgroup.FallbackSwitchHook = notifyFallbackSwitch
	deviceauth.DialContext = func(ctx context.Context, network, address string) (net.Conn, error) {
		return dialer.DialContext(ctx, network, address)
	}
}

func handleSetDeviceAuth(params DeviceAuthSetParams) error {
	if params.CertChainPem == "" {
		deviceAuthReg.clear()
		return nil
	}
	var bindCertificate func(string, []byte) error
	var sign deviceauth.Signer
	switch {
	case params.PrivateKey != "":
		raw, err := decodeScalar(params.PrivateKey)
		if err != nil {
			return &MethodError{Code: "invalid_arguments", Message: "private key must be a base64 P-256 scalar"}
		}
		priv := new(ecdsa.PrivateKey)
		priv.Curve = elliptic.P256()
		priv.D = new(big.Int).SetBytes(raw)
		priv.X, priv.Y = priv.Curve.ScalarBaseMult(raw)
		sign = func(digest []byte) ([]byte, error) { return ecdsa.SignASN1(rand.Reader, priv, digest) }
	case params.KeyAlias != "":
		signer := platformSigner.Load()
		if signer == nil {
			return &MethodError{Code: "signer_unavailable", Message: "no platform signer registered"}
		}
		if binder, ok := (*signer).(interface{ BindCertificate(string, []byte) error }); ok {
			bindCertificate = binder.BindCertificate
		}
		alias := params.KeyAlias
		sign = func(digest []byte) ([]byte, error) {
			current := platformSigner.Load()
			if current == nil {
				return nil, errors.New("deviceauth: platform signer unregistered")
			}
			return (*current).SignDigest(alias, digest)
		}
	default:
		return &MethodError{Code: "invalid_arguments", Message: "privateKey or keyAlias is required"}
	}

	cfg := deviceauth.Config{CertChainPEM: []byte(params.CertChainPem), Sign: sign}
	tlsConfig, err := cfg.TLSConfig()
	if err != nil {
		return &MethodError{Code: "invalid_arguments", Message: "device certificate: " + err.Error()}
	}
	deviceAuthReg.Lock()
	if bindCertificate != nil {
		if err := bindCertificate(params.KeyAlias, tlsConfig.Certificates[0].Leaf.RawSubjectPublicKeyInfo); err != nil {
			deviceAuthReg.Unlock()
			return &MethodError{Code: "device_key_invalid", Message: err.Error()}
		}
	}
	changed := string(deviceAuthReg.certChainPEM) != params.CertChainPem
	deviceAuthReg.certChainPEM = []byte(params.CertChainPem)
	deviceAuthReg.sign = sign
	if changed || params.ResetBackoff {
		for _, fwd := range deviceAuthReg.forwarders {
			fwd.ResetBackoff()
		}
	}
	deviceAuthReg.Unlock()
	return nil
}

// resetDeviceAuthBackoff lets every assured gateway be tried again at once.
func resetDeviceAuthBackoff() {
	deviceAuthReg.Lock()
	defer deviceAuthReg.Unlock()
	for _, fwd := range deviceAuthReg.forwarders {
		fwd.ResetBackoff()
	}
}

// notifyDeviceAuthBackoff tells the app an assured gateway keeps refusing
// ("failing": check the certificate) or that retries stopped with no fallback
// group to take over ("unavailable": ask the user to switch nodes).
func notifyDeviceAuthBackoff(event deviceauth.BackoffEvent) {
	switch event {
	case deviceauth.BackoffStarted:
		log.Warnln("[DeviceAuth] assured gateway refused this device, backing off")
		sendMessage(DeviceAuthMessage, "failing")
		go testAssuredFallbacks()
	case deviceauth.BackoffGaveUp:
		log.Warnln("[DeviceAuth] assured gateway kept refusing for %s, retries stopped", deviceauth.BackoffGiveUp)
		if !assuredOnBackup() {
			sendMessage(DeviceAuthMessage, "unavailable")
		}
	case deviceauth.BackoffRecovered:
		log.Warnln("[DeviceAuth] assured gateway accepted this device again")
		sendMessage(DeviceAuthMessage, "recovered")
	}
}

// heldFallbacks returns the groups that pair an assured line with an ordinary
// one; only those are configured to switch on streaks.
func heldFallbacks() []*outboundgroup.Fallback {
	var groups []*outboundgroup.Fallback
	for _, proxy := range tunnel.Proxies() {
		if group, ok := proxy.Adapter().(*outboundgroup.Fallback); ok && group.Holding() {
			groups = append(groups, group)
		}
	}
	return groups
}

// testAssuredFallbacks starts the failure count now instead of at the group's
// next periodic test: the forwarder accepts every local dial, so the group
// itself never sees one fail.
func testAssuredFallbacks() {
	testFallbacks(heldFallbacks())
}

func testFallbacks(groups []*outboundgroup.Fallback) {
	for _, group := range groups {
		for _, pd := range group.Providers() {
			pd.HealthCheck()
		}
	}
}

// forgetAssuredFailures lets the assured lines be judged on a new network and
// returns their groups.
func forgetAssuredFailures() []*outboundgroup.Fallback {
	resetDeviceAuthBackoff()
	groups := heldFallbacks()
	for _, group := range groups {
		group.NetworkChanged()
	}
	return groups
}

func assuredOnBackup() bool {
	for _, group := range heldFallbacks() {
		if group.OnBackup() {
			return true
		}
	}
	return false
}

func notifyFallbackSwitch(group, now string, backup bool) {
	log.Warnln("[DeviceAuth] %s switched to %s, backup=%t", group, now, backup)
	if backup {
		sendMessage(DeviceAuthMessage, "fallback")
	} else {
		sendMessage(DeviceAuthMessage, "restored")
	}
}

type DeviceAuthStatus struct {
	// Unavailable: some assured gateway stopped retrying and no fallback group
	// took over; the app shows the switch-node prompt and the next reset tries
	// again.
	Unavailable bool `json:"unavailable"`
}

func handleDeviceAuthStatus() DeviceAuthStatus {
	if assuredOnBackup() {
		return DeviceAuthStatus{}
	}
	deviceAuthReg.Lock()
	defer deviceAuthReg.Unlock()
	for _, fwd := range deviceAuthReg.forwarders {
		if fwd.Unavailable() {
			return DeviceAuthStatus{Unavailable: true}
		}
	}
	return DeviceAuthStatus{}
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
	if signer := platformSigner.Load(); signer != nil {
		if closer, ok := (*signer).(interface{ Close() }); ok {
			closer.Close()
		}
	}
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
	fwd, err := deviceauth.NewForwarderWithSource(gateway, cfg, s.config)
	if err != nil {
		return "", err
	}
	fwd.OnBackoff = notifyDeviceAuthBackoff
	fwd.OnSuspect = func() { go testAssuredFallbacks() }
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
