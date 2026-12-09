package deviceauth

import (
	"sync"
	"time"
)

// Logf, when set, receives the assured line's diagnostic lines. They land in
// the customer's uploaded log, so "why is it slow" can be answered from the
// log alone: whether connections waited for a local slot, how long, whether
// the gateway handshake had to be retried, and why the device backed off.
var Logf func(format string, args ...any)

// statsInterval bounds how often the summary line is written, so a busy
// desktop does not flood the log.
var statsInterval = 30 * time.Second

type lineStats struct {
	mu            sync.Mutex
	queued        int
	maxWait       time.Duration
	queueTimeouts int
	queueFull     int
	retries       int
	retryGiveUps  int
	lastErr       string
	lastReport    time.Time
}

func (s *lineStats) pending() bool {
	return s.queued+s.queueTimeouts+s.queueFull+s.retries+s.retryGiveUps > 0
}

func (f *Forwarder) logf(format string, args ...any) {
	if f.logSink != nil {
		f.logSink(format, args...)
		return
	}
	if Logf != nil {
		Logf(format, args...)
	}
}

// note records one event and writes the summary when it is due.
func (f *Forwarder) note(update func(s *lineStats)) {
	s := &f.stats
	s.mu.Lock()
	update(s)
	now := time.Now()
	if !s.pending() || now.Sub(s.lastReport) < statsInterval {
		s.mu.Unlock()
		return
	}
	line := []any{len(assuredSlotChannel()), assuredWaiting(), s.queued, s.maxWait.Round(time.Millisecond),
		s.queueTimeouts, s.queueFull, s.retries, s.retryGiveUps, s.lastErr}
	s.queued, s.maxWait, s.queueTimeouts, s.queueFull = 0, 0, 0, 0
	s.retries, s.retryGiveUps, s.lastErr = 0, 0, ""
	s.lastReport = now
	s.mu.Unlock()
	f.logf("[DeviceAuth] assured line busy: in-flight=%d waiting=%d queued=%d max-wait=%s "+
		"queue-timeouts=%d queue-full=%d handshake-retries=%d handshake-gave-up=%d last-error=%q", line...)
}

func assuredWaiting() int {
	assuredLimits.Lock()
	defer assuredLimits.Unlock()
	return assuredLimits.queued
}
