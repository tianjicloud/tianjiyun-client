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
