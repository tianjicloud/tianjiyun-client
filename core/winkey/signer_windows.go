//go:build windows

package winkey

import (
	"bytes"
	"errors"
	"sync"
	"syscall"

	"golang.org/x/sys/windows"
)

type Signer struct {
	mu    sync.Mutex
	key   keyHandle
	alias string
	spki  []byte
}

func (s *Signer) Close() {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.key.close()
	s.key = 0
	s.alias = ""
	s.spki = nil
}

func (s *Signer) bind(alias string, spki []byte) error {
	p, err := provider()
	if err != nil {
		return err
	}
	defer p.close()
	k, err := p.open(alias)
	if err != nil {
		return err
	}
	pub, err := k.publicKey()
	if err != nil || !bytes.Equal(pub, spki) {
		k.close()
		if err != nil {
			return err
		}
		return errors.New("device certificate public key does not match KSP key")
	}
	s.key.close()
	s.key, s.alias, s.spki = k, alias, spki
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
		return nil, errors.New("expected bound KSP alias and SHA-256 digest")
	}
	// An earlier reopen failed: try again with the bound alias and key.
	if s.key == 0 {
		if err := s.bind(alias, s.spki); err != nil {
			return nil, err
		}
	}
	sig, err := s.key.sign(digest)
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
	return s.key.sign(digest)
}
