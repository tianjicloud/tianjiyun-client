//go:build windows

package winkey

import (
	"bytes"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"strings"
	"syscall"
	"unsafe"

	"golang.org/x/sys/windows"
)

func create(p keyHandle, alias string, sd *windows.SECURITY_DESCRIPTOR) error {
	var k keyHandle
	r, _, _ := createKey.Call(uintptr(p), uintptr(unsafe.Pointer(&k)), uintptr(unsafe.Pointer(windows.StringToUTF16Ptr("ECDSA_P256"))), uintptr(unsafe.Pointer(windows.StringToUTF16Ptr(alias))), 0, machine)
	if err := checked("create_key", r); err != nil {
		return err
	}
	defer k.close()
	var policy uint32
	r, _, _ = setProperty.Call(uintptr(k), uintptr(unsafe.Pointer(windows.StringToUTF16Ptr("Export Policy"))), uintptr(unsafe.Pointer(&policy)), 4, 0)
	if err := checked("set_export_policy", r); err != nil {
		return err
	}
	r, _, _ = setProperty.Call(uintptr(k), uintptr(unsafe.Pointer(windows.StringToUTF16Ptr("Security Descr"))), uintptr(unsafe.Pointer(sd)), uintptr(sd.Length()), uintptr(windows.DACL_SECURITY_INFORMATION))
	if err := checked("set_dacl", r); err != nil {
		return err
	}
	r, _, _ = finalizeKey.Call(uintptr(k), silent)
	return checked("finalize_key", r)
}

func validate(k keyHandle, sd *windows.SECURITY_DESCRIPTOR) ([]byte, error) {
	policy, err := k.property("Export Policy", silent)
	if err != nil {
		return nil, err
	}
	if !bytes.Equal(policy, []byte{0, 0, 0, 0}) {
		return nil, errors.New("invalid_export_policy")
	}
	raw, err := k.property("Security Descr", uintptr(windows.DACL_SECURITY_INFORMATION))
	if err != nil {
		return nil, err
	}
	actual := (*windows.SECURITY_DESCRIPTOR)(unsafe.Pointer(&raw[0]))
	if !actual.IsValid() || actual.String() != sd.String() {
		return nil, errors.New("invalid_dacl")
	}
	return k.publicKey()
}

func provision(sid string, replace bool) ([]byte, error) {
	p, err := provider()
	if err != nil {
		return nil, err
	}
	defer p.close()
	alias := prefix + sid
	sd, err := windows.SecurityDescriptorFromString("D:P(A;;GA;;;SY)(A;;GA;;;BA)(A;;GR;;;" + sid + ")")
	if err != nil {
		return nil, err
	}
	k, err := p.open(alias)
	switch {
	case err == nil && !replace:
		defer k.close()
		return validate(k, sd)
	case err == nil:
		r, _, _ := deleteKey.Call(uintptr(k), silent)
		if err := checked("delete_key", r); err != nil {
			k.close()
			return nil, err
		}
	case !errors.Is(err, syscall.Errno(windows.NTE_BAD_KEYSET)):
		return nil, err
	}
	if err := create(p, alias, sd); err != nil && !errors.Is(err, syscall.Errno(windows.NTE_EXISTS)) {
		return nil, err
	}
	k, err = p.open(alias)
	if err != nil {
		return nil, err
	}
	defer k.close()
	return validate(k, sd)
}

func run(args []string) (string, []byte, error) {
	var sid string
	token := windows.GetCurrentProcessToken()
	switch {
	case len(args) == 1 && args[0] == "provision":
		user, err := token.GetTokenUser()
		if err != nil {
			return "", nil, err
		}
		sid = user.User.Sid.String()
	case len(args) == 3 && (args[0] == "provision" || args[0] == "replace") && args[1] == "--owner-sid" && validSID(args[2]):
		sid = args[2]
	default:
		return "", nil, fmt.Errorf("invalid_arguments: %w", windows.ERROR_INVALID_PARAMETER)
	}
	if !token.IsElevated() {
		return "", nil, fmt.Errorf("elevation_required: %w", windows.ERROR_ELEVATION_REQUIRED)
	}
	spki, err := provision(sid, args[0] == "replace")
	return prefix + sid, spki, err
}

func Command(args []string, out io.Writer) int {
	alias, spki, err := run(args)
	enc := json.NewEncoder(out)
	if err == nil {
		if enc.Encode(map[string]any{"ok": true, "alias": alias, "spki": spki}) != nil {
			return 1
		}
		return 0
	}
	var status syscall.Errno
	if !errors.As(err, &status) {
		status = windows.ERROR_INVALID_DATA
	}
	code, _, _ := strings.Cut(err.Error(), ":")
	_ = enc.Encode(map[string]any{"ok": false, "code": code, "status": fmt.Sprintf("0x%08X", uint32(status))})
	return int(uint32(status))
}
