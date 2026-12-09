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
	prefix       = "TianjiCloud-device-"
	machine      = 0x20
	silent       = 0x40
	providerName = "Microsoft Software Key Storage Provider"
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

func provider() (keyHandle, error) {
	var p keyHandle
	r, _, _ := openProvider.Call(uintptr(unsafe.Pointer(&p)), uintptr(unsafe.Pointer(windows.StringToUTF16Ptr(providerName))), 0)
	return p, checked("open_provider", r)
}

func (p keyHandle) open(alias string) (keyHandle, error) {
	sid, ok := strings.CutPrefix(alias, prefix)
	if !ok || !validSID(sid) {
		return 0, errors.New("invalid device key alias")
	}
	var k keyHandle
	r, _, _ := openKey.Call(uintptr(p), uintptr(unsafe.Pointer(&k)), uintptr(unsafe.Pointer(windows.StringToUTF16Ptr(alias))), 0, machine|silent)
	return k, checked("open_key", r)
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
