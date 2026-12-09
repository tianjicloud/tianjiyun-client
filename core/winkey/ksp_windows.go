//go:build windows

package winkey

import (
	"errors"
	"fmt"
	"strings"
	"syscall"
	"unsafe"

	"golang.org/x/sys/windows"
)

const (
	prefix          = "TianjiCloud-device-"
	machine         = 0x20
	silent          = 0x40
	providerNameKSP = "Microsoft Software Key Storage Provider"
	providerNameTPM = "Microsoft Platform Crypto Provider"
)

var (
	dll          = windows.NewLazySystemDLL("ncrypt.dll")
	openProvider = dll.NewProc("NCryptOpenStorageProvider")
	openKey      = dll.NewProc("NCryptOpenKey")
	freeObject   = dll.NewProc("NCryptFreeObject")
	createKey    = dll.NewProc("NCryptCreatePersistedKey")
	setProperty  = dll.NewProc("NCryptSetProperty")
	getProperty  = dll.NewProc("NCryptGetProperty")
	finalizeKey  = dll.NewProc("NCryptFinalizeKey")
	deleteKey    = dll.NewProc("NCryptDeleteKey")
	exportKey    = dll.NewProc("NCryptExportKey")
	signHash     = dll.NewProc("NCryptSignHash")
)

func checked(op string, status uintptr) error {
	if uint32(status) != 0 {
		return fmt.Errorf("%s: %w", op, syscall.Errno(uint32(status)))
	}
	return nil
}

func validSID(s string) bool {
	sid, err := windows.StringToSid(s)
	return err == nil && sid.IsValid() && sid.String() == s
}

type keyHandle uintptr

func (h keyHandle) close() {
	if h != 0 {
		freeObject.Call(uintptr(h))
	}
}

func providerName(label string) string {
	if label == ProviderTPM {
		return providerNameTPM
	}
	return providerNameKSP
}

func openNamedProvider(name string) (keyHandle, error) {
	var p keyHandle
	r, _, _ := openProvider.Call(uintptr(unsafe.Pointer(&p)), uintptr(unsafe.Pointer(windows.StringToUTF16Ptr(name))), 0)
	return p, checked("open_provider", r)
}

// openAlias tries the TPM before the software provider.
func openAlias(alias string) (keyHandle, string, error) {
	var lastErr error
	for _, name := range openProviders() {
		p, err := openNamedProvider(providerName(name))
		if err != nil {
			lastErr = err
			continue
		}
		k, err := p.open(alias)
		p.close()
		if err == nil {
			return k, name, nil
		}
		lastErr = err
	}
	if lastErr == nil {
		lastErr = errors.New("open_key: no provider available")
	}
	return 0, "", lastErr
}

// deleteAlias ignores a provider that is unavailable or a key absent there.
func deleteAlias(provider, alias string) error {
	p, err := openNamedProvider(providerName(provider))
	if err != nil {
		return nil
	}
	defer p.close()
	k, err := p.open(alias)
	if err != nil {
		if errors.Is(err, syscall.Errno(windows.NTE_BAD_KEYSET)) {
			return nil
		}
		return err
	}
	defer k.close()
	r, _, _ := deleteKey.Call(uintptr(k), 0)
	return checked("delete_key", r)
}

// deleteAliasAll keeps exactly one key per owner after a replace.
func deleteAliasAll(alias string) error {
	for _, name := range openProviders() {
		if err := deleteAlias(name, alias); err != nil {
			return err
		}
	}
	return nil
}

func (p keyHandle) open(alias string) (keyHandle, error) {
	sid, ok := strings.CutPrefix(alias, prefix)
	if !ok || !validSID(sid) {
		return 0, errors.New("invalid device key alias")
	}
	if err := requireConsoleUser(sid); err != nil {
		return 0, err
	}
	var k keyHandle
	r, _, _ := openKey.Call(uintptr(p), uintptr(unsafe.Pointer(&k)), uintptr(unsafe.Pointer(windows.StringToUTF16Ptr(alias))), 0, machine|silent)
	return k, checked("open_key", r)
}

// requireConsoleUser enforces that a LocalSystem core (a Windows service or an
// elevated installer) opens only the key of a user who is signed in on this
// machine right now. A machine key is readable by SYSTEM, so without this
// check the key of a user who is not even logged on could be borrowed. Any
// session counts, not only the console: a remote desktop user or one behind
// fast user switching still owns their line. Sessions WTSQueryUserToken gives
// no token for are skipped (its documentation does not cover disconnected
// sessions; skipping is never looser than the console-only check). A normal
// user process is left to the DACL.
func requireConsoleUser(aliasSID string) error {
	token := windows.GetCurrentProcessToken()
	user, err := token.GetTokenUser()
	if err != nil {
		return err
	}
	if user.User.Sid.String() != localSystemSID {
		return nil
	}
	signedIn, err := signedInUserSIDs()
	if err != nil {
		return fmt.Errorf("alias_owner_mismatch: %w", err)
	}
	for _, sid := range signedIn {
		if strings.EqualFold(sid, aliasSID) {
			return nil
		}
	}
	return errors.New("alias_owner_mismatch")
}

// signedInUserSIDs lists the user of every session that has one.
func signedInUserSIDs() ([]string, error) {
	var sessions *windows.WTS_SESSION_INFO
	var count uint32
	if err := windows.WTSEnumerateSessions(0, 0, 1, &sessions, &count); err != nil {
		return nil, err
	}
	defer windows.WTSFreeMemory(uintptr(unsafe.Pointer(sessions)))
	var sids []string
	for _, session := range unsafe.Slice(sessions, count) {
		var token windows.Token
		// Sessions without a signed-in user (services, the listener) have no
		// token; skip them.
		if windows.WTSQueryUserToken(session.SessionID, &token) != nil {
			continue
		}
		user, err := token.GetTokenUser()
		if err == nil {
			sids = append(sids, user.User.Sid.String())
		}
		token.Close()
	}
	return sids, nil
}

func (k keyHandle) publicKey() ([]byte, error) {
	var blob [72]byte
	var size uint32
	r, _, _ := exportKey.Call(uintptr(k), 0, uintptr(unsafe.Pointer(windows.StringToUTF16Ptr("ECCPUBLICBLOB"))), 0, uintptr(unsafe.Pointer(&blob[0])), uintptr(len(blob)), uintptr(unsafe.Pointer(&size)), silent)
	if err := checked("export_public", r); err != nil {
		return nil, err
	}
	if size != uint32(len(blob)) {
		return nil, errors.New("invalid ECDSA public blob size")
	}
	return publicSPKI(blob[:])
}

func (k keyHandle) sign(digest []byte) ([]byte, error) {
	var raw [64]byte
	var size uint32
	r, _, _ := signHash.Call(uintptr(k), 0, uintptr(unsafe.Pointer(&digest[0])), uintptr(len(digest)), uintptr(unsafe.Pointer(&raw[0])), uintptr(len(raw)), uintptr(unsafe.Pointer(&size)), silent)
	if err := checked("sign_hash", r); err != nil {
		return nil, err
	}
	if size != uint32(len(raw)) {
		return nil, errors.New("invalid ECDSA signature size")
	}
	return signatureDER(raw[:])
}

func (k keyHandle) property(name string, flags uintptr) ([]byte, error) {
	prop := windows.StringToUTF16Ptr(name)
	var size uint32
	r, _, _ := getProperty.Call(uintptr(k), uintptr(unsafe.Pointer(prop)), 0, 0, uintptr(unsafe.Pointer(&size)), flags)
	if err := checked("get_property_size", r); err != nil {
		return nil, err
	}
	if size == 0 || size > 1<<16 {
		return nil, errors.New("invalid key property size")
	}
	value := make([]byte, size)
	r, _, _ = getProperty.Call(uintptr(k), uintptr(unsafe.Pointer(prop)), uintptr(unsafe.Pointer(&value[0])), uintptr(len(value)), uintptr(unsafe.Pointer(&size)), flags)
	if err := checked("get_property", r); err != nil {
		return nil, err
	}
	return value[:size], nil
}
