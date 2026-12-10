package core

import (
	"testing"

	LC "github.com/metacubex/mihomo/listener/config"
)

func TestSyncDesktopTunReportsWhetherTheTunCameUp(t *testing.T) {
	originalRecreate := recreateTunListener
	originalPublish := publishTunState
	t.Cleanup(func() {
		recreateTunListener = originalRecreate
		publishTunState = originalPublish
	})

	tests := []struct {
		name      string
		requested bool
		running   bool
	}{
		{name: "requested but failed", requested: true, running: false},
		{name: "requested and running", requested: true, running: true},
		{name: "not requested", requested: false, running: false},
	}
	for _, test := range tests {
		t.Run(test.name, func(t *testing.T) {
			var states []TunState
			recreateTunListener = func(tunConf LC.Tun) bool {
				if tunConf.Enable != test.requested {
					t.Errorf("Enable = %v, want %v", tunConf.Enable, test.requested)
				}
				return test.running
			}
			publishTunState = func(state TunState) {
				states = append(states, state)
			}

			syncDesktopTun(LC.Tun{Enable: test.requested})

			if len(states) != 1 {
				t.Fatalf("published %d states, want 1", len(states))
			}
			want := TunState{Requested: test.requested, Running: test.running}
			if states[0] != want {
				t.Errorf("state = %+v, want %+v", states[0], want)
			}
		})
	}
}

func TestPublishStoppedTunReportsNeitherRequestedNorRunning(t *testing.T) {
	originalPublish := publishTunState
	t.Cleanup(func() {
		publishTunState = originalPublish
	})

	var states []TunState
	publishTunState = func(state TunState) {
		states = append(states, state)
	}

	publishStoppedTun()

	if len(states) != 1 {
		t.Fatalf("published %d states, want 1", len(states))
	}
	if states[0] != (TunState{}) {
		t.Errorf("state = %+v, want both fields false", states[0])
	}
}
