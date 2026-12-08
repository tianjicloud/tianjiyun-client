package core

import (
	"bytes"
	"crypto/ecdh"
	"crypto/ed25519"
	"crypto/hpke"
	"crypto/rand"
	"crypto/sha256"
	"encoding/base64"
	"encoding/json"
	"errors"
	"os"
	"path/filepath"
	"testing"
	"time"

	"github.com/metacubex/mihomo/constant"
)

func setSealedTestHome(t *testing.T) string {
	t.Helper()
	home := t.TempDir()
	previous := constant.Path.HomeDir()
	constant.SetHomeDir(home)
	t.Cleanup(func() { constant.SetHomeDir(previous) })
	return home
}

func resetSealedStore(t *testing.T) {
	t.Helper()
	sealedStore.Lock()
	previousKey := append([]byte(nil), sealedStore.cacheKey...)
	previousSessions := sealedStore.sessions
	sealedStore.cacheKey = nil
	sealedStore.sessions = map[string]*sealedSession{}
	sealedStore.Unlock()
	t.Cleanup(func() {
		sealedStore.Lock()
		sealedStore.cacheKey = previousKey
		sealedStore.sessions = previousSessions
		sealedStore.Unlock()
	})
}

func setSealedTestCacheKey(t *testing.T) []byte {
	t.Helper()
	key := bytes.Repeat([]byte{0x42}, sealedCacheKeySize)
	if err := handleSealedSetCacheKey(SealedSetCacheKeyParams{
		Key: base64.RawURLEncoding.EncodeToString(key),
	}); err != nil {
		t.Fatalf("set cache key: %v", err)
	}
	return key
}

// buildSealedOpenRequest returns a live session and the parameters a host
// would send for it. The fixture installs its own signing key.
func buildSealedOpenRequest(t *testing.T, deviceID, profileID, profileYAML string) SealedOpenParams {
	t.Helper()
	fixture := newSealedFixture(t)
	begin := handleSealedBegin()

	pub, err := base64.RawURLEncoding.DecodeString(begin.Pub)
	if err != nil {
		t.Fatalf("decode session pub: %v", err)
	}
	nonce := make([]byte, 16)
	if _, err := rand.Read(nonce); err != nil {
		t.Fatalf("nonce: %v", err)
	}
	host := "example.com"
	ts := int64(1700000000)
	signingInput := sealedSigningInput(host, sealedPath, deviceID, ts, nonce, pub)
	payload, err := json.Marshal(SealedPlaintext{
		Schema:               1,
		Entitlement:          "assured",
		ProfileYAML:          profileYAML,
		SubscriptionUserinfo: "upload=1; download=2; total=3",
		RefreshAfterSeconds:  3600,
		IssuedAt:             1700000000,
	})
	if err != nil {
		t.Fatalf("marshal payload: %v", err)
	}
	envelope := buildSealedTestEnvelope(t, pub, signingInput, gzipBytes(t, payload), 1, fixture.verifyPrivate)
	return SealedOpenParams{
		Session:   begin.Session,
		Host:      host,
		Path:      sealedPath,
		DeviceID:  deviceID,
		TS:        ts,
		Nonce:     base64.RawURLEncoding.EncodeToString(nonce),
		Envelope:  base64.RawURLEncoding.EncodeToString(envelope),
		ProfileID: profileID,
	}
}

func buildSealedTestEnvelope(t *testing.T, recipientPub, signingInput, compressed []byte, keyID byte, signKey ed25519.PrivateKey) []byte {
	t.Helper()
	publicKey, err := ecdh.X25519().NewPublicKey(recipientPub)
	if err != nil {
		t.Fatalf("recipient public key: %v", err)
	}
	dhKey, err := hpke.NewDHKEMPublicKey(publicKey)
	if err != nil {
		t.Fatalf("hpke public key: %v", err)
	}
	enc, sender, err := hpke.NewSender(dhKey, hpke.HKDFSHA256(), hpke.AES256GCM(), []byte(sealedInfo))
	if err != nil {
		t.Fatalf("hpke sender: %v", err)
	}
	aad := sha256.Sum256(signingInput)
	ciphertext, err := sender.Seal(aad[:], compressed)
	if err != nil {
		t.Fatalf("hpke seal: %v", err)
	}
	body := make([]byte, 0, sealedHeaderSize+len(ciphertext))
	body = append(body, sealedMagic...)
	body = append(body, sealedVersion, keyID)
	body = append(body, enc...)
	body = append(body, ciphertext...)
	signed := make([]byte, 0, len(aad)+len(body))
	signed = append(signed, aad[:]...)
	signed = append(signed, body...)
	return append(body, ed25519.Sign(signKey, signed)...)
}

func sealedProfilePath(home, profileID string) string {
	return filepath.Join(home, "profiles", profileID+".tjs")
}

func TestSealedStoreEndToEnd(t *testing.T) {
	home := setSealedTestHome(t)
	resetSealedStore(t)
	setSealedTestCacheKey(t)

	const profileYAML = "proxies:\n" +
		"  - {name: Tokyo-Special, type: trojan, server: example.net, port: 443, password: hunter2-secret}\n" +
		"rules:\n  - MATCH,Tokyo-Special\n"
	const deviceID = "device-abc"
	const profileID = "42"

	result, err := handleSealedOpen(buildSealedOpenRequest(t, deviceID, profileID, profileYAML))
	if err != nil {
		t.Fatalf("open sealed profile: %v", err)
	}
	if result.Entitlement != "assured" || result.RefreshAfterSeconds != 3600 || result.IssuedAt != 1700000000 {
		t.Fatalf("result = %+v", result)
	}
	if result.SubscriptionUserinfo != "upload=1; download=2; total=3" {
		t.Fatalf("subscription userinfo = %q", result.SubscriptionUserinfo)
	}

	path := sealedProfilePath(home, profileID)
	data, err := os.ReadFile(path)
	if err != nil {
		t.Fatalf("read .tjs: %v", err)
	}
	for _, secret := range []string{"Tokyo-Special", "hunter2-secret", "example.net"} {
		if bytes.Contains(data, []byte(secret)) {
			t.Fatalf(".tjs leaks %q", secret)
		}
	}

	got, sealed, err := readProfileSource(path)
	if err != nil {
		t.Fatalf("read profile source: %v", err)
	}
	if !sealed {
		t.Fatal("readProfileSource did not report a sealed source")
	}
	if string(got) != profileYAML {
		t.Fatalf("read back = %q, want %q", got, profileYAML)
	}
}

func TestSealedStoreRejectsTamperedProfile(t *testing.T) {
	home := setSealedTestHome(t)
	resetSealedStore(t)
	setSealedTestCacheKey(t)

	const profileID = "7"
	if _, err := handleSealedOpen(buildSealedOpenRequest(t, "device-abc", profileID, "rules: [MATCH,DIRECT]\n")); err != nil {
		t.Fatalf("open sealed profile: %v", err)
	}
	path := sealedProfilePath(home, profileID)
	data, err := os.ReadFile(path)
	if err != nil {
		t.Fatal(err)
	}
	data[len(data)-1] ^= 0x01
	if err := os.WriteFile(path, data, 0o600); err != nil {
		t.Fatal(err)
	}
	if _, _, err := readProfileSource(path); !errors.Is(err, errSealedDecrypt) {
		t.Fatalf("read tampered .tjs = %v, want decrypt error", err)
	}
}

func TestSealedStoreBindsDeviceAndProfile(t *testing.T) {
	t.Run("device id", func(t *testing.T) {
		home := setSealedTestHome(t)
		resetSealedStore(t)
		setSealedTestCacheKey(t)
		const profileID = "9"
		if _, err := handleSealedOpen(buildSealedOpenRequest(t, "device-abc", profileID, "rules: [MATCH,DIRECT]\n")); err != nil {
			t.Fatal(err)
		}
		path := sealedProfilePath(home, profileID)
		data, err := os.ReadFile(path)
		if err != nil {
			t.Fatal(err)
		}
		data[len(sealedCacheMagic)+1+4] ^= 0xff
		if err := os.WriteFile(path, data, 0o600); err != nil {
			t.Fatal(err)
		}
		if _, _, err := readProfileSource(path); !errors.Is(err, errSealedDecrypt) {
			t.Fatalf("read under a changed device id = %v, want decrypt error", err)
		}
	})

	t.Run("profile id", func(t *testing.T) {
		home := setSealedTestHome(t)
		resetSealedStore(t)
		setSealedTestCacheKey(t)
		const profileID = "9"
		if _, err := handleSealedOpen(buildSealedOpenRequest(t, "device-abc", profileID, "rules: [MATCH,DIRECT]\n")); err != nil {
			t.Fatal(err)
		}
		renamed := sealedProfilePath(home, "10")
		if err := os.Rename(sealedProfilePath(home, profileID), renamed); err != nil {
			t.Fatal(err)
		}
		if _, _, err := readProfileSource(renamed); !errors.Is(err, errSealedDecrypt) {
			t.Fatalf("read under a changed profile id = %v, want decrypt error", err)
		}
	})
}

func TestSealedStoreWithoutCacheKeyWritesNothing(t *testing.T) {
	home := setSealedTestHome(t)
	resetSealedStore(t)
	const profileID = "11"
	params := buildSealedOpenRequest(t, "device-abc", profileID, "rules: [MATCH,DIRECT]\n")

	_, err := handleSealedOpen(params)
	var methodErr *MethodError
	if !errors.As(err, &methodErr) || methodErr.Code != "no_cache_key" {
		t.Fatalf("open without a cache key = %v, want no_cache_key", err)
	}
	if _, statErr := os.Stat(sealedProfilePath(home, profileID)); !os.IsNotExist(statErr) {
		t.Fatalf("stat .tjs = %v, want no file", statErr)
	}
}

func TestSealedStoreSessionIsSingleUseAndExpires(t *testing.T) {
	t.Run("single use", func(t *testing.T) {
		setSealedTestHome(t)
		resetSealedStore(t)
		setSealedTestCacheKey(t)
		params := buildSealedOpenRequest(t, "device-abc", "12", "rules: [MATCH,DIRECT]\n")
		if _, err := handleSealedOpen(params); err != nil {
			t.Fatalf("first open: %v", err)
		}
		_, err := handleSealedOpen(params)
		var methodErr *MethodError
		if !errors.As(err, &methodErr) || methodErr.Code != "session" {
			t.Fatalf("second open = %v, want session error", err)
		}
	})

	t.Run("expiry", func(t *testing.T) {
		setSealedTestHome(t)
		resetSealedStore(t)
		setSealedTestCacheKey(t)
		params := buildSealedOpenRequest(t, "device-abc", "13", "rules: [MATCH,DIRECT]\n")

		sealedStore.Lock()
		sealedStore.sessions[params.Session].expires = sealedStore.sessions[params.Session].expires.Add(-sealedSessionTTL - time.Second)
		sealedStore.Unlock()

		_, err := handleSealedOpen(params)
		var methodErr *MethodError
		if !errors.As(err, &methodErr) || methodErr.Code != "session" {
			t.Fatalf("expired open = %v, want session error", err)
		}
	})
}

func TestSealedStoreEntryPoolDoesNotPersistPlaintext(t *testing.T) {
	home := setSealedTestHome(t)
	resetSealedStore(t)
	setSealedTestCacheKey(t)
	const profileID = "21"

	if _, err := handleSealedOpen(buildSealedOpenRequest(t, "device-abc", profileID, entryPoolProfile)); err != nil {
		t.Fatalf("open sealed profile: %v", err)
	}
	path := sealedProfilePath(home, profileID)

	cfg, err := loadConfig(path)
	if err != nil {
		t.Fatalf("loadConfig(.tjs) = %v", err)
	}
	t.Cleanup(func() { closeUnappliedConfig(cfg) })
	if cfg.Proxies["edge"] == nil || cfg.Proxies["edge"].Type().String() != "URLTest" {
		t.Fatalf("entry pool was not expanded in memory: %#v", cfg.Proxies["edge"])
	}

	entries, err := os.ReadDir(filepath.Join(home, "profiles"))
	if err != nil {
		t.Fatal(err)
	}
	for _, entry := range entries {
		if entry.Name() != profileID+".tjs" {
			t.Fatalf("a second file appeared beside the sealed profile: %s", entry.Name())
		}
	}
	data, err := os.ReadFile(path)
	if err != nil {
		t.Fatal(err)
	}
	if bytes.Contains(data, []byte("edge")) || bytes.Contains(data, []byte(entryPoolKey)) {
		t.Fatal("sealed profile leaked plaintext after a reload")
	}

	reloaded, err := loadConfig(path)
	if err != nil {
		t.Fatalf("second loadConfig(.tjs) = %v", err)
	}
	t.Cleanup(func() { closeUnappliedConfig(reloaded) })
}

func TestSealedProfileBaseCarriesNoCredentials(t *testing.T) {
	home := setSealedTestHome(t)
	resetSealedStore(t)
	setSealedTestCacheKey(t)

	const profileYAML = "proxies:\n" +
		"  - {name: Tokyo-Special, type: trojan, server: example.net, port: 443, password: hunter2-secret}\n" +
		"proxy-providers:\n" +
		"  extra: {type: http, url: 'https://sub.example/s/token-secret', path: ./extra.yaml}\n" +
		"rules:\n  - MATCH,Tokyo-Special\n"
	if _, err := handleSealedOpen(buildSealedOpenRequest(t, "device-abc", "43", profileYAML)); err != nil {
		t.Fatalf("open sealed profile: %v", err)
	}

	base, err := handleGetProfileBase(PathParams{Path: sealedProfilePath(home, "43")})
	if err != nil {
		t.Fatalf("profile base: %v", err)
	}
	encoded, err := json.Marshal(base)
	if err != nil {
		t.Fatal(err)
	}
	for _, secret := range []string{"hunter2-secret", "example.net", "token-secret"} {
		if bytes.Contains(encoded, []byte(secret)) {
			t.Fatalf("profile base hands %q to the host", secret)
		}
	}
}
