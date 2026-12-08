package core

import "testing"

func TestNormalizeWarmTestURL(t *testing.T) {
	cases := []struct {
		in   string
		want string
	}{
		{"", defaultWarmTestURL},
		{"  ", defaultWarmTestURL},
		{"http://www.gstatic.com/generate_204", "https://www.gstatic.com/generate_204"},
		{"HTTP://cp.cloudflare.com/generate_204", "https://cp.cloudflare.com/generate_204"},
		{"http://connectivitycheck.gstatic.com/generate_204", "https://connectivitycheck.gstatic.com/generate_204"},
		{"https://www.gstatic.com/generate_204", "https://www.gstatic.com/generate_204"},
		{"http://custom.internal/health", "http://custom.internal/health"},
	}
	for _, tc := range cases {
		if got := normalizeWarmTestURL(tc.in); got != tc.want {
			t.Errorf("normalizeWarmTestURL(%q) = %q, want %q", tc.in, got, tc.want)
		}
	}
}
