package core

import (
	"crypto/ecdh"
	"crypto/ecdsa"
	"crypto/ed25519"
	"crypto/sha256"
	"crypto/x509"
	"encoding/base64"
	"encoding/hex"
	"encoding/json"
	"os"
	"testing"
)

// The service's own fixed vector (tianjiv3 apps/core/internal/modules/
// clientdevice/testdata/sealed_vector.json), signed with a test seal key.
type sealedServiceVector struct {
	Host                string `json:"host"`
	DeviceID            string `json:"device_id"`
	Ts                  int64  `json:"ts"`
	Nonce               string `json:"nonce_b64"`
	DeviceSPKI          string `json:"device_spki_b64"`
	ClientX25519Private string `json:"client_x25519_private_b64"`
	ClientX25519Public  string `json:"client_x25519_public_b64"`
	SealEd25519Public   string `json:"seal_ed25519_public_b64"`
	SealKeyID           byte   `json:"seal_key_id"`
	SignInputHex        string `json:"sign_input_hex"`
	AADHex              string `json:"aad_hex"`
	RequestSig          string `json:"request_sig_b64"`
	PlaintextJSON       string `json:"plaintext_json"`
	Response            string `json:"response_b64"`
}

func loadSealedServiceVector(t *testing.T) sealedServiceVector {
	t.Helper()
	raw, err := os.ReadFile("testdata/sealed_vector.json")
	if err != nil {
		t.Fatal(err)
	}
	var vector sealedServiceVector
	if err := json.Unmarshal(raw, &vector); err != nil {
		t.Fatal(err)
	}
	return vector
}

func decodeVectorField(t *testing.T, name, value string) []byte {
	t.Helper()
	decoded, err := base64.RawURLEncoding.DecodeString(value)
	if err != nil {
		t.Fatalf("%s: %v", name, err)
	}
	return decoded
}

func TestSealedServiceVector(t *testing.T) {
	vector := loadSealedServiceVector(t)
	nonce := decodeVectorField(t, "nonce", vector.Nonce)
	pub := decodeVectorField(t, "client public", vector.ClientX25519Public)

	input := sealedSigningInput(vector.Host, sealedPath, vector.DeviceID, vector.Ts, nonce, pub)
	if got := hex.EncodeToString(input); got != vector.SignInputHex {
		t.Fatalf("signing input differs from the service's:\n got %s\nwant %s", got, vector.SignInputHex)
	}
	aad := sha256.Sum256(input)
	if got := hex.EncodeToString(aad[:]); got != vector.AADHex {
		t.Fatalf("aad = %s, want %s", got, vector.AADHex)
	}

	spki, err := x509.ParsePKIXPublicKey(decodeVectorField(t, "device spki", vector.DeviceSPKI))
	if err != nil {
		t.Fatal(err)
	}
	digest := sha256.Sum256(input)
	if !ecdsa.VerifyASN1(spki.(*ecdsa.PublicKey), digest[:], decodeVectorField(t, "request sig", vector.RequestSig)) {
		t.Fatal("the service's request signature does not verify over our signing input")
	}

	replaceSealedVerifyKey(t, vector.SealKeyID, ed25519.PublicKey(decodeVectorField(t, "seal public", vector.SealEd25519Public)))
	recipient, err := ecdh.X25519().NewPrivateKey(decodeVectorField(t, "client private", vector.ClientX25519Private))
	if err != nil {
		t.Fatal(err)
	}
	opened, err := openSealedConfig(decodeVectorField(t, "response", vector.Response), input, recipient)
	if err != nil {
		t.Fatalf("open: %v", err)
	}
	var want SealedPlaintext
	if err := json.Unmarshal([]byte(vector.PlaintextJSON), &want); err != nil {
		t.Fatal(err)
	}
	if *opened != want {
		t.Fatalf("opened = %+v, want %+v", *opened, want)
	}
}
