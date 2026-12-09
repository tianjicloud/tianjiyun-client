//go:build windows

// tpmprobe checks, on a real Windows machine, what CNG can do with a
// non-exportable P-256 key: which provider, machine or user scope, and which
// accounts can sign with a key another account created.
//
//	tpmprobe create <pcp|ksp> <name> <machine|user> [sddl]
//	tpmprobe sign   <pcp|ksp> <name> <machine|user>
//	tpmprobe delete <pcp|ksp> <name> <machine|user>
package main

import (
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/sha256"
	"encoding/binary"
	"fmt"
	"math/big"
	"os"
	"os/user"
	"syscall"
	"time"
	"unsafe"
)

var (
	ncrypt                    = syscall.NewLazyDLL("ncrypt.dll")
	procOpenStorageProvider   = ncrypt.NewProc("NCryptOpenStorageProvider")
	procCreatePersistedKey    = ncrypt.NewProc("NCryptCreatePersistedKey")
	procSetProperty           = ncrypt.NewProc("NCryptSetProperty")
	procFinalizeKey           = ncrypt.NewProc("NCryptFinalizeKey")
	procOpenKey               = ncrypt.NewProc("NCryptOpenKey")
	procExportKey             = ncrypt.NewProc("NCryptExportKey")
	procSignHash              = ncrypt.NewProc("NCryptSignHash")
	procDeleteKey             = ncrypt.NewProc("NCryptDeleteKey")
	procFreeObject            = ncrypt.NewProc("NCryptFreeObject")
	advapi                    = syscall.NewLazyDLL("advapi32.dll")
	procSDDLToSD              = advapi.NewProc("ConvertStringSecurityDescriptorToSecurityDescriptorW")
)

const (
	machineKeyFlag   = 0x20
	overwriteFlag    = 0x80
	silentFlag       = 0x40
	daclSecurityInfo = 0x4
)

func u16(s string) *uint16 { p, _ := syscall.UTF16PtrFromString(s); return p }

func check(op string, r uintptr) error {
	if r != 0 {
		return fmt.Errorf("%s: 0x%08X", op, uint32(r))
	}
	return nil
}

func provider(kind string) (uintptr, error) {
	name := map[string]string{
		"pcp": "Microsoft Platform Crypto Provider",
		"ksp": "Microsoft Software Key Storage Provider",
	}[kind]
	var h uintptr
	r, _, _ := procOpenStorageProvider.Call(uintptr(unsafe.Pointer(&h)), uintptr(unsafe.Pointer(u16(name))), 0)
	return h, check("OpenStorageProvider", r)
}

func scope(s string) uintptr {
	if s == "machine" {
		return machineKeyFlag
	}
	return 0
}

func create(prov uintptr, name string, flags uintptr, sddl string) error {
	var key uintptr
	alg := u16("ECDSA_P256")
	r, _, _ := procCreatePersistedKey.Call(prov, uintptr(unsafe.Pointer(&key)), uintptr(unsafe.Pointer(alg)), uintptr(unsafe.Pointer(u16(name))), 0, flags|overwriteFlag)
	if err := check("CreatePersistedKey", r); err != nil {
		return err
	}
	defer procFreeObject.Call(key)
	policy := uint32(0) // not exportable
	r, _, _ = procSetProperty.Call(key, uintptr(unsafe.Pointer(u16("Export Policy"))), uintptr(unsafe.Pointer(&policy)), 4, 0)
	if err := check("SetProperty(ExportPolicy)", r); err != nil {
		return err
	}
	if sddl != "" {
		var sd uintptr
		var sdLen uint32
		ok, _, e := procSDDLToSD.Call(uintptr(unsafe.Pointer(u16(sddl))), 1, uintptr(unsafe.Pointer(&sd)), uintptr(unsafe.Pointer(&sdLen)))
		if ok == 0 {
			return fmt.Errorf("SDDL: %v", e)
		}
		r, _, _ = procSetProperty.Call(key, uintptr(unsafe.Pointer(u16("Security Descr"))), sd, uintptr(sdLen), daclSecurityInfo)
		if err := check("SetProperty(SecurityDescr)", r); err != nil {
			return err
		}
	}
	start := time.Now()
	r, _, _ = procFinalizeKey.Call(key, 0)
	if err := check("FinalizeKey", r); err != nil {
		return err
	}
	fmt.Printf("finalize took %v\n", time.Since(start))
	return nil
}

func open(prov uintptr, name string, flags uintptr) (uintptr, error) {
	var key uintptr
	r, _, _ := procOpenKey.Call(prov, uintptr(unsafe.Pointer(&key)), uintptr(unsafe.Pointer(u16(name))), 0, flags|silentFlag)
	return key, check("OpenKey", r)
}

func publicKey(key uintptr) (*ecdsa.PublicKey, error) {
	blobType := u16("ECCPUBLICBLOB")
	var size uint32
	r, _, _ := procExportKey.Call(key, 0, uintptr(unsafe.Pointer(blobType)), 0, 0, 0, uintptr(unsafe.Pointer(&size)), 0)
	if err := check("ExportKey(size)", r); err != nil {
		return nil, err
	}
	buf := make([]byte, size)
	r, _, _ = procExportKey.Call(key, 0, uintptr(unsafe.Pointer(blobType)), 0, uintptr(unsafe.Pointer(&buf[0])), uintptr(size), uintptr(unsafe.Pointer(&size)), 0)
	if err := check("ExportKey", r); err != nil {
		return nil, err
	}
	n := binary.LittleEndian.Uint32(buf[4:8])
	return &ecdsa.PublicKey{Curve: elliptic.P256(), X: new(big.Int).SetBytes(buf[8 : 8+n]), Y: new(big.Int).SetBytes(buf[8+n : 8+2*n])}, nil
}

func sign(key uintptr, digest []byte) ([]byte, error) {
	var size uint32
	r, _, _ := procSignHash.Call(key, 0, uintptr(unsafe.Pointer(&digest[0])), uintptr(len(digest)), 0, 0, uintptr(unsafe.Pointer(&size)), 0)
	if err := check("SignHash(size)", r); err != nil {
		return nil, err
	}
	sig := make([]byte, size)
	start := time.Now()
	r, _, _ = procSignHash.Call(key, 0, uintptr(unsafe.Pointer(&digest[0])), uintptr(len(digest)), uintptr(unsafe.Pointer(&sig[0])), uintptr(size), uintptr(unsafe.Pointer(&size)), 0)
	if err := check("SignHash", r); err != nil {
		return nil, err
	}
	fmt.Printf("sign took %v, %d bytes\n", time.Since(start), size)
	return sig[:size], nil
}

func run() error {
	if len(os.Args) < 5 {
		return fmt.Errorf("usage: tpmprobe create|sign|delete pcp|ksp name machine|user [sddl]")
	}
	who, _ := user.Current()
	if who != nil {
		fmt.Printf("running as %s\n", who.Username)
	}
	prov, err := provider(os.Args[2])
	if err != nil {
		return err
	}
	defer procFreeObject.Call(prov)
	name, flags := os.Args[3], scope(os.Args[4])
	switch os.Args[1] {
	case "create":
		sddl := ""
		if len(os.Args) > 5 {
			sddl = os.Args[5]
		}
		if err := create(prov, name, flags, sddl); err != nil {
			return err
		}
		fallthrough
	case "sign":
		key, err := open(prov, name, flags)
		if err != nil {
			return err
		}
		defer procFreeObject.Call(key)
		pub, err := publicKey(key)
		if err != nil {
			return err
		}
		digest := sha256.Sum256([]byte("tianji tpm probe"))
		raw, err := sign(key, digest[:])
		if err != nil {
			return err
		}
		half := len(raw) / 2
		ok := ecdsa.Verify(pub, digest[:], new(big.Int).SetBytes(raw[:half]), new(big.Int).SetBytes(raw[half:]))
		fmt.Printf("public X=%x\nverify r||s: %v\n", pub.X.Bytes()[:8], ok)
		if !ok {
			return fmt.Errorf("signature did not verify")
		}
	case "delete":
		key, err := open(prov, name, flags)
		if err != nil {
			return err
		}
		r, _, _ := procDeleteKey.Call(key, 0)
		return check("DeleteKey", r)
	}
	return nil
}

func main() {
	if err := run(); err != nil {
		fmt.Println("ERROR", err)
		os.Exit(1)
	}
	fmt.Println("OK")
}
