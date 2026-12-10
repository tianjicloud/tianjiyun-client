package deviceauth

import (
	"sync"
	"time"
)

// Backoff limits retries to a gateway that keeps refusing: cooldowns of 1, 2,
// 4 … 64 seconds, and after GiveUpAfter of continuous failure it lets through
// one connection per backoffMax until Reset (network change, app foreground,
// manual node test, a new certificate) or a success; without that one, a
// fallback group's tests could never see the gateway come back. Every other
// connection fails locally, so a refused device does not hammer the gateway or
// drain the phone.
// There is no timer: the state is only consulted when traffic arrives.
type Backoff struct {
	mu        sync.Mutex
	failures  int
	firstFail time.Time
	next      time.Time
	gaveUp    bool
	now       func() time.Time
}

// backoffBase is a variable so tests can shorten the first cooldown.
var backoffBase = time.Second

const (
	backoffMax    = 64 * time.Second
	BackoffGiveUp = 5 * time.Minute
)

// BackoffEvent tells the caller what a failure changed.
type BackoffEvent int

const (
	BackoffNone BackoffEvent = iota
	// BackoffStarted: the first failure of a streak.
	BackoffStarted
	// BackoffGaveUp: GiveUp elapsed; only a rare trial still goes through.
	BackoffGaveUp
	// BackoffRecovered: the gateway accepted the device after a streak.
	BackoffRecovered
)

func (b *Backoff) clock() time.Time {
	if b.now != nil {
		return b.now()
	}
	return time.Now()
}

// Allow reports whether a new connection may try the gateway now.
func (b *Backoff) Allow() bool {
	b.mu.Lock()
	defer b.mu.Unlock()
	if b.gaveUp {
		return false
	}
	return !b.clock().Before(b.next)
}

// RetryAfter reports how long until a new connection may try and whether it
// should wait at all. Once given up, ok is true only for the caller that takes
// the next trial.
func (b *Backoff) RetryAfter() (wait time.Duration, ok bool) {
	b.mu.Lock()
	defer b.mu.Unlock()
	if b.gaveUp {
		now := b.clock()
		if now.Before(b.next) {
			return 0, false
		}
		b.next = now.Add(backoffMax)
		return 0, true
	}
	wait = b.next.Sub(b.clock())
	if wait < 0 {
		wait = 0
	}
	return wait, true
}

// Fail records a refused attempt. Failures that land inside a running
// cooldown (connections already in flight) do not lengthen it.
func (b *Backoff) Fail() BackoffEvent {
	b.mu.Lock()
	defer b.mu.Unlock()
	if b.gaveUp {
		return BackoffNone
	}
	now := b.clock()
	if b.failures > 0 && now.Before(b.next) {
		return BackoffNone
	}
	event := BackoffNone
	if b.failures == 0 {
		b.firstFail = now
		event = BackoffStarted
	}
	if now.Sub(b.firstFail) >= BackoffGiveUp {
		b.gaveUp = true
		b.next = now.Add(backoffMax)
		return BackoffGaveUp
	}
	delay := backoffBase << min(b.failures, 6)
	if delay > backoffMax {
		delay = backoffMax
	}
	b.failures++
	b.next = now.Add(delay)
	return event
}

// Succeed ends a failure streak and reports whether there was one.
func (b *Backoff) Succeed() bool {
	b.mu.Lock()
	defer b.mu.Unlock()
	had := b.failures > 0 || b.gaveUp
	b.failures = 0
	b.firstFail = time.Time{}
	b.next = time.Time{}
	b.gaveUp = false
	return had
}

// Reset clears the streak, including a give-up.
func (b *Backoff) Reset() {
	b.mu.Lock()
	defer b.mu.Unlock()
	b.failures = 0
	b.firstFail = time.Time{}
	b.next = time.Time{}
	b.gaveUp = false
}

// GaveUp reports whether retries have stopped.
func (b *Backoff) GaveUp() bool {
	b.mu.Lock()
	defer b.mu.Unlock()
	return b.gaveUp
}
