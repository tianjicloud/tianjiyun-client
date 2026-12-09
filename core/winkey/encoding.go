package winkey

import (
	"crypto/ecdh"
	"crypto/x509"
	"encoding/asn1"
	"encoding/binary"
	"errors"
	"math/big"
)

func publicSPKI(blob []byte) ([]byte, error) {
	if len(blob) != 72 || string(blob[:4]) != "ECS1" || binary.LittleEndian.Uint32(blob[4:8]) != 32 {
		return nil, errors.New("invalid ECDSA P-256 public blob")
	}
	pub, err := ecdh.P256().NewPublicKey(append([]byte{4}, blob[8:]...))
	if err != nil {
		return nil, err
	}
	return x509.MarshalPKIXPublicKey(pub)
}

func signatureDER(raw []byte) ([]byte, error) {
	if len(raw) != 64 {
		return nil, errors.New("invalid P-256 signature length")
	}
	return asn1.Marshal(struct{ R, S *big.Int }{new(big.Int).SetBytes(raw[:32]), new(big.Int).SetBytes(raw[32:])})
}
