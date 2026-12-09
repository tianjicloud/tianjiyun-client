package winkey

import (
	"encoding/binary"
	"errors"
	"fmt"
	"strings"
)

const (
	accessAllowedAceType = 0x00
	accessDeniedAceType  = 0x01
	seDaclPresent        = 0x0004
	localSystemSID       = "S-1-5-18"
	builtinAdminsSID     = "S-1-5-32-544"

	// The owner may read and use the key but must never be able to loosen its
	// own protection: those rights belong to an administrator. A denied or
	// inherited ACE cannot widen access, so only the allow masks matter.
	ownerForbiddenMask = 0x00040000 | 0x00080000 | 0x00010000 | 0x10000000 | 0x40000000
)

type allowedAce struct {
	sid  string
	mask uint32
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
	allowed := make([]allowedAce, 0, aceCount)
	for offset := 8; aceCount > 0; aceCount-- {
		if offset+8 > aclSize {
			return invalid
		}
		aceType := acl[offset]
		aceSize := int(binary.LittleEndian.Uint16(acl[offset+2 : offset+4]))
		if aceSize < 8 || offset+aceSize > aclSize {
			return invalid
		}
		switch aceType {
		case accessAllowedAceType:
			if aceSize < 16 {
				return invalid
			}
			sid, err := sidString(acl[offset+8 : offset+aceSize])
			if err != nil {
				return invalid
			}
			mask := binary.LittleEndian.Uint32(acl[offset+4 : offset+8])
			allowed = append(allowed, allowedAce{sid: sid, mask: mask})
		case accessDeniedAceType:
			// A deny entry is not expected, but it cannot widen access; the
			// allow set below still has to be exactly the three owners.
		default:
			return invalid
		}
		offset += aceSize
	}
	if len(allowed) != 3 {
		return invalid
	}
	seen := map[string]bool{}
	for _, ace := range allowed {
		if ace.sid != localSystemSID && ace.sid != builtinAdminsSID && ace.sid != ownerSID {
			return invalid
		}
		if seen[ace.sid] {
			return invalid
		}
		seen[ace.sid] = true
		if ace.sid == ownerSID && ace.mask&ownerForbiddenMask != 0 {
			return invalid
		}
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
