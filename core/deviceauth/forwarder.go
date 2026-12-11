package deviceauth

import (
	"context"
	"io"
	"net"
	"sync"
	"time"
)

const forwarderDialTimeout = 15 * time.Second

// Forwarder splices loopback plaintext to the gateway over device-auth mTLS, so
// a tianji-device-auth VLESS node points here and its inner protocol runs
// unchanged on the tunnel the gateway terminates.
type Forwarder struct {
	gateAddr string
	cfg      Config
	ln       net.Listener
	closeOne sync.Once
}

func NewForwarder(gateAddr string, cfg Config) (*Forwarder, error) {
	if _, err := cfg.clientCertificate(); err != nil {
		return nil, err
	}
	ln, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		return nil, err
	}
	f := &Forwarder{gateAddr: gateAddr, cfg: cfg, ln: ln}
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

func (f *Forwarder) handle(local net.Conn) {
	defer local.Close()
	ctx, cancel := context.WithTimeout(context.Background(), forwarderDialTimeout)
	raw, err := (&net.Dialer{}).DialContext(ctx, "tcp", f.gateAddr)
	if err != nil {
		cancel()
		return
	}
	upstream, err := Handshake(ctx, raw, f.cfg)
	cancel()
	if err != nil {
		return
	}
	defer upstream.Close()
	done := make(chan struct{}, 2)
	go func() { _, _ = io.Copy(upstream, local); done <- struct{}{} }()
	go func() { _, _ = io.Copy(local, upstream); done <- struct{}{} }()
	<-done
}
