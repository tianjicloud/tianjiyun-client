//go:build windows

package core

import "core/winkey"

func init() { SetDeviceSigner(new(winkey.Signer)) }
