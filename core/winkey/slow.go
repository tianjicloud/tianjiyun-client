package winkey

import "time"

const (
	slowSignThreshold  = 150 * time.Millisecond
	slowSignStreak     = 5
	slowSignLogSpacing = 10 * time.Minute
)

type slowSignTracker struct {
	streak  int
	lastLog time.Time
}

// observe reports whether a slow signature should be logged now.
func (t *slowSignTracker) observe(d time.Duration, now time.Time) bool {
	if d <= slowSignThreshold {
		t.streak = 0
		return false
	}
	t.streak++
	if t.streak < slowSignStreak {
		return false
	}
	if !t.lastLog.IsZero() && now.Sub(t.lastLog) < slowSignLogSpacing {
		return false
	}
	t.lastLog = now
	return true
}
