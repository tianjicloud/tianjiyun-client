package core

import (
	"bytes"
	"compress/gzip"
	"crypto/ecdh"
	"crypto/ed25519"
	"crypto/hpke"
	"crypto/rand"
	"crypto/sha256"
	"encoding/base64"
	"errors"
	"strings"
	"testing"
)

const sealedTestTimestamp = 1700000000

type sealedFixture struct {
	t             *testing.T
	host          string
	path          string
	deviceID      string
	ts            int64
	nonce         []byte
	pub           []byte
	signingInput  []byte
	recipient     *ecdh.PrivateKey
	verifyPrivate ed25519.PrivateKey
	keyID         byte
}

func newSealedFixture(t *testing.T) *sealedFixture {
	t.Helper()

	verifyPublic, verifyPrivate, err := ed25519.GenerateKey(rand.Reader)
	if err != nil {
		t.Fatalf("generate verify key: %v", err)
	}
	replaceSealedVerifyKey(t, 1, verifyPublic)

	recipient, err := ecdh.X25519().GenerateKey(rand.Reader)
	if err != nil {
		t.Fatalf("generate recipient key: %v", err)
	}

	nonce := make([]byte, 16)
	if _, err := rand.Read(nonce); err != nil {
		t.Fatalf("generate nonce: %v", err)
	}

	fixture := &sealedFixture{
		t:             t,
		host:          "example.com",
		path:          sealedPath,
		deviceID:      "device-123",
		ts:            sealedTestTimestamp,
		nonce:         nonce,
		pub:           append([]byte(nil), recipient.PublicKey().Bytes()...),
		recipient:     recipient,
		verifyPrivate: verifyPrivate,
		keyID:         1,
	}
	fixture.signingInput = fixture.input(fixture.host, fixture.nonce)
	return fixture
}

func (f *sealedFixture) input(host string, nonce []byte) []byte {
	return sealedSigningInput(host, f.path, f.deviceID, f.ts, nonce, f.pub)
}

func (f *sealedFixture) buildEnvelope(compressed, sealInput, signInput []byte) []byte {
	f.t.Helper()

	sealAAD := sha256.Sum256(sealInput)
	signAAD := sha256.Sum256(signInput)

	publicKey, err := hpke.NewDHKEMPublicKey(f.recipient.PublicKey())
	if err != nil {
		f.t.Fatalf("hpke public key: %v", err)
	}
	enc, sender, err := hpke.NewSender(publicKey, hpke.HKDFSHA256(), hpke.AES256GCM(), []byte(sealedInfo))
	if err != nil {
		f.t.Fatalf("hpke sender: %v", err)
	}
	ciphertext, err := sender.Seal(sealAAD[:], compressed)
	if err != nil {
		f.t.Fatalf("hpke seal: %v", err)
	}

	body := make([]byte, 0, sealedHeaderSize+len(ciphertext))
	body = append(body, sealedMagic...)
	body = append(body, sealedVersion, f.keyID)
	body = append(body, enc...)
	body = append(body, ciphertext...)

	signed := make([]byte, 0, len(signAAD)+len(body))
	signed = append(signed, signAAD[:]...)
	signed = append(signed, body...)
	signature := ed25519.Sign(f.verifyPrivate, signed)

	return append(body, signature...)
}

func (f *sealedFixture) envelopeForPayload(payload []byte) []byte {
	f.t.Helper()
	return f.buildEnvelope(gzipBytes(f.t, payload), f.signingInput, f.signingInput)
}

func replaceSealedVerifyKey(t *testing.T, keyID byte, publicKey ed25519.PublicKey) {
	t.Helper()

	saved := make([]sealedVerifyKey, len(sealedVerifyKeys))
	copy(saved, sealedVerifyKeys)

	next := make([]sealedVerifyKey, len(saved))
	copy(next, saved)
	replaced := false
	for i := range next {
		if next[i].keyID == keyID {
			next[i].publicKey = publicKey
			replaced = true
		}
	}
	if !replaced {
		next = append(next, sealedVerifyKey{keyID: keyID, publicKey: publicKey})
	}
	sealedVerifyKeys = next
	t.Cleanup(func() { sealedVerifyKeys = saved })
}

func gzipBytes(t *testing.T, data []byte) []byte {
	t.Helper()

	var buffer bytes.Buffer
	writer := gzip.NewWriter(&buffer)
	if _, err := writer.Write(data); err != nil {
		t.Fatalf("gzip write: %v", err)
	}
	if err := writer.Close(); err != nil {
		t.Fatalf("gzip close: %v", err)
	}
	return buffer.Bytes()
}

func sealedTestJSON(entitlement string) string {
	return `{"schema":1,"entitlement":"` + entitlement + `","profile_yaml":"mixed-port: 7890\nrules: []\n","subscription_userinfo":"upload=1; download=2; total=3; expire=1700000000","refresh_after_seconds":3600,"issued_at":1700000000}`
}

func TestSealedOpenValid(t *testing.T) {
	for _, entitlement := range []string{"assured", "ordinary"} {
		t.Run(entitlement, func(t *testing.T) {
			fixture := newSealedFixture(t)
			envelope := fixture.envelopeForPayload([]byte(sealedTestJSON(entitlement)))

			plaintext, err := openSealedConfig(envelope, fixture.signingInput, fixture.recipient)
			if err != nil {
				t.Fatalf("open sealed config: %v", err)
			}
			if plaintext.Schema != 1 {
				t.Fatalf("schema = %d, want 1", plaintext.Schema)
			}
			if plaintext.Entitlement != entitlement {
				t.Fatalf("entitlement = %q, want %q", plaintext.Entitlement, entitlement)
			}
			if plaintext.ProfileYAML != "mixed-port: 7890\nrules: []\n" {
				t.Fatalf("profile_yaml = %q", plaintext.ProfileYAML)
			}
			if plaintext.SubscriptionUserinfo != "upload=1; download=2; total=3; expire=1700000000" {
				t.Fatalf("subscription_userinfo = %q", plaintext.SubscriptionUserinfo)
			}
			if plaintext.RefreshAfterSeconds != 3600 || plaintext.IssuedAt != 1700000000 {
				t.Fatalf("refresh/issued = %d/%d", plaintext.RefreshAfterSeconds, plaintext.IssuedAt)
			}
		})
	}
}

func TestSealedRejectsTamperedBytes(t *testing.T) {
	fixture := newSealedFixture(t)
	envelope := fixture.envelopeForPayload([]byte(sealedTestJSON("assured")))

	if _, err := openSealedConfig(envelope, fixture.signingInput, fixture.recipient); err != nil {
		t.Fatalf("baseline envelope does not open: %v", err)
	}

	cases := []struct {
		name   string
		mutate func([]byte) []byte
		want   error
	}{
		{"magic", func(data []byte) []byte { data[0] ^= 0xff; return data }, errSealedFormat},
		{"version", func(data []byte) []byte { data[4] = 2; return data }, errSealedFormat},
		{"enc", func(data []byte) []byte { data[6] ^= 0x01; return data }, errSealedSignature},
		{"ciphertext", func(data []byte) []byte { data[sealedHeaderSize] ^= 0x01; return data }, errSealedSignature},
		{"signature", func(data []byte) []byte { data[len(data)-1] ^= 0x01; return data }, errSealedSignature},
	}
	for _, testCase := range cases {
		t.Run(testCase.name, func(t *testing.T) {
			tampered := testCase.mutate(append([]byte(nil), envelope...))
			_, err := openSealedConfig(tampered, fixture.signingInput, fixture.recipient)
			if !errors.Is(err, testCase.want) {
				t.Fatalf("error = %v, want %v", err, testCase.want)
			}
		})
	}
}

func TestSealedUnknownKeyID(t *testing.T) {
	fixture := newSealedFixture(t)
	envelope := fixture.envelopeForPayload([]byte(sealedTestJSON("assured")))
	envelope[5] = 7

	_, err := openSealedConfig(envelope, fixture.signingInput, fixture.recipient)
	if !errors.Is(err, errSealedKey) {
		t.Fatalf("error = %v, want %v", err, errSealedKey)
	}
}

func TestSealedShortEnvelope(t *testing.T) {
	fixture := newSealedFixture(t)
	envelope := make([]byte, sealedMinSize-1)

	_, err := openSealedConfig(envelope, fixture.signingInput, fixture.recipient)
	if !errors.Is(err, errSealedFormat) {
		t.Fatalf("error = %v, want %v", err, errSealedFormat)
	}
}

func TestSealedEnvelopeTooLarge(t *testing.T) {
	fixture := newSealedFixture(t)
	envelope := make([]byte, sealedMaxEnvelope+1)

	_, err := openSealedConfig(envelope, fixture.signingInput, fixture.recipient)
	if !errors.Is(err, errSealedTooLarge) {
		t.Fatalf("error = %v, want %v", err, errSealedTooLarge)
	}
}

func TestSealedDecompressedTooLarge(t *testing.T) {
	fixture := newSealedFixture(t)
	oversized := bytes.Repeat([]byte{'x'}, sealedMaxPlaintext+1)
	envelope := fixture.buildEnvelope(gzipBytes(t, oversized), fixture.signingInput, fixture.signingInput)

	_, err := openSealedConfig(envelope, fixture.signingInput, fixture.recipient)
	if !errors.Is(err, errSealedTooLarge) {
		t.Fatalf("error = %v, want %v", err, errSealedTooLarge)
	}
}

func TestSealedNonGzip(t *testing.T) {
	fixture := newSealedFixture(t)
	envelope := fixture.buildEnvelope([]byte("this is not gzip"), fixture.signingInput, fixture.signingInput)

	_, err := openSealedConfig(envelope, fixture.signingInput, fixture.recipient)
	if !errors.Is(err, errSealedPayload) {
		t.Fatalf("error = %v, want %v", err, errSealedPayload)
	}
}

func TestSealedDuplicateJSONKey(t *testing.T) {
	fixture := newSealedFixture(t)
	payload := `{"schema":1,"entitlement":"assured","profile_yaml":"proxies: []","subscription_userinfo":"","refresh_after_seconds":1,"issued_at":1,"schema":1}`

	_, err := openSealedConfig(fixture.envelopeForPayload([]byte(payload)), fixture.signingInput, fixture.recipient)
	if !errors.Is(err, errSealedPayload) {
		t.Fatalf("error = %v, want %v", err, errSealedPayload)
	}
}

func TestSealedTrailingJSON(t *testing.T) {
	fixture := newSealedFixture(t)
	payload := sealedTestJSON("assured") + " {}"

	_, err := openSealedConfig(fixture.envelopeForPayload([]byte(payload)), fixture.signingInput, fixture.recipient)
	if !errors.Is(err, errSealedPayload) {
		t.Fatalf("error = %v, want %v", err, errSealedPayload)
	}
}

func TestSealedUnsupportedSchema(t *testing.T) {
	fixture := newSealedFixture(t)
	payload := `{"schema":2,"entitlement":"assured","profile_yaml":"proxies: []","subscription_userinfo":"","refresh_after_seconds":1,"issued_at":1}`

	_, err := openSealedConfig(fixture.envelopeForPayload([]byte(payload)), fixture.signingInput, fixture.recipient)
	if !errors.Is(err, errSealedPayload) {
		t.Fatalf("error = %v, want %v", err, errSealedPayload)
	}
}

func TestSealedInvalidEntitlement(t *testing.T) {
	fixture := newSealedFixture(t)
	payload := `{"schema":1,"entitlement":"premium","profile_yaml":"proxies: []","subscription_userinfo":"","refresh_after_seconds":1,"issued_at":1}`

	_, err := openSealedConfig(fixture.envelopeForPayload([]byte(payload)), fixture.signingInput, fixture.recipient)
	if !errors.Is(err, errSealedPayload) {
		t.Fatalf("error = %v, want %v", err, errSealedPayload)
	}
}

func TestSealedAADMismatch(t *testing.T) {
	fixture := newSealedFixture(t)
	compressed := gzipBytes(t, []byte(sealedTestJSON("assured")))

	t.Run("host", func(t *testing.T) {
		changed := fixture.input("other.example", fixture.nonce)
		envelope := fixture.buildEnvelope(compressed, fixture.signingInput, changed)
		_, err := openSealedConfig(envelope, changed, fixture.recipient)
		if !errors.Is(err, errSealedDecrypt) {
			t.Fatalf("error = %v, want %v", err, errSealedDecrypt)
		}
	})

	t.Run("nonce", func(t *testing.T) {
		nonce := append([]byte(nil), fixture.nonce...)
		nonce[0] ^= 0xff
		changed := fixture.input(fixture.host, nonce)
		envelope := fixture.buildEnvelope(compressed, fixture.signingInput, changed)
		_, err := openSealedConfig(envelope, changed, fixture.recipient)
		if !errors.Is(err, errSealedDecrypt) {
			t.Fatalf("error = %v, want %v", err, errSealedDecrypt)
		}
	})
}

func TestSealedWrongRecipient(t *testing.T) {
	fixture := newSealedFixture(t)
	envelope := fixture.envelopeForPayload([]byte(sealedTestJSON("assured")))
	other, err := ecdh.X25519().GenerateKey(rand.Reader)
	if err != nil {
		t.Fatalf("generate other recipient: %v", err)
	}

	_, err = openSealedConfig(envelope, fixture.signingInput, other)
	if !errors.Is(err, errSealedDecrypt) {
		t.Fatalf("error = %v, want %v", err, errSealedDecrypt)
	}
}

func TestSealedSigningInputFormat(t *testing.T) {
	nonce := bytes.Repeat([]byte{0x01}, 16)
	pub := bytes.Repeat([]byte{0x02}, 32)
	got := string(sealedSigningInput("Example.COM", sealedPath, "device-123", sealedTestTimestamp, nonce, pub))
	want := strings.Join([]string{
		"TJ-SUB-1",
		"GET",
		"example.com",
		sealedPath,
		"device-123",
		"1700000000",
		base64.RawURLEncoding.EncodeToString(nonce),
		base64.RawURLEncoding.EncodeToString(pub),
	}, "\n")
	if got != want {
		t.Fatalf("signing input = %q, want %q", got, want)
	}
	if strings.HasSuffix(got, "\n") {
		t.Fatal("signing input has a trailing LF")
	}
}

func TestSealedDuplicateJSONKeyDifferingInCase(t *testing.T) {
	fixture := newSealedFixture(t)
	payload := `{"schema":1,"entitlement":"assured","profile_yaml":"proxies: []","subscription_userinfo":"","refresh_after_seconds":1,"issued_at":1,"Entitlement":"ordinary"}`

	_, err := openSealedConfig(fixture.envelopeForPayload([]byte(payload)), fixture.signingInput, fixture.recipient)
	if !errors.Is(err, errSealedPayload) {
		t.Fatalf("error = %v, want %v", err, errSealedPayload)
	}
}

func TestSealedEmptyProfile(t *testing.T) {
	fixture := newSealedFixture(t)
	payload := `{"schema":1,"entitlement":"assured","profile_yaml":"  ","subscription_userinfo":"","refresh_after_seconds":1,"issued_at":1}`

	_, err := openSealedConfig(fixture.envelopeForPayload([]byte(payload)), fixture.signingInput, fixture.recipient)
	if !errors.Is(err, errSealedPayload) {
		t.Fatalf("error = %v, want %v", err, errSealedPayload)
	}
}

func TestSealedPathIsNotTheRemoteConfigPath(t *testing.T) {
	if sealedPath != "/s/tianji-client/profile" {
		t.Fatalf("sealedPath = %q", sealedPath)
	}
}
