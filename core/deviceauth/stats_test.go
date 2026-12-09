package deviceauth

import (
	"errors"
	"fmt"
	"io"
	"strings"
	"syscall"
	"testing"
	"time"
)

func TestLineStatsSummaryIsThrottled(t *testing.T) {
	var lines []string
	f := &Forwarder{}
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
	f := &Forwarder{}
	f.logSink = func(format string, args ...any) { lines = append(lines, fmt.Sprintf(format, args...)) }
	f.fail("gateway refused the device (decoy reply)")
	f.fail("gateway refused the device (decoy reply)")
	if len(lines) != 1 || !strings.Contains(lines[0], "decoy reply") {
		t.Fatalf("lines = %q", lines)
	}
}

func TestNetworkFailureBurstIsNotAnOutage(t *testing.T) {
	now := time.Unix(1000, 0)
	n := &networkFailures{now: func() time.Time { return now }}
	for i := 0; i < assuredNetworkFailureLimit*2; i++ {
		if outage, _ := n.failed(); outage {
			t.Fatalf("burst failure %d counted as an outage", i)
		}
	}
	now = now.Add(assuredNetworkFailureAfter)
	if outage, _ := n.failed(); !outage {
		t.Fatal("failures lasting the whole window must count as an outage")
	}
	n.succeeded()
	if outage, _ := n.failed(); outage {
		t.Fatal("a success must start a new streak")
	}
}

func TestLocalErrorIsNotNetwork(t *testing.T) {
	if isNetworkError(errors.New("platform signer unavailable")) {
		t.Fatal("a local signing error must not count against the gateway")
	}
	if !isNetworkError(io.EOF) || !isNetworkError(syscall.ECONNRESET) {
		t.Fatal("EOF and resets are network errors")
	}
}
