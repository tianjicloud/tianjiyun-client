package core

import "testing"

func TestWarmTestURLKeepsTheGroupsOwnURL(t *testing.T) {
	cases := []struct {
		in   string
		want string
	}{
		{"", defaultWarmTestURL},
		{"  ", defaultWarmTestURL},
		{"http://www.gstatic.com/generate_204", "http://www.gstatic.com/generate_204"},
		{"https://www.gstatic.com/generate_204", "https://www.gstatic.com/generate_204"},
		{" http://custom.internal/health ", "http://custom.internal/health"},
	}
	for _, tc := range cases {
		if got := warmTestURL(tc.in); got != tc.want {
			t.Errorf("warmTestURL(%q) = %q, want %q", tc.in, got, tc.want)
		}
	}
}

func TestRewarmCancelsWarmUpsOfTheOldRoute(t *testing.T) {
	oldRoute, oldCtx := currentWarmRoute()
	rewarmActiveURLTestGroups()
	newRoute, newCtx := currentWarmRoute()

	if oldCtx.Err() == nil {
		t.Fatal("a warm-up of the old route kept running")
	}
	if newCtx.Err() != nil {
		t.Fatal("the new route's warm-ups start cancelled")
	}
	if (warmKey{name: "g", route: oldRoute}) == (warmKey{name: "g", route: newRoute}) {
		t.Fatal("the new warm-up would be skipped as a duplicate of the old one")
	}
}

func TestStalledProbeWarmsAtMostOncePerInterval(t *testing.T) {
	lastStalledProbeWarm.Store(0)
	warmAfterStalledProbe()
	first := lastStalledProbeWarm.Load()
	if first == 0 {
		t.Fatal("a stalled probe did not warm")
	}
	warmAfterStalledProbe()
	if lastStalledProbeWarm.Load() != first {
		t.Fatal("a second stalled probe within the interval warmed again")
	}
}
