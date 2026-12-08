package core

import (
	"bytes"
	"crypto/aes"
	"crypto/cipher"
	"crypto/ecdh"
	"crypto/rand"
	"encoding/base64"
	"encoding/binary"
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"regexp"
	"strings"
	"sync"
	"time"

	"github.com/metacubex/mihomo/constant"
)

const (
	sealedCacheMagic     = "TJS2"
	sealedCacheVersion   = 1
	sealedCacheNonceSize = 12
	sealedCacheKeySize   = 32
	sealedCacheHeaderLen = len(sealedCacheMagic) + 1 + 4 + sealedCacheNonceSize
	sealedSessionTTL     = 2 * time.Minute
	sealedSessionIDSize  = 32
	sealedMaxDeviceID    = 256
)

var (
	errSealedNoCacheKey = errors.New("sealed config: cache key is not set")
	errSealedSession    = errors.New("sealed config: unknown or expired session")
)

var sealedProfileIDPattern = regexp.MustCompile(`^[A-Za-z0-9_-]{1,64}$`)

type sealedSession struct {
	private *ecdh.PrivateKey
	public  []byte
	expires time.Time
}

type sealedStoreState struct {
	sync.Mutex
	cacheKey []byte
	sessions map[string]*sealedSession
}

var sealedStore = sealedStoreState{sessions: map[string]*sealedSession{}}

type SealedSetCacheKeyParams struct {
	Key string `json:"key"`
}

type SealedBeginResult struct {
	Session string `json:"session"`
	Pub     string `json:"pub"`
}

type SealedOpenParams struct {
	Session   string `json:"session"`
	Host      string `json:"host"`
	Path      string `json:"path"`
	DeviceID  string `json:"deviceId"`
	TS        int64  `json:"ts"`
	Nonce     string `json:"nonce"`
	Envelope  string `json:"envelope"`
	ProfileID string `json:"profileId"`
}

// SealedOpenResult is the metadata the host needs. It carries no part of the
// profile the envelope delivered.
type SealedOpenResult struct {
	Entitlement          string `json:"entitlement"`
	SubscriptionUserinfo string `json:"subscriptionUserinfo"`
	RefreshAfterSeconds  int64  `json:"refreshAfterSeconds"`
	IssuedAt             int64  `json:"issuedAt"`
}

func handleSealedSetCacheKey(params SealedSetCacheKeyParams) error {
	key, err := decodeSealedBase64(params.Key)
	if err != nil || len(key) != sealedCacheKeySize {
		return &MethodError{Code: "invalid_arguments", Message: "cache key must be 32 bytes of base64url"}
	}
	sealedStore.Lock()
	defer sealedStore.Unlock()
	sealedStore.cacheKey = append(sealedStore.cacheKey[:0], key...)
	return nil
}

func handleSealedBegin() SealedBeginResult {
	private, err := ecdh.X25519().GenerateKey(rand.Reader)
	if err != nil {
		panic(fmt.Sprintf("sealed begin: %v", err))
	}
	sessionBytes := make([]byte, sealedSessionIDSize)
	if _, err := rand.Read(sessionBytes); err != nil {
		panic(fmt.Sprintf("sealed begin: %v", err))
	}
	session := base64.RawURLEncoding.EncodeToString(sessionBytes)

	sealedStore.Lock()
	now := time.Now()
	sealedStore.purgeExpiredLocked(now)
	sealedStore.sessions[session] = &sealedSession{
		private: private,
		public:  append([]byte(nil), private.PublicKey().Bytes()...),
		expires: now.Add(sealedSessionTTL),
	}
	sealedStore.Unlock()

	return SealedBeginResult{
		Session: session,
		Pub:     base64.RawURLEncoding.EncodeToString(private.PublicKey().Bytes()),
	}
}

func handleSealedOpen(params SealedOpenParams) (*SealedOpenResult, error) {
	session, err := takeSealedSession(params.Session)
	if err != nil {
		return nil, sealedMethodError(err)
	}
	if !sealedProfileIDPattern.MatchString(params.ProfileID) {
		return nil, &MethodError{Code: "invalid_arguments", Message: "invalid profile id"}
	}
	nonce, err := decodeSealedBase64(params.Nonce)
	if err != nil {
		return nil, &MethodError{Code: "invalid_arguments", Message: "invalid nonce"}
	}
	envelope, err := decodeSealedBase64(params.Envelope)
	if err != nil {
		return nil, &MethodError{Code: "invalid_arguments", Message: "invalid envelope"}
	}

	signingInput := sealedSigningInput(params.Host, params.Path, params.DeviceID, params.TS, nonce, session.public)
	plaintext, err := openSealedConfig(envelope, signingInput, session.private)
	if err != nil {
		return nil, sealedMethodError(err)
	}

	key := sealedCacheKey()
	if key == nil {
		return nil, sealedMethodError(errSealedNoCacheKey)
	}
	encrypted, err := sealCachedProfile([]byte(plaintext.ProfileYAML), key, params.DeviceID, params.ProfileID)
	if err != nil {
		return nil, sealedMethodError(err)
	}
	if _, err := writeSealedProfile(params.ProfileID, encrypted); err != nil {
		return nil, err
	}

	return &SealedOpenResult{
		Entitlement:          plaintext.Entitlement,
		SubscriptionUserinfo: plaintext.SubscriptionUserinfo,
		RefreshAfterSeconds:  plaintext.RefreshAfterSeconds,
		IssuedAt:             plaintext.IssuedAt,
	}, nil
}

func takeSealedSession(id string) (*sealedSession, error) {
	if id == "" {
		return nil, errSealedSession
	}
	sealedStore.Lock()
	defer sealedStore.Unlock()
	now := time.Now()
	sealedStore.purgeExpiredLocked(now)
	session, ok := sealedStore.sessions[id]
	if !ok {
		return nil, errSealedSession
	}
	delete(sealedStore.sessions, id)
	if now.After(session.expires) {
		return nil, errSealedSession
	}
	return session, nil
}

func (s *sealedStoreState) purgeExpiredLocked(now time.Time) {
	for id, session := range s.sessions {
		if now.After(session.expires) {
			delete(s.sessions, id)
		}
	}
}

func sealedCacheKey() []byte {
	sealedStore.Lock()
	defer sealedStore.Unlock()
	if len(sealedStore.cacheKey) != sealedCacheKeySize {
		return nil
	}
	return append([]byte(nil), sealedStore.cacheKey...)
}

func isSealedProfilePath(path string) bool {
	return strings.EqualFold(filepath.Ext(path), ".tjs")
}

func sealedProfileIDFromPath(path string) string {
	base := filepath.Base(path)
	return strings.TrimSuffix(base, filepath.Ext(base))
}

// readProfileSource returns the profile bytes at path. A .tjs file is decrypted
// in memory with the cache key; sealed reports which form was read so callers
// never persist the result back to disk.
func readProfileSource(path string) ([]byte, bool, error) {
	buf, err := os.ReadFile(path)
	if err != nil {
		return nil, false, err
	}
	if !isSealedProfilePath(path) {
		return buf, false, nil
	}
	key := sealedCacheKey()
	if key == nil {
		return nil, true, errSealedNoCacheKey
	}
	plaintext, err := openCachedProfile(buf, key, sealedProfileIDFromPath(path))
	if err != nil {
		return nil, true, err
	}
	return plaintext, true, nil
}

func sealedCacheAAD(deviceID, profileID string) []byte {
	var buffer bytes.Buffer
	buffer.WriteString(sealedCacheMagic)
	buffer.WriteByte(sealedCacheVersion)
	writeSealedField(&buffer, deviceID)
	writeSealedField(&buffer, profileID)
	return buffer.Bytes()
}

func writeSealedField(buffer *bytes.Buffer, value string) {
	var length [4]byte
	binary.BigEndian.PutUint32(length[:], uint32(len(value)))
	buffer.Write(length[:])
	buffer.WriteString(value)
}

func sealCachedProfile(plaintext, key []byte, deviceID, profileID string) ([]byte, error) {
	block, err := aes.NewCipher(key)
	if err != nil {
		return nil, err
	}
	gcm, err := cipher.NewGCM(block)
	if err != nil {
		return nil, err
	}
	if len(deviceID) > sealedMaxDeviceID {
		return nil, &MethodError{Code: "invalid_arguments", Message: "device id is too long"}
	}
	nonce := make([]byte, sealedCacheNonceSize)
	if _, err := rand.Read(nonce); err != nil {
		return nil, err
	}
	ciphertext := gcm.Seal(nil, nonce, plaintext, sealedCacheAAD(deviceID, profileID))

	var out bytes.Buffer
	out.WriteString(sealedCacheMagic)
	out.WriteByte(sealedCacheVersion)
	var length [4]byte
	binary.BigEndian.PutUint32(length[:], uint32(len(deviceID)))
	out.Write(length[:])
	out.WriteString(deviceID)
	out.Write(nonce)
	out.Write(ciphertext)
	return out.Bytes(), nil
}

func openCachedProfile(data, key []byte, profileID string) ([]byte, error) {
	if len(data) < sealedCacheHeaderLen+16 || string(data[:len(sealedCacheMagic)]) != sealedCacheMagic {
		return nil, fmt.Errorf("%w: cached profile header", errSealedFormat)
	}
	offset := len(sealedCacheMagic)
	if data[offset] != sealedCacheVersion {
		return nil, fmt.Errorf("%w: cached profile version %d", errSealedFormat, data[offset])
	}
	offset++
	deviceLength := int(binary.BigEndian.Uint32(data[offset : offset+4]))
	offset += 4
	if deviceLength > sealedMaxDeviceID || offset+deviceLength+sealedCacheNonceSize > len(data) {
		return nil, fmt.Errorf("%w: cached profile device id", errSealedFormat)
	}
	deviceID := string(data[offset : offset+deviceLength])
	offset += deviceLength
	nonce := data[offset : offset+sealedCacheNonceSize]
	offset += sealedCacheNonceSize
	ciphertext := data[offset:]
	if len(ciphertext) < 16 {
		return nil, fmt.Errorf("%w: cached profile ciphertext", errSealedFormat)
	}

	block, err := aes.NewCipher(key)
	if err != nil {
		return nil, errSealedDecrypt
	}
	gcm, err := cipher.NewGCM(block)
	if err != nil {
		return nil, errSealedDecrypt
	}
	plaintext, err := gcm.Open(nil, nonce, ciphertext, sealedCacheAAD(deviceID, profileID))
	if err != nil {
		return nil, fmt.Errorf("%w: cached profile", errSealedDecrypt)
	}
	return plaintext, nil
}

func writeSealedProfile(profileID string, data []byte) (string, error) {
	dir := filepath.Join(constant.Path.HomeDir(), "profiles")
	if err := os.MkdirAll(dir, 0o755); err != nil {
		return "", err
	}
	target := filepath.Join(dir, profileID+".tjs")
	temp, err := os.CreateTemp(dir, ".sealed-*.tmp")
	if err != nil {
		return "", err
	}
	tempPath := temp.Name()
	cleanup := func() {
		_ = temp.Close()
		_ = os.Remove(tempPath)
	}
	if err := temp.Chmod(0o600); err != nil {
		cleanup()
		return "", err
	}
	if _, err := temp.Write(data); err != nil {
		cleanup()
		return "", err
	}
	if err := temp.Sync(); err != nil {
		cleanup()
		return "", err
	}
	if err := temp.Close(); err != nil {
		_ = os.Remove(tempPath)
		return "", err
	}

	previous := target + ".prev"
	if _, err := os.Stat(target); err == nil {
		_ = os.Remove(previous)
		if err := os.Rename(target, previous); err != nil {
			_ = os.Remove(tempPath)
			return "", err
		}
	}
	if err := os.Rename(tempPath, target); err != nil {
		_ = os.Rename(previous, target)
		_ = os.Remove(tempPath)
		return "", err
	}
	syncSealedDir(dir)
	scheduleReclaimOwnership()
	return target, nil
}

func syncSealedDir(dir string) {
	handle, err := os.Open(dir)
	if err != nil {
		return
	}
	_ = handle.Sync()
	_ = handle.Close()
}

func decodeSealedBase64(value string) ([]byte, error) {
	for _, encoding := range []*base64.Encoding{
		base64.RawURLEncoding,
		base64.URLEncoding,
		base64.RawStdEncoding,
		base64.StdEncoding,
	} {
		if decoded, err := encoding.DecodeString(value); err == nil {
			return decoded, nil
		}
	}
	return nil, errors.New("invalid base64")
}

func sealedMethodError(err error) *MethodError {
	var methodErr *MethodError
	if errors.As(err, &methodErr) {
		return methodErr
	}
	return &MethodError{Code: sealedErrorCode(err), Message: err.Error()}
}

func sealedErrorCode(err error) string {
	switch {
	case errors.Is(err, errSealedNoCacheKey):
		return "no_cache_key"
	case errors.Is(err, errSealedSession):
		return "session"
	case errors.Is(err, errSealedFormat):
		return "format"
	case errors.Is(err, errSealedKey):
		return "key"
	case errors.Is(err, errSealedSignature):
		return "signature"
	case errors.Is(err, errSealedDecrypt):
		return "decrypt"
	case errors.Is(err, errSealedTooLarge):
		return "too_large"
	case errors.Is(err, errSealedPayload):
		return "payload"
	default:
		return "decrypt"
	}
}
