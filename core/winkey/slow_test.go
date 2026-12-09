package winkey

import (
	"testing"
	"time"
)

func TestSlowSignTrackerNeedsConsecutiveSlowSigns(t *testing.T) {
	var tracker slowSignTracker
	now := time.Unix(1000, 0)
	slow := 200 * time.Millisecond
	for i := 1; i < slowSignStreak; i++ {
		if tracker.observe(slow, now) {
			t.Fatalf("logged after %d slow signs, want %d", i, slowSignStreak)
		}
	}
	if !tracker.observe(slow, now) {
		t.Fatalf("did not log after %d slow signs", slowSignStreak)
	}
}

func TestSlowSignTrackerFastSignBreaksStreak(t *testing.T) {
	var tracker slowSignTracker
	now := time.Unix(1000, 0)
	for i := 0; i < slowSignStreak-1; i++ {
		tracker.observe(200*time.Millisecond, now)
	}
	if tracker.observe(10*time.Millisecond, now) {
		t.Fatal("a fast sign should not log")
	}
	for i := 1; i < slowSignStreak; i++ {
		if tracker.observe(200*time.Millisecond, now) {
			t.Fatalf("logged after %d slow signs following a fast one", i)
		}
	}
	if !tracker.observe(200*time.Millisecond, now) {
		t.Fatal("did not log after a fresh streak")
	}
}

func TestSlowSignTrackerAtMostOncePerInterval(t *testing.T) {
	var tracker slowSignTracker
	now := time.Unix(1000, 0)
	slow := 200 * time.Millisecond
	for i := 1; i < slowSignStreak; i++ {
		tracker.observe(slow, now)
	}
	if !tracker.observe(slow, now) {
		t.Fatal("first slow streak should log")
	}
	// More slow signs within the interval stay silent.
	if tracker.observe(slow, now.Add(slowSignLogSpacing-time.Second)) {
		t.Fatal("logged again inside the interval")
	}
	// Once the interval has passed, a still-slow TPM is reported again.
	if !tracker.observe(slow, now.Add(slowSignLogSpacing)) {
		t.Fatal("did not log after the interval")
	}
}

func TestSlowSignTrackerThreshold(t *testing.T) {
	var tracker slowSignTracker
	now := time.Unix(1000, 0)
	for i := 0; i < slowSignStreak; i++ {
		if tracker.observe(slowSignThreshold, now) {
			t.Fatal("a sign at the threshold is not slow")
		}
	}
}
