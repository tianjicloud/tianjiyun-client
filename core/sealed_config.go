package core

import (
	"bytes"
	"compress/gzip"
	"crypto/ecdh"
	"crypto/ed25519"
	"crypto/hpke"
	"crypto/sha256"
	"encoding/base64"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"strconv"
	"strings"
)

const (
	sealedMagic        = "TJS1"
	sealedVersion      = 1
	sealedEncSize      = 32
	sealedTagSize      = 16
	sealedSigSize      = 64
	sealedHeaderSize   = len(sealedMagic) + 1 + 1 + sealedEncSize
	sealedMinSize      = sealedHeaderSize + sealedTagSize + sealedSigSize
	sealedMaxEnvelope  = 4 << 20
	sealedMaxPlaintext = 16 << 20
	sealedInfo         = "tianji-sub-v1"
	sealedPath         = "/s/tianji-client/profile"
)

var (
	errSealedFormat    = errors.New("sealed config: malformed envelope")
	errSealedKey       = errors.New("sealed config: unknown signing key")
	errSealedSignature = errors.New("sealed config: invalid signature")
	errSealedDecrypt   = errors.New("sealed config: decryption failed")
	errSealedTooLarge  = errors.New("sealed config: payload too large")
	errSealedPayload   = errors.New("sealed config: invalid payload")
)

// SealedPlaintext is the configuration a bound device receives from the
// service. It only ever lives in kernel memory.
type SealedPlaintext struct {
	Schema               int    `json:"schema"`
	Entitlement          string `json:"entitlement"`
	ProfileYAML          string `json:"profile_yaml"`
	SubscriptionUserinfo string `json:"subscription_userinfo"`
	RefreshAfterSeconds  int64  `json:"refresh_after_seconds"`
	IssuedAt             int64  `json:"issued_at"`
}

type sealedVerifyKey struct {
	keyID     byte
	publicKey ed25519.PublicKey
}

var sealedVerifyKeys = []sealedVerifyKey{
	{keyID: 1, publicKey: sealedBuiltInKey("URYtv5RHKoAk9fAqDPogCG9TwUIjv3SjCn-1nRC_GtA")},
	{keyID: 2, publicKey: sealedBuiltInKey("a2I4uZakyYPV_OT4xyOhq6LP7qjvact6yusLpsVBh14")},
}

func sealedBuiltInKey(encoded string) ed25519.PublicKey {
	raw, err := base64.RawURLEncoding.DecodeString(encoded)
	if err != nil || len(raw) != ed25519.PublicKeySize {
		panic("sealed config: invalid built-in verify key")
	}
	return ed25519.PublicKey(raw)
}

func sealedVerifyKeyFor(keyID byte) (ed25519.PublicKey, bool) {
	for _, key := range sealedVerifyKeys {
		if key.keyID == keyID {
			return key.publicKey, true
		}
	}
	return nil, false
}

// sealedSigningInput builds the request signature input the Dart side signs.
// Lines are joined with LF and no trailing LF is added.
func sealedSigningInput(host, path string, deviceID string, ts int64, nonce, pub []byte) []byte {
	lines := []string{
		"TJ-SUB-1",
		"GET",
		strings.ToLower(host),
		path,
		deviceID,
		strconv.FormatInt(ts, 10),
		base64.RawURLEncoding.EncodeToString(nonce),
		base64.RawURLEncoding.EncodeToString(pub),
	}
	return []byte(strings.Join(lines, "\n"))
}

// openSealedConfig verifies, decrypts, decompresses and strictly parses a
// sealed configuration envelope. Verification happens before decryption.
func openSealedConfig(envelope []byte, signingInput []byte, recipient *ecdh.PrivateKey) (*SealedPlaintext, error) {
	if len(envelope) > sealedMaxEnvelope {
		return nil, fmt.Errorf("%w: envelope is %d bytes", errSealedTooLarge, len(envelope))
	}
	if len(envelope) < sealedMinSize {
		return nil, fmt.Errorf("%w: envelope is %d bytes", errSealedFormat, len(envelope))
	}
	if string(envelope[:len(sealedMagic)]) != sealedMagic {
		return nil, fmt.Errorf("%w: bad magic", errSealedFormat)
	}
	if envelope[len(sealedMagic)] != sealedVersion {
		return nil, fmt.Errorf("%w: unsupported version %d", errSealedFormat, envelope[len(sealedMagic)])
	}

	keyID := envelope[len(sealedMagic)+1]
	publicKey, ok := sealedVerifyKeyFor(keyID)
	if !ok {
		return nil, fmt.Errorf("%w: key id %d", errSealedKey, keyID)
	}

	body := envelope[:len(envelope)-sealedSigSize]
	signature := envelope[len(envelope)-sealedSigSize:]
	aad := sha256.Sum256(signingInput)
	signed := make([]byte, 0, len(aad)+len(body))
	signed = append(signed, aad[:]...)
	signed = append(signed, body...)
	if !ed25519.Verify(publicKey, signed, signature) {
		return nil, fmt.Errorf("%w: key id %d", errSealedSignature, keyID)
	}

	if recipient == nil {
		return nil, errSealedDecrypt
	}
	enc := body[len(sealedMagic)+2 : sealedHeaderSize]
	ciphertext := body[sealedHeaderSize:]
	if len(ciphertext) < sealedTagSize {
		return nil, fmt.Errorf("%w: ciphertext is %d bytes", errSealedFormat, len(ciphertext))
	}

	recipientKey, err := hpke.NewDHKEMPrivateKey(recipient)
	if err != nil {
		return nil, errSealedDecrypt
	}
	context, err := hpke.NewRecipient(enc, recipientKey, hpke.HKDFSHA256(), hpke.AES256GCM(), []byte(sealedInfo))
	if err != nil {
		return nil, errSealedDecrypt
	}
	compressed, err := context.Open(aad[:], ciphertext)
	if err != nil {
		return nil, errSealedDecrypt
	}

	plaintext, err := sealedDecompress(compressed)
	if err != nil {
		return nil, err
	}
	return sealedParse(plaintext)
}

func sealedDecompress(compressed []byte) ([]byte, error) {
	reader, err := gzip.NewReader(bytes.NewReader(compressed))
	if err != nil {
		return nil, fmt.Errorf("%w: gzip header", errSealedPayload)
	}
	defer reader.Close()

	limit := int64(sealedMaxPlaintext) + 1
	plaintext, err := io.ReadAll(io.LimitReader(reader, limit))
	if err != nil {
		if int64(len(plaintext)) >= limit {
			return nil, fmt.Errorf("%w: plaintext exceeds %d bytes", errSealedTooLarge, sealedMaxPlaintext)
		}
		return nil, fmt.Errorf("%w: gzip body", errSealedPayload)
	}
	if int64(len(plaintext)) > sealedMaxPlaintext {
		return nil, fmt.Errorf("%w: plaintext exceeds %d bytes", errSealedTooLarge, sealedMaxPlaintext)
	}
	return plaintext, nil
}

func sealedParse(plaintext []byte) (*SealedPlaintext, error) {
	decoder := json.NewDecoder(bytes.NewReader(plaintext))
	if err := sealedWalkJSON(decoder); err != nil {
		return nil, fmt.Errorf("%w: json structure", errSealedPayload)
	}
	if _, err := decoder.Token(); err != io.EOF {
		return nil, fmt.Errorf("%w: trailing data", errSealedPayload)
	}

	var parsed SealedPlaintext
	decoder = json.NewDecoder(bytes.NewReader(plaintext))
	if err := decoder.Decode(&parsed); err != nil {
		return nil, fmt.Errorf("%w: json decode", errSealedPayload)
	}
	if parsed.Schema != 1 {
		return nil, fmt.Errorf("%w: unsupported schema %d", errSealedPayload, parsed.Schema)
	}
	switch parsed.Entitlement {
	case "assured", "ordinary":
	default:
		return nil, fmt.Errorf("%w: invalid entitlement", errSealedPayload)
	}
	if strings.TrimSpace(parsed.ProfileYAML) == "" {
		return nil, fmt.Errorf("%w: empty profile", errSealedPayload)
	}
	return &parsed, nil
}

func sealedWalkJSON(decoder *json.Decoder) error {
	token, err := decoder.Token()
	if err != nil {
		return err
	}
	switch token {
	case json.Delim('{'):
		seen := make(map[string]struct{})
		for decoder.More() {
			keyToken, err := decoder.Token()
			if err != nil {
				return err
			}
			key, ok := keyToken.(string)
			if !ok {
				return errors.New("sealed config: object key is not a string")
			}
			// encoding/json matches field names without regard to case, so
			// "schema" and "Schema" would both land in Schema.
			folded := strings.ToLower(key)
			if _, duplicate := seen[folded]; duplicate {
				return errors.New("sealed config: duplicate key")
			}
			seen[folded] = struct{}{}
			if err := sealedWalkJSON(decoder); err != nil {
				return err
			}
		}
		end, err := decoder.Token()
		if err != nil {
			return err
		}
		if end != json.Delim('}') {
			return errors.New("sealed config: unbalanced object")
		}
	case json.Delim('['):
		for decoder.More() {
			if err := sealedWalkJSON(decoder); err != nil {
				return err
			}
		}
		end, err := decoder.Token()
		if err != nil {
			return err
		}
		if end != json.Delim(']') {
			return errors.New("sealed config: unbalanced array")
		}
	}
	return nil
}
