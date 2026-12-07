package core

import (
	"fmt"
	"os"
	"sync"
	"sync/atomic"

	"github.com/metacubex/mihomo/common/observable"
	"github.com/metacubex/mihomo/log"
)

var debugStderr = os.Getenv("FLCLASH_CORE_DEBUG") != ""

func logError(format string, args ...any) {
	log.Errorln(format, args...)
	if debugStderr {
		fmt.Fprintf(os.Stderr, "[ERROR] "+format+"\n", args...)
	}
}

// mihomo emits to a subscriber under its own lock and blocks once the buffer
// is full, so the pump reads until the subscription is closed; one that stopped
// early would wedge every logger, the unsubscribe included.
type logPump struct {
	subscription observable.Subscription[log.Event]
	stopped      atomic.Bool
}

func (pump *logPump) run() {
	for event := range pump.subscription {
		if pump.stopped.Load() || event.LogLevel < log.Level() {
			continue
		}
		sendMessage(LogMessage, event)
	}
}

func (pump *logPump) stop() {
	pump.stopped.Store(true)
	log.UnSubscribe(pump.subscription)
}

var (
	logMu       sync.Mutex
	activeLog   *logPump
	alertLog    *logPump
)

func ensureAlertLogPump() {
	logMu.Lock()
	defer logMu.Unlock()
	if alertLog != nil {
		return
	}
	pump := &logPump{subscription: log.Subscribe()}
	alertLog = pump
	go func() {
		for event := range pump.subscription {
			if pump.stopped.Load() || event.LogLevel < log.WARNING {
				continue
			}
			logMu.Lock()
			hasFullLog := activeLog != nil
			logMu.Unlock()
			if hasFullLog {
				continue
			}
			sendMessage(LogMessage, event)
		}
	}()
}

func stopAlertLogPump() {
	logMu.Lock()
	defer logMu.Unlock()
	if alertLog != nil {
		alertLog.stop()
		alertLog = nil
	}
}

func handleStartLog() {
	logMu.Lock()
	defer logMu.Unlock()
	if activeLog != nil {
		activeLog.stop()
	}
	activeLog = &logPump{subscription: log.Subscribe()}
	go activeLog.run()
}

func handleStopLog() {
	logMu.Lock()
	defer logMu.Unlock()
	if activeLog != nil {
		activeLog.stop()
		activeLog = nil
	}
}
