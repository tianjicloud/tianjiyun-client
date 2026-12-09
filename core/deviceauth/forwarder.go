package deviceauth

import (
	"bytes"
	"context"
	"crypto/tls"
	"errors"
	"io"
	"net"
	"strings"
	"sync"
	"time"
)

const forwarderDialTimeout = 15 * time.Second

// Tunables for the assured line. They are variables so tests can shorten them;
// production keeps the operator-chosen values. maxConcurrentAssured sits below
// the gateway's per-device cap (512) so excess connections queue here instead
// of being closed by the gateway after a handshake it will not serve.
var (
	maxConcurrentAssured = 448
	maxQueuedAssured     = 512
	queueWait            = 30 * time.Second
	assuredReplayLimit   = 64 << 10

	assuredNetworkRetryDelays  = []time.Duration{300 * time.Millisecond, 600 * time.Millisecond, 1200 * time.Millisecond}
	assuredNetworkFailureAfter = 10 * time.Second
	assuredNetworkFailureLimit = 8
	assuredWriteTimeout        = 15 * time.Second
)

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

	slots   chan struct{}
	queueMu sync.Mutex
	queued  int

	netFail networkFailures
}

// networkFailures tracks consecutive network-level failures (dial errors,
// handshake EOF/reset, timeouts). A single network failure is the gateway
// shedding load, not a refusal; only when the gateway has failed repeatedly
// with no successful session for a while does it count as refusal.
type networkFailures struct {
	mu          sync.Mutex
	count       int
	lastSuccess time.Time
	now         func() time.Time
}

func (n *networkFailures) clock() time.Time {
	if n.now != nil {
		return n.now()
	}
	return time.Now()
}

// failed records one network failure and reports whether the streak has
// crossed into "the gateway is down": at least the limit of consecutive
// failures with no success in the recent window.
func (n *networkFailures) failed() bool {
	n.mu.Lock()
	defer n.mu.Unlock()
	n.count++
	noRecent := n.lastSuccess.IsZero() || n.clock().Sub(n.lastSuccess) >= assuredNetworkFailureAfter
	return n.count >= assuredNetworkFailureLimit && noRecent
}

// succeeded clears the streak; any accepted session means the gateway is alive.
func (n *networkFailures) succeeded() {
	n.mu.Lock()
	n.count = 0
	n.lastSuccess = n.clock()
	n.mu.Unlock()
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
	f := &Forwarder{
		gateAddr: gateAddr,
		source:   source,
		ln:       ln,
		slots:    make(chan struct{}, maxConcurrentAssured),
	}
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

// authErrorPhrases identify a TLS alert that means the gateway does not accept
// this device's certificate, as opposed to a network or rate-limit reset. The
// crypto/tls package exposes AlertError's value but not the individual alert
// constants, so match the human-readable string it produces.
var authErrorPhrases = []string{
	"bad certificate",
	"unknown certificate authority",
	"certificate required",
	"expired certificate",
	"revoked certificate",
	"unknown certificate",
	"unsupported certificate",
}

func isDeviceRejection(err error) bool {
	if err == nil {
		return false
	}
	var certErr *tls.CertificateVerificationError
	if errors.As(err, &certErr) {
		return true
	}
	var alert tls.AlertError
	if errors.As(err, &alert) {
		msg := strings.ToLower(alert.Error())
		for _, phrase := range authErrorPhrases {
			if strings.Contains(msg, phrase) {
				return true
			}
		}
	}
	msg := strings.ToLower(err.Error())
	for _, phrase := range authErrorPhrases {
		if strings.Contains(msg, phrase) {
			return true
		}
	}
	return false
}

func (f *Forwarder) fail() {
	if event := f.backoff.Fail(); event != BackoffNone && f.OnBackoff != nil {
		f.OnBackoff(event)
	}
}

// acquireSlot claims one of the concurrent gateway slots, waiting up to
// queueWait for one to free. Only actual waiters count against the queue cap;
// a connection beyond both limits is refused locally without failing the
// whole device.
func (f *Forwarder) acquireSlot() bool {
	select {
	case f.slots <- struct{}{}:
		return true
	default:
	}

	f.queueMu.Lock()
	if f.queued >= maxQueuedAssured {
		f.queueMu.Unlock()
		return false
	}
	f.queued++
	f.queueMu.Unlock()

	timer := time.NewTimer(queueWait)
	defer timer.Stop()
	select {
	case f.slots <- struct{}{}:
		f.queueMu.Lock()
		f.queued--
		f.queueMu.Unlock()
		return true
	case <-timer.C:
		f.queueMu.Lock()
		f.queued--
		f.queueMu.Unlock()
		return false
	}
}

func (f *Forwarder) releaseSlot() { <-f.slots }

// awaitAllowed waits out a backoff cooldown, up to queueWait, before letting a
// connection try. A gateway that gave up is closed at once; there is no point
// holding connections open.
func (f *Forwarder) awaitAllowed() bool {
	deadline := time.Now().Add(queueWait)
	for {
		wait, ok := f.backoff.RetryAfter()
		if !ok {
			return false
		}
		if wait <= 0 {
			return true
		}
		if time.Now().Add(wait).After(deadline) {
			if d := time.Until(deadline); d > 0 {
				time.Sleep(d)
			}
			wait, ok = f.backoff.RetryAfter()
			return ok && wait <= 0
		}
		time.Sleep(wait)
	}
}

func (f *Forwarder) connect(cfg Config) (net.Conn, error) {
	ctx, cancel := context.WithTimeout(context.Background(), forwarderDialTimeout)
	defer cancel()
	raw, err := DialContext(ctx, "tcp", f.gateAddr)
	if err != nil {
		return nil, err
	}
	return Handshake(ctx, raw, cfg)
}

func (f *Forwarder) handle(local net.Conn) {
	defer local.Close()
	if !f.awaitAllowed() {
		return
	}
	if !f.acquireSlot() {
		return
	}
	defer f.releaseSlot()

	cfg, ok := f.source()
	if !ok {
		return
	}

	pipe := newLocalPipe(local, assuredReplayLimit)
	defer pipe.close()

	networkRetries := 0
	rateRetries := 0
	for {
		upstream, err := f.connect(cfg)
		if err != nil {
			if isDeviceRejection(err) {
				f.fail()
				return
			}
			if f.netFail.failed() {
				f.fail()
				return
			}
			if networkRetries >= len(assuredNetworkRetryDelays) {
				return
			}
			time.Sleep(assuredNetworkRetryDelays[networkRetries])
			networkRetries++
			if !f.awaitAllowed() {
				return
			}
			continue
		}

		if err := pipe.attach(upstream); err != nil {
			_ = upstream.Close()
			if errors.Is(err, errPipeClosed) {
				return
			}
			if f.netFail.failed() {
				f.fail()
				return
			}
			if networkRetries >= len(assuredNetworkRetryDelays) {
				return
			}
			time.Sleep(assuredNetworkRetryDelays[networkRetries])
			networkRetries++
			if !f.awaitAllowed() {
				return
			}
			continue
		}

		res := readFirst(upstream)
		select {
		case <-pipe.done:
			pipe.detach(upstream)
			_ = upstream.Close()
			return
		case first := <-res:
			if first.n == 0 {
				// The gateway accepted the tunnel then closed it at once: a
				// rate-limit shed, not a refusal. Replay what the client
				// already sent on a fresh connection, within the retry budget
				// and only while the replay stays under the cap.
				pipe.detach(upstream)
				_ = upstream.Close()
				if pipe.overflowed() || rateRetries >= len(assuredNetworkRetryDelays) {
					return
				}
				time.Sleep(assuredNetworkRetryDelays[rateRetries])
				rateRetries++
				if !f.awaitAllowed() {
					return
				}
				continue
			}
			if bytes.HasPrefix(first.buf[:first.n], refusedPrefix) {
				f.fail()
				return
			}
			f.netFail.succeeded()
			if f.backoff.Succeed() && f.OnBackoff != nil {
				f.OnBackoff(BackoffRecovered)
			}
			pipe.markReplied()
			if _, werr := local.Write(first.buf[:first.n]); werr != nil {
				return
			}
			_, _ = io.Copy(local, upstream)
			return
		}
	}
}

type firstRead struct {
	n   int
	buf []byte
}

func readFirst(upstream net.Conn) <-chan firstRead {
	ch := make(chan firstRead, 1)
	go func() {
		buf := make([]byte, 32<<10)
		n, _ := upstream.Read(buf)
		ch <- firstRead{n: n, buf: buf}
	}()
	return ch
}

var errPipeClosed = errors.New("deviceauth: local connection closed")

// localPipe reads the local client once and forwards its bytes to whichever
// upstream is attached. It remembers the first assuredReplayLimit bytes so a
// rate-limited session can be retried without losing what the client already
// sent.
type localPipe struct {
	local        net.Conn
	limit        int
	writeTimeout time.Duration

	mu       sync.Mutex
	cond     *sync.Cond
	upstream net.Conn
	replay   []byte
	sent     int
	overflow bool
	replied  bool
	closed   bool
	done     chan struct{}
}

func newLocalPipe(local net.Conn, limit int) *localPipe {
	p := &localPipe{
		local:        local,
		limit:        limit,
		writeTimeout: assuredWriteTimeout,
		done:         make(chan struct{}),
	}
	p.cond = sync.NewCond(&p.mu)
	go p.run()
	return p
}

func (p *localPipe) run() {
	defer close(p.done)
	buf := make([]byte, 32<<10)
	for {
		n, err := p.local.Read(buf)
		if n > 0 && !p.forward(buf[:n]) {
			return
		}
		if err != nil {
			return
		}
	}
}

func (p *localPipe) forward(b []byte) bool {
	p.mu.Lock()
	defer p.mu.Unlock()
	for p.upstream == nil && !p.closed {
		p.cond.Wait()
	}
	if p.closed {
		return false
	}
	upstream := p.upstream
	if !p.replied {
		room := p.limit - len(p.replay)
		if room > len(b) {
			room = len(b)
		}
		if room > 0 {
			p.replay = append(p.replay, b[:room]...)
		}
		p.sent += len(b)
		if p.sent > p.limit {
			p.overflow = true
		}
	}
	_ = upstream.SetWriteDeadline(time.Now().Add(p.writeTimeout))
	_, err := upstream.Write(b)
	_ = upstream.SetWriteDeadline(time.Time{})
	if err != nil && p.upstream == upstream {
		p.upstream = nil
	}
	return true
}

// attach replays anything the client already sent and makes upstream the live
// writer. The replay buffer is kept until a real reply arrives so a second
// retry can replay the same bytes again. It returns errPipeClosed when the
// local side went away first.
func (p *localPipe) attach(upstream net.Conn) error {
	p.mu.Lock()
	defer p.mu.Unlock()
	if p.closed {
		return errPipeClosed
	}
	if len(p.replay) > 0 {
		_ = upstream.SetWriteDeadline(time.Now().Add(p.writeTimeout))
		_, err := upstream.Write(p.replay)
		_ = upstream.SetWriteDeadline(time.Time{})
		if err != nil {
			return err
		}
	}
	p.upstream = upstream
	p.cond.Broadcast()
	return nil
}

func (p *localPipe) detach(upstream net.Conn) {
	p.mu.Lock()
	if p.upstream == upstream {
		p.upstream = nil
		p.cond.Broadcast()
	}
	p.mu.Unlock()
}

func (p *localPipe) markReplied() {
	p.mu.Lock()
	p.replied = true
	p.replay = nil
	p.sent = 0
	p.mu.Unlock()
}

func (p *localPipe) overflowed() bool {
	p.mu.Lock()
	defer p.mu.Unlock()
	return p.overflow
}

func (p *localPipe) close() {
	p.mu.Lock()
	p.closed = true
	upstream := p.upstream
	p.upstream = nil
	p.cond.Broadcast()
	p.mu.Unlock()
	if upstream != nil {
		_ = upstream.Close()
	}
}
