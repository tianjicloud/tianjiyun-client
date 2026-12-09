package deviceauth

import (
	"fmt"
	"strings"
	"testing"
	"time"
)

func TestLineStatsSummaryIsThrottled(t *testing.T) {
	var lines []string
	f := &Forwarder{slots: make(chan struct{}, 4)}
	f.logSink = func(format string, args ...any) { lines = append(lines, fmt.Sprintf(format, args...)) }
	f.note(func(s *lineStats) { s.queued++; s.maxWait = 1500 * time.Millisecond })
	f.note(func(s *lineStats) { s.retries++; s.lastErr = "connection reset" })
	if len(lines) != 1 {
		t.Fatalf("got %d summary lines, want 1 (throttled): %q", len(lines), lines)
	}
	if !strings.Contains(lines[0], "queued=1") || !strings.Contains(lines[0], "max-wait=1.5s") {
		t.Fatalf("summary = %q", lines[0])
	}
}

func TestFailLogsReasonOnce(t *testing.T) {
	var lines []string
	f := &Forwarder{slots: make(chan struct{}, 1)}
	f.logSink = func(format string, args ...any) { lines = append(lines, fmt.Sprintf(format, args...)) }
	f.fail("gateway refused the device (decoy reply)")
	f.fail("gateway refused the device (decoy reply)")
	if len(lines) != 1 || !strings.Contains(lines[0], "decoy reply") {
		t.Fatalf("lines = %q", lines)
	}
}
