//go:build android

package mobile

import (
	"context"
	"fmt"
	"time"

	"core/deviceauth"
)

type DeviceSignerCallback interface {
	PublicKeySPKI() ([]byte, error)
	SignDigest(digest []byte) ([]byte, error)
}

func RunDeviceMTLSPrototype(
	addr string,
	serverName string,
	rootCAPEM string,
	clientCertPEM string,
	callback DeviceSignerCallback,
) (string, error) {
	if callback == nil {
		return "", fmt.Errorf("deviceauth: nil callback")
	}
	spki, err := callback.PublicKeySPKI()
	if err != nil {
		return "", fmt.Errorf("deviceauth: read SPKI: %w", err)
	}
	signer, err := deviceauth.NewP256CallbackSigner(spki, callback.SignDigest)
	if err != nil {
		return "", err
	}
	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	conn, err := deviceauth.DialMTLS(ctx, addr, deviceauth.MTLSConfigOptions{
		ServerName:    serverName,
		RootCAPEM:     rootCAPEM,
		ClientCertPEM: clientCertPEM,
		Signer:        signer,
	})
	if err != nil {
		return "", err
	}
	defer conn.Close()
	state := conn.ConnectionState()
	return fmt.Sprintf("tls_version=0x%x cipher=0x%x", state.Version, state.CipherSuite), nil
}
