package winkey

import (
	"bytes"
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/x509"
	"encoding/asn1"
	"encoding/binary"
	"math/big"
	"testing"
)

func encodeBlob(x, y *big.Int) []byte {
	blob := make([]byte, 72)
	copy(blob[:4], "ECS1")
	binary.LittleEndian.PutUint32(blob[4:8], 32)
	x.FillBytes(blob[8:40])
	y.FillBytes(blob[40:72])
	return blob
}

func TestPublicSPKI(t *testing.T) {
	x, y := elliptic.P256().ScalarBaseMult([]byte{1})
	blob := encodeBlob(x, y)
	got, err := publicSPKI(blob)
	if err != nil {
		t.Fatalf("publicSPKI: %v", err)
	}
	want, err := x509.MarshalPKIXPublicKey(&ecdsa.PublicKey{Curve: elliptic.P256(), X: x, Y: y})
	if err != nil {
		t.Fatalf("marshal expected SPKI: %v", err)
	}
	if !bytes.Equal(got, want) {
		t.Fatalf("SPKI mismatch")
	}
}

func TestPublicSPKIRejectsBadBlob(t *testing.T) {
	x, y := elliptic.P256().ScalarBaseMult([]byte{1})
	blob := encodeBlob(x, y)
	for name, mutate := range map[string]func([]byte){
		"magic": func(b []byte) { copy(b[:4], "ECS2") },
		"size":  func(b []byte) { binary.LittleEndian.PutUint32(b[4:8], 31) },
		"short": func(b []byte) {},
	} {
		candidate := append([]byte(nil), blob...)
		mutate(candidate)
		if name == "short" {
			candidate = candidate[:71]
		}
		if _, err := publicSPKI(candidate); err == nil {
			t.Fatalf("%s: expected an error", name)
		}
	}
}

func TestSignatureDER(t *testing.T) {
	raw := make([]byte, 64)
	raw[0] = 0x80 // R's high bit is set: DER must add a leading zero.
	raw[31] = 0x01
	raw[63] = 0x7f // S fits in one byte without padding.

	der, err := signatureDER(raw)
	if err != nil {
		t.Fatalf("signatureDER: %v", err)
	}
	var parsed struct{ R, S *big.Int }
	rest, err := asn1.Unmarshal(der, &parsed)
	if err != nil {
		t.Fatalf("asn1.Unmarshal: %v", err)
	}
	if len(rest) != 0 {
		t.Fatalf("trailing DER bytes: %x", rest)
	}
	if parsed.R.Cmp(new(big.Int).SetBytes(raw[:32])) != 0 {
		t.Fatalf("R mismatch")
	}
	if parsed.S.Cmp(new(big.Int).SetBytes(raw[32:])) != 0 {
		t.Fatalf("S mismatch")
	}
	// 0x30 len 0x02 0x21 0x00 <32 R bytes> 0x02 0x01 0x7f: the leading zero
	// after a high-bit R is what makes the signature parse on the server.
	if der[2] != 0x02 || der[3] != 0x21 || der[4] != 0x00 {
		t.Fatalf("unexpected DER R encoding: %x", der)
	}
}

func TestSignatureDERRejectsWrongLength(t *testing.T) {
	if _, err := signatureDER(make([]byte, 63)); err == nil {
		t.Fatal("expected an error for a 63-byte signature")
	}
}
