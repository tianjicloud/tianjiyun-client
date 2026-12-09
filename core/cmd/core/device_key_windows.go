//go:build windows

package main

import (
	"core/winkey"
	"os"
)

func deviceKeyCommand(args []string) {
	if args[0] == "device-key" {
		os.Exit(winkey.Command(args[1:], os.Stdout))
	}
}
