package deviceauth

import (
	"testing"
	"time"
)

func TestBackoffDoublesThenGivesUp(t *testing.T) {
	now := time.Unix(1_000_000, 0)
	b := Backoff{now: func() time.Time { return now }}

	if !b.Allow() {
		t.Fatal("a fresh backoff must allow")
	}
	if ev := b.Fail(); ev != BackoffStarted {
		t.Fatalf("first failure = %v, want started", ev)
	}
	want := []time.Duration{1, 2, 4, 8, 16, 32, 64, 64}
	for i, d := range want {
		if b.Allow() {
			t.Fatalf("step %d: allowed inside the cooldown", i)
		}
		// A failure from an in-flight connection does not extend the cooldown.
		if ev := b.Fail(); ev != BackoffNone {
			t.Fatalf("step %d: in-cooldown failure = %v", i, ev)
		}
		now = now.Add(d * time.Second)
		if !b.Allow() {
			t.Fatalf("step %d: not allowed after %ds", i, d)
		}
		if i < len(want)-1 {
			b.Fail()
		}
	}
	now = now.Add(BackoffGiveUp)
	if ev := b.Fail(); ev != BackoffGaveUp {
		t.Fatalf("after five minutes = %v, want gave up", ev)
	}
	if _, ok := b.RetryAfter(); ok {
		t.Fatal("a trial went through right after giving up")
	}
	now = now.Add(backoffMax)
	if _, ok := b.RetryAfter(); !ok {
		t.Fatal("no trial a full cooldown after giving up")
	}
	if _, ok := b.RetryAfter(); ok {
		t.Fatal("a second connection joined the trial")
	}
	if ev := b.Fail(); ev != BackoffNone {
		t.Fatalf("a failed trial = %v, want no event", ev)
	}
	now = now.Add(time.Hour)
	if b.Allow() || !b.GaveUp() {
		t.Fatal("a backoff that gave up must stay stopped until reset")
	}
	b.Reset()
	if !b.Allow() || b.GaveUp() {
		t.Fatal("reset must allow again")
	}
}

func TestBackoffSuccessEndsStreak(t *testing.T) {
	now := time.Unix(1_000_000, 0)
	b := Backoff{now: func() time.Time { return now }}
	if b.Succeed() {
		t.Fatal("a success with no streak reports no recovery")
	}
	b.Fail()
	now = now.Add(time.Second)
	if !b.Succeed() {
		t.Fatal("a success after a refusal reports recovery")
	}
	if ev := b.Fail(); ev != BackoffStarted {
		t.Fatalf("after success a failure starts a new streak, got %v", ev)
	}
}
