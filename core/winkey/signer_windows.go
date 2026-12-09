//go:build windows

package winkey

import (
	"bytes"
	"errors"
	"fmt"
	"sync"
	"syscall"
	"time"

	"github.com/metacubex/mihomo/log"
	"golang.org/x/sys/windows"
)

type Signer struct {
	mu       sync.Mutex
	key      keyHandle
	alias    string
	spki     []byte
	provider string
	slow     slowSignTracker
}

func (s *Signer) Close() {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.key.close()
	s.key = 0
	s.alias = ""
	s.spki = nil
	s.provider = ""
	s.slow = slowSignTracker{}
}

func (s *Signer) bind(alias string, spki []byte) error {
	k, provider, err := openAlias(alias)
	if err != nil {
		return err
	}
	pub, err := k.publicKey()
	if err != nil || !bytes.Equal(pub, spki) {
		k.close()
		if err != nil {
			return err
		}
		return errors.New("device certificate public key does not match the key store key")
	}
	s.key.close()
	s.key, s.alias, s.spki, s.provider = k, alias, spki, provider
	s.slow = slowSignTracker{}
	return nil
}

func (s *Signer) BindCertificate(alias string, spki []byte) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	return s.bind(alias, spki)
}

func (s *Signer) SignDigest(alias string, digest []byte) ([]byte, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if s.alias == "" || s.alias != alias || len(digest) != 32 {
		label := s.provider
		if label == "" {
			label = "device key"
		}
		return nil, fmt.Errorf("expected bound %s alias and SHA-256 digest", label)
	}
	// An earlier reopen failed: try again with the bound alias and key.
	if s.key == 0 {
		if err := s.bind(alias, s.spki); err != nil {
			return nil, err
		}
	}
	sig, err := s.sign(digest)
	if !errors.Is(err, syscall.Errno(windows.NTE_INVALID_HANDLE)) && !errors.Is(err, windows.ERROR_INVALID_HANDLE) {
		return sig, err
	}
	// A stale handle is dropped before rebinding; if the reopen fails, the
	// next call must not try to sign with the same invalid handle again.
	s.key.close()
	s.key = 0
	if err := s.bind(alias, s.spki); err != nil {
		return nil, err
	}
	return s.sign(digest)
}

// sign signs a digest and, for a TPM key, times it. A sustained slow TPM is
// logged once per interval without changing the signing behaviour.
func (s *Signer) sign(digest []byte) ([]byte, error) {
	if s.provider != ProviderTPM {
		sig, err := s.key.sign(digest)
		if err != nil {
			return nil, fmt.Errorf("%s sign: %w", s.provider, err)
		}
		return sig, nil
	}
	start := time.Now()
	sig, err := s.key.sign(digest)
	if err != nil {
		return nil, fmt.Errorf("%s sign: %w", s.provider, err)
	}
	elapsed := time.Since(start)
	if s.slow.observe(elapsed, time.Now()) {
		log.Warnln("TPM signing slow: %dms", elapsed.Milliseconds())
	}
	return sig, nil
}
