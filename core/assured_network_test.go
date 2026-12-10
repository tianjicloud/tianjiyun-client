package core

import (
	"context"
	"net/http"
	"net/http/httptest"
	"testing"
	"time"

	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/outbound"
	"github.com/metacubex/mihomo/adapter/outboundgroup"
	C "github.com/metacubex/mihomo/constant"
	P "github.com/metacubex/mihomo/constant/provider"
	"github.com/metacubex/mihomo/tunnel"
)

// quietProvider leaves the test results to the test.
type quietProvider struct{ *entryPoolFakeProvider }

func (quietProvider) HealthCheck() {}

// The app came up before Wi-Fi: every test failed, then the network arrived and
// the user connected. The assured line must carry that connection.
func TestNetworkChangeClearsTheAssuredLinesOfflineFailures(t *testing.T) {
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		w.WriteHeader(http.StatusNoContent)
	}))
	defer server.Close()
	named := func(name string) C.Proxy {
		return adapter.NewProxy(outbound.NewDirectWithOption(outbound.DirectOption{Name: name}))
	}
	assured, ordinary := named("assured"), named("ordinary")
	run := func(proxy C.Proxy, ok bool) {
		deadline := time.Now().Add(5 * time.Second)
		if !ok {
			deadline = time.Now().Add(-time.Second)
		}
		ctx, cancel := context.WithDeadline(context.Background(), deadline)
		defer cancel()
		if _, err := proxy.URLTest(ctx, server.URL, nil); (err == nil) != ok {
			t.Fatalf("%s test: %v", proxy.Name(), err)
		}
	}
	t.Cleanup(func() { tunnel.UpdateProxies(nil, nil) })
	for _, changed := range []bool{false, true} {
		group, err := outboundgroup.NewFallback(
			outboundgroup.GroupCommonOption{Name: "line", URL: server.URL},
			outboundgroup.FallbackOption{FailTimes: 3, RecoverTimes: 3, MinHold: 60},
			named("COMPATIBLE"),
			[]P.ProxyProvider{quietProvider{newEntryPoolFakeProvider("line", assured, ordinary)}},
		)
		if err != nil {
			t.Fatal(err)
		}
		tunnel.UpdateProxies(map[string]C.Proxy{"line": adapter.NewProxy(group)}, nil)
		for range 4 {
			run(assured, false)
		}
		want := "ordinary"
		if changed {
			handleNetworkChanged()
			want = "assured"
		}
		run(ordinary, true)
		if got := group.Now(); got != want {
			t.Fatalf("network change %t: on %s, want %s", changed, got, want)
		}
	}
}
