package winkey

import (
	"encoding/binary"
	"testing"
)

const testOwnerSID = "S-1-5-21-1111-2222-3333-1001"

func testSID(authority uint64, subs ...uint32) []byte {
	b := make([]byte, 8+4*len(subs))
	b[0] = 1
	b[1] = byte(len(subs))
	for i := 0; i < 6; i++ {
		b[2+i] = byte(authority >> (8 * (5 - i)))
	}
	for i, s := range subs {
		binary.LittleEndian.PutUint32(b[8+4*i:], s)
	}
	return b
}

func testACE(aceType byte, mask uint32, sid []byte) []byte {
	b := make([]byte, 8+len(sid))
	b[0] = aceType
	binary.LittleEndian.PutUint16(b[2:4], uint16(len(b)))
	binary.LittleEndian.PutUint32(b[4:8], mask)
	copy(b[8:], sid)
	return b
}

func testSD(owner []byte, aces ...[]byte) []byte {
	aclSize := 8
	for _, ace := range aces {
		aclSize += len(ace)
	}
	header := make([]byte, 20)
	header[0] = 1
	binary.LittleEndian.PutUint16(header[2:4], 0x8000|seDaclPresent)
	binary.LittleEndian.PutUint32(header[4:8], 20)
	daclOffset := 20 + len(owner)
	binary.LittleEndian.PutUint32(header[16:20], uint32(daclOffset))
	acl := make([]byte, 8, aclSize)
	acl[0] = 2
	binary.LittleEndian.PutUint16(acl[2:4], uint16(aclSize))
	binary.LittleEndian.PutUint16(acl[4:6], uint16(len(aces)))
	for _, ace := range aces {
		acl = append(acl, ace...)
	}
	out := append(header, owner...)
	return append(out, acl...)
}

func TestValidateDACLAcceptsLeastPrivilegeOwner(t *testing.T) {
	owner := testSID(5, 21, 1111, 2222, 3333, 1001)
	system := testSID(5, 18)
	admins := testSID(5, 32, 544)
	sd := testSD(owner,
		testACE(accessAllowedAceType, 0x10000000, system),
		testACE(accessAllowedAceType, 0x10000000, admins),
		testACE(accessAllowedAceType, 0x00000001, owner),
	)
	if err := validateDACL(sd, testOwnerSID); err != nil {
		t.Fatalf("least-privilege owner ACE rejected: %v", err)
	}
}

func TestValidateDACLRejectsOwnerEscalation(t *testing.T) {
	owner := testSID(5, 21, 1111, 2222, 3333, 1001)
	system := testSID(5, 18)
	admins := testSID(5, 32, 544)
	for name, bit := range map[string]uint32{
		"WRITE_DAC":     0x00040000,
		"WRITE_OWNER":   0x00080000,
		"DELETE":        0x00010000,
		"GENERIC_ALL":   0x10000000,
		"GENERIC_WRITE": 0x40000000,
	} {
		t.Run(name, func(t *testing.T) {
			sd := testSD(owner,
				testACE(accessAllowedAceType, 0x10000000, system),
				testACE(accessAllowedAceType, 0x10000000, admins),
				testACE(accessAllowedAceType, 0x00000001|bit, owner),
			)
			if err := validateDACL(sd, testOwnerSID); err == nil {
				t.Fatalf("owner mask with %s must be invalid", name)
			}
		})
	}
}

func TestValidateDACLRejectsUnknownAceType(t *testing.T) {
	owner := testSID(5, 21, 1111, 2222, 3333, 1001)
	system := testSID(5, 18)
	admins := testSID(5, 32, 544)
	sd := testSD(owner,
		testACE(accessAllowedAceType, 0x10000000, system),
		testACE(accessAllowedAceType, 0x10000000, admins),
		testACE(accessAllowedAceType, 0x00000001, owner),
		testACE(0x02, 0x00000001, owner),
	)
	if err := validateDACL(sd, testOwnerSID); err == nil {
		t.Fatal("an unknown ACE type must be invalid")
	}
}

func TestValidateDACLIgnoresDeniedAce(t *testing.T) {
	owner := testSID(5, 21, 1111, 2222, 3333, 1001)
	system := testSID(5, 18)
	admins := testSID(5, 32, 544)
	sd := testSD(owner,
		testACE(accessAllowedAceType, 0x10000000, system),
		testACE(accessAllowedAceType, 0x10000000, admins),
		testACE(accessAllowedAceType, 0x00000001, owner),
		testACE(accessDeniedAceType, 0x00000001, owner),
	)
	if err := validateDACL(sd, testOwnerSID); err != nil {
		t.Fatalf("a deny ACE must not invalidate the DACL: %v", err)
	}
}
