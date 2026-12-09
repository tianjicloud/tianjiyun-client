//go:build windows

package winkey

import (
	"bytes"
	"encoding/binary"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"os"
	"strings"
	"syscall"
	"unsafe"

	"golang.org/x/sys/windows"
)

const (
	accessAllowedAceType = 0x00
	seDaclPresent        = 0x0004
	localSystemSID       = "S-1-5-18"
	builtinAdminsSID     = "S-1-5-32-544"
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
	r, _, _ = finalizeKey.Call(uintptr(k), 0)
	return checked("finalize_key", r)
}

// validate reopens an existing key and confirms it is still the key this
// process may hand out: export stays disabled and the DACL grants exactly the
// system, the built-in administrators and the owner. The ACE permissions are
// deliberately not compared textually: the KSP rewrites generic rights
// (GA/GR) into concrete bits, so the SDDL read back never matches the string
// that created it.
func validate(k keyHandle, ownerSID string) ([]byte, error) {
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
	if err := validateDACL(raw, ownerSID); err != nil {
		return nil, err
	}
	return k.publicKey()
}

func validateDACL(sd []byte, ownerSID string) error {
	invalid := errors.New("invalid_dacl")
	if len(sd) < 20 {
		return invalid
	}
	if binary.LittleEndian.Uint16(sd[2:4])&seDaclPresent == 0 {
		return invalid
	}
	daclOffset := int(binary.LittleEndian.Uint32(sd[16:20]))
	if daclOffset == 0 || daclOffset+8 > len(sd) {
		return invalid
	}
	acl := sd[daclOffset:]
	aclSize := int(binary.LittleEndian.Uint16(acl[2:4]))
	aceCount := int(binary.LittleEndian.Uint16(acl[4:6]))
	if aclSize < 8 || daclOffset+aclSize > len(sd) {
		return invalid
	}
	allowed := make([]string, 0, aceCount)
	for offset := 8; aceCount > 0; aceCount-- {
		if offset+8 > aclSize {
			return invalid
		}
		aceType := acl[offset]
		aceSize := int(binary.LittleEndian.Uint16(acl[offset+2 : offset+4]))
		if aceSize < 8 || offset+aceSize > aclSize {
			return invalid
		}
		if aceType == accessAllowedAceType && aceSize > 8 {
			sid, err := sidString(acl[offset+8 : offset+aceSize])
			if err != nil {
				return invalid
			}
			allowed = append(allowed, sid)
		}
		offset += aceSize
	}
	if len(allowed) != 3 {
		return invalid
	}
	seen := map[string]bool{}
	for _, sid := range allowed {
		if sid != localSystemSID && sid != builtinAdminsSID && sid != ownerSID {
			return invalid
		}
		if seen[sid] {
			return invalid
		}
		seen[sid] = true
	}
	if !seen[localSystemSID] || !seen[builtinAdminsSID] || !seen[ownerSID] {
		return invalid
	}
	return nil
}

func sidString(raw []byte) (string, error) {
	if len(raw) < 8 {
		return "", errors.New("short sid")
	}
	subAuthorityCount := int(raw[1])
	if subAuthorityCount > 15 || 8+4*subAuthorityCount > len(raw) {
		return "", errors.New("invalid sid")
	}
	var authority uint64
	for _, b := range raw[2:8] {
		authority = authority<<8 | uint64(b)
	}
	var b strings.Builder
	fmt.Fprintf(&b, "S-%d-%d", raw[0], authority)
	for i := 0; i < subAuthorityCount; i++ {
		fmt.Fprintf(&b, "-%d", binary.LittleEndian.Uint32(raw[8+4*i:]))
	}
	return b.String(), nil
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
		return validate(k, sid)
	case err == nil:
		r, _, _ := deleteKey.Call(uintptr(k), 0)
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
	return validate(k, sid)
}

func run(args []string) (string, []byte, error) {
	var sid string
	replace := false
	if len(args) == 0 || (args[0] != "provision" && args[0] != "replace") {
		return "", nil, fmt.Errorf("invalid_arguments: %w", windows.ERROR_INVALID_PARAMETER)
	}
	replace = args[0] == "replace"
	switch {
	case len(args) == 1:
		user, err := windows.GetCurrentProcessToken().GetTokenUser()
		if err != nil {
			return "", nil, err
		}
		sid = user.User.Sid.String()
	case len(args) == 3 && args[1] == "--owner-sid" && userSID(args[2]):
		sid = args[2]
	default:
		return "", nil, fmt.Errorf("invalid_arguments: %w", windows.ERROR_INVALID_PARAMETER)
	}
	// An installer or service running as SYSTEM would otherwise mint a machine
	// key owned by a non-user SID that no signed-in user can use. Only a real
	// user account may own the device key.
	if !userSID(sid) {
		return "", nil, fmt.Errorf("system_account: %w", windows.ERROR_INVALID_PARAMETER)
	}
	if !windows.GetCurrentProcessToken().IsElevated() {
		return "", nil, fmt.Errorf("elevation_required: %w", windows.ERROR_ELEVATION_REQUIRED)
	}
	spki, err := provision(sid, replace)
	return prefix + sid, spki, err
}

func takeStatusFile(args []string) (string, []string) {
	rest := make([]string, 0, len(args))
	var statusFile string
	for i := 0; i < len(args); i++ {
		if args[i] == "--status-file" && i+1 < len(args) {
			statusFile = args[i+1]
			i++
			continue
		}
		rest = append(rest, args[i])
	}
	return statusFile, rest
}

func Command(args []string, out io.Writer) int {
	statusFile, rest := takeStatusFile(args)
	alias, spki, err := run(rest)
	payload := map[string]any{}
	code := 0
	if err == nil {
		payload["ok"] = true
		payload["alias"] = alias
		payload["spki"] = spki
	} else {
		var status syscall.Errno
		if !errors.As(err, &status) {
			status = windows.ERROR_INVALID_DATA
		}
		code = int(uint32(status))
		name, _, _ := strings.Cut(err.Error(), ":")
		payload["ok"] = false
		payload["code"] = name
		payload["status"] = fmt.Sprintf("0x%08X", uint32(status))
	}
	data, _ := json.Marshal(payload)
	data = append(data, '\n')
	if _, werr := out.Write(data); werr != nil && code == 0 {
		code = 1
	}
	// The app elevates through ShellExecute, which drops the child's stdout;
	// an optional status file still carries the reason and NTSTATUS back.
	if statusFile != "" {
		// The path comes from the unelevated caller: create a new file only,
		// so an elevated run never follows a planted link to overwrite one.
		if werr := writeNewFile(statusFile, data); werr != nil && code == 0 {
			code = 1
		}
	}
	return code
}

func writeNewFile(path string, data []byte) error {
	f, err := os.OpenFile(path, os.O_WRONLY|os.O_CREATE|os.O_EXCL, 0o600)
	if err != nil {
		return err
	}
	if _, err := f.Write(data); err != nil {
		f.Close()
		return err
	}
	return f.Close()
}

// userSID accepts only a local/domain account (S-1-5-21-…) or an Entra ID
// account (S-1-12-1-…): a group or well-known SID (Everyone, Users) must
// never become the owner the key is granted to.
func userSID(s string) bool {
	return validSID(s) && (strings.HasPrefix(s, "S-1-5-21-") || strings.HasPrefix(s, "S-1-12-1-"))
}
