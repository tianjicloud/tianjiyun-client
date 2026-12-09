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

	wtsapi32               = windows.NewLazySystemDLL("wtsapi32.dll")
	wtsGetActiveConsoleID  = wtsapi32.NewProc("WTSGetActiveConsoleSessionId")
	wtsQueryUserToken      = wtsapi32.NewProc("WTSQueryUserToken")
	noActiveConsoleSession = ^uint32(0)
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
// elevated installer) opens only the key of the user signed in at the active
// console session. A machine key is readable by SYSTEM, so without this check
// any user's key could be borrowed. A normal user process is left to the DACL.
func requireConsoleUser(aliasSID string) error {
	token := windows.GetCurrentProcessToken()
	user, err := token.GetTokenUser()
	if err != nil {
		return err
	}
	if user.User.Sid.String() != localSystemSID {
		return nil
	}
	consoleSID, err := activeConsoleUserSID()
	if err != nil {
		return fmt.Errorf("alias_owner_mismatch: %w", err)
	}
	if !strings.EqualFold(consoleSID, aliasSID) {
		return errors.New("alias_owner_mismatch")
	}
	return nil
}

func activeConsoleUserSID() (string, error) {
	session, _, _ := wtsGetActiveConsoleID.Call()
	sessionID := uint32(session)
	if sessionID == noActiveConsoleSession {
		return "", errors.New("no active console session")
	}
	var token windows.Token
	ok, _, _ := wtsQueryUserToken.Call(uintptr(sessionID), uintptr(unsafe.Pointer(&token)))
	if ok == 0 {
		return "", errors.New("could not query the console user token")
	}
	defer token.Close()
	user, err := token.GetTokenUser()
	if err != nil {
		return "", err
	}
	return user.User.Sid.String(), nil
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
