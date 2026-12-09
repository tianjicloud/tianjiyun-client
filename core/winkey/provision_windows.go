//go:build windows

package winkey

import (
	"bytes"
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

func provision(sid, requested string, replace bool) (providerOutcome, []byte, error) {
	alias := prefix + sid
	sd, err := windows.SecurityDescriptorFromString("D:P(A;;GA;;;SY)(A;;GA;;;BA)(A;;GR;;;" + sid + ")")
	if err != nil {
		return providerOutcome{}, nil, err
	}
	// Replace clears both providers first so migrating KSP<->TPM leaves one key.
	if replace {
		if err := deleteAliasAll(alias); err != nil {
			return providerOutcome{}, nil, err
		}
	} else if k, name, err := openAlias(alias); err == nil {
		// Reuse whichever key the signer will open first; minting a second key
		// in another provider would leave the signer bound to the wrong one.
		defer k.close()
		spki, err := validate(k, sid)
		if err != nil {
			return providerOutcome{}, nil, err
		}
		return providerOutcome{Provider: name}, spki, nil
	}
	var fallbackErr error
	for _, name := range provisionProviders(requested) {
		spki, err := provisionOne(name, alias, sd)
		if err != nil {
			if name != ProviderTPM {
				return providerOutcome{}, nil, err
			}
			fallbackErr = err
			_ = deleteAlias(name, alias)
			continue
		}
		return resolveOutcome(requested, name, fallbackErr), spki, nil
	}
	if fallbackErr == nil {
		fallbackErr = windows.ERROR_INVALID_DATA
	}
	return providerOutcome{}, nil, fallbackErr
}

func provisionOne(provider, alias string, sd *windows.SECURITY_DESCRIPTOR) ([]byte, error) {
	p, err := openNamedProvider(providerName(provider))
	if err != nil {
		return nil, err
	}
	defer p.close()
	owner := strings.TrimPrefix(alias, prefix)
	k, err := p.open(alias)
	switch {
	case err == nil:
		defer k.close()
		return validate(k, owner)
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
	return validate(k, owner)
}

func run(args []string) (string, providerOutcome, []byte, error) {
	if len(args) == 0 || (args[0] != "provision" && args[0] != "replace") {
		return "", providerOutcome{}, nil, fmt.Errorf("invalid_arguments: %w", windows.ERROR_INVALID_PARAMETER)
	}
	replace := args[0] == "replace"
	var sid string
	provider := ProviderKSP
	for i := 1; i < len(args); i++ {
		switch args[i] {
		case "--owner-sid":
			if i+1 >= len(args) || !validSID(args[i+1]) {
				return "", providerOutcome{}, nil, fmt.Errorf("invalid_arguments: %w", windows.ERROR_INVALID_PARAMETER)
			}
			sid = args[i+1]
			i++
		case "--provider":
			if i+1 >= len(args) || !validProvider(args[i+1]) {
				return "", providerOutcome{}, nil, fmt.Errorf("invalid_arguments: %w", windows.ERROR_INVALID_PARAMETER)
			}
			provider = args[i+1]
			i++
		default:
			return "", providerOutcome{}, nil, fmt.Errorf("invalid_arguments: %w", windows.ERROR_INVALID_PARAMETER)
		}
	}
	if sid == "" {
		user, err := windows.GetCurrentProcessToken().GetTokenUser()
		if err != nil {
			return "", providerOutcome{}, nil, err
		}
		sid = user.User.Sid.String()
	}
	// An installer or service running as SYSTEM would otherwise mint a machine
	// key owned by a non-user SID that no signed-in user can use. Only a real
	// user account may own the device key.
	if !userSID(sid) {
		return "", providerOutcome{}, nil, fmt.Errorf("system_account: %w", windows.ERROR_INVALID_PARAMETER)
	}
	if !windows.GetCurrentProcessToken().IsElevated() {
		return "", providerOutcome{}, nil, fmt.Errorf("elevation_required: %w", windows.ERROR_ELEVATION_REQUIRED)
	}
	outcome, spki, err := provision(sid, provider, replace)
	return prefix + sid, outcome, spki, err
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
	alias, outcome, spki, err := run(rest)
	payload := map[string]any{}
	code := 0
	if err == nil {
		payload["ok"] = true
		payload["alias"] = alias
		payload["spki"] = spki
		for key, value := range outcome.fields() {
			payload[key] = value
		}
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
