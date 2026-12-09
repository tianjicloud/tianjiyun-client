package deviceauth

import (
	"bytes"
	"context"
	"io"
	"net"
	"sync"
	"time"
)

const forwarderDialTimeout = 15 * time.Second

// DialContext opens the raw connection to the gateway. The core points it at
// mihomo's dialer so the socket is protected from the Android VPN; a plain
// dialer would loop the gateway connection back into the core's own TUN.
var DialContext = func(ctx context.Context, network, address string) (net.Conn, error) {
	return (&net.Dialer{}).DialContext(ctx, network, address)
}

// ConfigSource returns the device certificate and signer in force; each new
// gateway connection reads it, so a renewed certificate applies without
// restarting the forwarder.
type ConfigSource func() (Config, bool)

// Forwarder splices loopback plaintext to the gateway over device-auth mTLS, so
// a tianji-device-auth VLESS node points here and its inner protocol runs
// unchanged on the tunnel the gateway terminates.
type Forwarder struct {
	gateAddr string
	source   ConfigSource
	ln       net.Listener
	closeOne sync.Once

	backoff Backoff
	// OnBackoff, when set, hears a failure streak start or give up.
	OnBackoff func(BackoffEvent)
}

// ResetBackoff lets the next connection try the gateway again at once.
func (f *Forwarder) ResetBackoff() { f.backoff.Reset() }

// Unavailable reports whether retries to the gateway have stopped.
func (f *Forwarder) Unavailable() bool { return f.backoff.GaveUp() }

func NewForwarder(gateAddr string, cfg Config) (*Forwarder, error) {
	return NewForwarderWithSource(gateAddr, cfg, func() (Config, bool) { return cfg, true })
}

// NewForwarderWithSource validates initial (the caller may hold the lock
// source takes) and reads source for every later connection.
func NewForwarderWithSource(gateAddr string, initial Config, source ConfigSource) (*Forwarder, error) {
	cfg := initial
	if _, err := cfg.clientCertificate(); err != nil {
		return nil, err
	}
	ln, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		return nil, err
	}
	f := &Forwarder{gateAddr: gateAddr, source: source, ln: ln}
	go f.serve()
	return f, nil
}

func (f *Forwarder) Addr() string { return f.ln.Addr().String() }

func (f *Forwarder) Close() error {
	f.closeOne.Do(func() { _ = f.ln.Close() })
	return nil
}

func (f *Forwarder) serve() {
	for {
		local, err := f.ln.Accept()
		if err != nil {
			return
		}
		go f.handle(local)
	}
}

// refusedPrefix: a gateway that turns the device away hands the connection to
// its decoy web server, whose first reply bytes are an HTTP status line. A
// VLESS server never starts its reply that way.
var refusedPrefix = []byte("HTTP/")

func (f *Forwarder) fail() {
	if event := f.backoff.Fail(); event != BackoffNone && f.OnBackoff != nil {
		f.OnBackoff(event)
	}
}

func (f *Forwarder) handle(local net.Conn) {
	defer local.Close()
	if !f.backoff.Allow() {
		return
	}
	cfg, ok := f.source()
	if !ok {
		return
	}
	ctx, cancel := context.WithTimeout(context.Background(), forwarderDialTimeout)
	raw, err := DialContext(ctx, "tcp", f.gateAddr)
	if err != nil {
		cancel()
		f.fail()
		return
	}
	upstream, err := Handshake(ctx, raw, cfg)
	cancel()
	if err != nil {
		f.fail()
		return
	}
	defer upstream.Close()
	done := make(chan struct{}, 2)
	go func() { _, _ = io.Copy(upstream, local); done <- struct{}{} }()
	go func() {
		defer func() { done <- struct{}{} }()
		// The first reply bytes decide: decoy (refused) or the inner protocol.
		// No reply at all (the target closed) says nothing either way.
		first := make([]byte, 32<<10)
		n, rerr := upstream.Read(first)
		if n == 0 {
			_ = rerr
			return
		}
		if n >= len(refusedPrefix) && bytes.Equal(first[:len(refusedPrefix)], refusedPrefix) {
			f.fail()
			return
		}
		if f.backoff.Succeed() && f.OnBackoff != nil {
			f.OnBackoff(BackoffRecovered)
		}
		if _, werr := local.Write(first[:n]); werr != nil {
			return
		}
		_, _ = io.Copy(local, upstream)
	}()
	<-done
}
