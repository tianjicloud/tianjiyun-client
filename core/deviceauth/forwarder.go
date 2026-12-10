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
	"sync/atomic"
	"syscall"
	"time"
)

const forwarderDialTimeout = 15 * time.Second

// A handshake slower than suspectAfter, or any network failure, is worth a test
// of the line; suspectEvery spaces those tests out.
const (
	suspectAfter = 3 * time.Second
	suspectEvery = 5 * time.Second
)

// Tunables for the assured line. They are variables so tests can shorten them;
// production keeps the operator-chosen values. maxConcurrentAssured sits below
// the gateway's per-device cap (512) so excess connections queue here instead
// of being closed by the gateway after a handshake it will not serve.
var (
	maxConcurrentAssured = 448
	maxQueuedAssured     = 512
	queueWait            = 30 * time.Second

	// The gateway closes handshakes past 32 in flight from one IP. A TPM signs
	// one at a time (about 15 ms each), so a burst piles up without this cap.
	maxAssuredHandshakes = 24

	assuredNetworkRetryDelays  = []time.Duration{300 * time.Millisecond, 600 * time.Millisecond, 1200 * time.Millisecond}
	assuredNetworkFailureAfter = 10 * time.Second
	assuredNetworkFailureLimit = 8
)

// One device runs one core process, and every forwarder on it shares the same
// gateway cap: the gateway limits the device, not each gateway address. The
// slots and queue are therefore package-level, not per Forwarder.
var assuredLimits struct {
	sync.Mutex
	slots      chan struct{}
	handshakes chan struct{}
	queued     int
}

func assuredSlotChannel() chan struct{} {
	assuredLimits.Lock()
	defer assuredLimits.Unlock()
	if assuredLimits.slots == nil {
		assuredLimits.slots = make(chan struct{}, maxConcurrentAssured)
	}
	return assuredLimits.slots
}

// acquireHandshake claims a handshake turn and returns its release, or nil
// when none freed within queueWait.
func acquireHandshake() func() {
	assuredLimits.Lock()
	if assuredLimits.handshakes == nil {
		assuredLimits.handshakes = make(chan struct{}, maxAssuredHandshakes)
	}
	turns := assuredLimits.handshakes
	assuredLimits.Unlock()
	timer := time.NewTimer(queueWait)
	defer timer.Stop()
	select {
	case turns <- struct{}{}:
		return func() { <-turns }
	case <-timer.C:
		return nil
	}
}

// resetAssuredLimits drops the shared slots and queue; tests call it so one
// case's limits and waiters never leak into the next.
func resetAssuredLimits() {
	assuredLimits.Lock()
	assuredLimits.slots = nil
	assuredLimits.handshakes = nil
	assuredLimits.queued = 0
	assuredLimits.Unlock()
}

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
	// OnSuspect, when set, hears that the gateway may be unreachable, long
	// before the failures add up to a backoff.
	OnSuspect   func()
	lastSuspect atomic.Int64

	netFail networkFailures
	stats   lineStats
	// logSink overrides Logf for one forwarder (tests).
	logSink func(format string, args ...any)
}

// networkFailures tracks consecutive network-level failures (dial errors,
// handshake EOF/reset, timeouts). A single network failure is the gateway
// shedding load, not a refusal; only when the gateway has failed repeatedly
// with no successful session for a while does it count as refusal.
type networkFailures struct {
	mu          sync.Mutex
	count       int
	gen         uint64
	firstFail   time.Time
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
// failures with no success in the recent window. It returns the generation at
// the decision so the caller can refuse to back off if a success lands before
// it acts.
func (n *networkFailures) failed() (outage bool, gen uint64) {
	n.mu.Lock()
	defer n.mu.Unlock()
	now := n.clock()
	if n.count == 0 {
		n.firstFail = now
	}
	n.count++
	// Both enough failures and enough time since the streak began: a burst
	// of simultaneous handshake failures at start-up is congestion, not an
	// outage. A success after the streak began clears it (succeeded).
	return n.count >= assuredNetworkFailureLimit &&
		now.Sub(n.firstFail) >= assuredNetworkFailureAfter, n.gen
}

// succeeded clears the streak; any accepted session means the gateway is alive.
// The generation bump invalidates an outage decision already in flight.
func (n *networkFailures) succeeded() {
	n.mu.Lock()
	n.count = 0
	n.gen++
	n.firstFail = time.Time{}
	n.lastSuccess = n.clock()
	n.mu.Unlock()
}

// stillFailing reports whether no success has landed since gen was read, so a
// connection that just recovered the line is not backed off by a stale verdict.
func (n *networkFailures) stillFailing(gen uint64) bool {
	n.mu.Lock()
	defer n.mu.Unlock()
	return n.gen == gen
}

func (f *Forwarder) suspect() {
	if f.OnSuspect == nil {
		return
	}
	now, last := time.Now().UnixNano(), f.lastSuspect.Load()
	if now-last >= int64(suspectEvery) && f.lastSuspect.CompareAndSwap(last, now) {
		f.OnSuspect()
	}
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

// fail backs the whole device off; reason goes to the log so a refusal can be
// told apart from a congested line.
func (f *Forwarder) fail(reason string) {
	event := f.backoff.Fail()
	if event == BackoffStarted {
		f.logf("[DeviceAuth] assured line backing off: %s", reason)
	}
	if event != BackoffNone && f.OnBackoff != nil {
		f.OnBackoff(event)
	}
}

// acquireSlot claims one of the concurrent gateway slots, waiting up to
// queueWait for one to free. Only actual waiters count against the queue cap;
// a connection beyond both limits is refused locally without failing the
// whole device. It returns the slot's release, or nil when refused.
func (f *Forwarder) acquireSlot() func() {
	slots := assuredSlotChannel()
	release := func() { <-slots }
	select {
	case slots <- struct{}{}:
		return release
	default:
	}

	assuredLimits.Lock()
	if assuredLimits.queued >= maxQueuedAssured {
		assuredLimits.Unlock()
		f.note(func(s *lineStats) { s.queueFull++ })
		return nil
	}
	assuredLimits.queued++
	assuredLimits.Unlock()

	start := time.Now()
	timer := time.NewTimer(queueWait)
	defer timer.Stop()
	select {
	case slots <- struct{}{}:
		assuredLimits.Lock()
		assuredLimits.queued--
		assuredLimits.Unlock()
		waited := time.Since(start)
		f.note(func(s *lineStats) {
			s.queued++
			if waited > s.maxWait {
				s.maxWait = waited
			}
		})
		return release
	case <-timer.C:
		assuredLimits.Lock()
		assuredLimits.queued--
		assuredLimits.Unlock()
		f.note(func(s *lineStats) { s.queueTimeouts++ })
		return nil
	}
}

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
	// The slot comes first so waiting out a cooldown is bounded by the same
	// concurrency and queue caps.
	releaseSlot := f.acquireSlot()
	if releaseSlot == nil {
		return
	}
	defer releaseSlot()
	if !f.awaitAllowed() {
		return
	}

	// Only the gateway handshake is retried: no client byte has been sent
	// yet, so a retry can never duplicate a request.
	var upstream net.Conn
	for attempt := 0; ; attempt++ {
		release := acquireHandshake()
		if release == nil {
			f.note(func(s *lineStats) { s.queueTimeouts++ })
			return
		}
		// Read the credentials per attempt: a renewal while this connection
		// waited must not be answered with the old certificate.
		cfg, ok := f.source()
		if !ok {
			release()
			return
		}
		slow := time.AfterFunc(suspectAfter, f.suspect)
		conn, err := f.connect(cfg)
		slow.Stop()
		release()
		if err == nil {
			upstream = conn
			break
		}
		if isDeviceRejection(err) {
			f.fail("gateway rejected the device certificate: " + err.Error())
			return
		}
		msg := err.Error()
		if !isNetworkError(err) {
			// A local failure (the platform signer, a bad config) says nothing
			// about the gateway: drop this connection, keep the device up.
			f.note(func(s *lineStats) { s.retryGiveUps++; s.lastErr = "local: " + msg })
			return
		}
		f.suspect()
		if outage, gen := f.netFail.failed(); outage {
			// A concurrent connection may have recovered the line between the
			// verdict and this point; do not back off a gateway that just
			// answered.
			if f.netFail.stillFailing(gen) {
				f.fail("gateway unreachable, no session for a while: " + msg)
			}
			return
		}
		if attempt >= len(assuredNetworkRetryDelays) {
			f.note(func(s *lineStats) { s.retryGiveUps++; s.lastErr = msg })
			return
		}
		f.note(func(s *lineStats) { s.retries++; s.lastErr = msg })
		time.Sleep(assuredNetworkRetryDelays[attempt])
		if !f.awaitAllowed() {
			return
		}
	}
	defer upstream.Close()
	done := make(chan struct{}, 2)
	go func() { _, _ = io.Copy(upstream, local); done <- struct{}{} }()
	go func() {
		defer func() { done <- struct{}{} }()
		// The first reply bytes decide: decoy (refused) or the inner protocol.
		// No reply at all (the target closed) says nothing either way, and it
		// is not retried: the client's bytes may already have reached the
		// target, so a replay could repeat a request.
		first := make([]byte, 32<<10)
		n, _ := upstream.Read(first)
		if n == 0 {
			return
		}
		if bytes.HasPrefix(first[:n], refusedPrefix) {
			f.fail("gateway refused the device (decoy reply)")
			return
		}
		f.netFail.succeeded()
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

// isNetworkError reports a failure of the path to the gateway (dial, reset,
// timeout, early close), as opposed to a local signing or config error.
func isNetworkError(err error) bool {
	if errors.Is(err, io.EOF) || errors.Is(err, io.ErrUnexpectedEOF) ||
		errors.Is(err, context.DeadlineExceeded) ||
		errors.Is(err, syscall.ECONNRESET) || errors.Is(err, syscall.ECONNREFUSED) ||
		errors.Is(err, syscall.ECONNABORTED) || errors.Is(err, net.ErrClosed) {
		return true
	}
	var netErr net.Error
	return errors.As(err, &netErr)
}
