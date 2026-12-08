package core

import (
	"io"
	"net"
	"sync/atomic"
	"testing"

	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/outbound"
	"github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/tunnel"
	"github.com/metacubex/mihomo/tunnel/statistic"
)

func TestProxyOnlyTrafficLeavesOutADirectProxyOfAnyName(t *testing.T) {
	direct := outbound.NewDirectWithOption(outbound.DirectOption{Name: "直连"})
	reject := outbound.NewRejectWithOption(outbound.RejectOption{Name: "HK"})
	tunnel.UpdateProxies(map[string]constant.Proxy{
		"直连": adapter.NewProxy(direct),
		"HK": adapter.NewProxy(reject),
	}, nil)
	t.Cleanup(func() { tunnel.UpdateProxies(nil, nil) })

	for _, test := range []struct {
		outbound constant.ProxyAdapter
		proxied  int64
	}{
		{direct, 0},
		{reject, 5},
	} {
		statistic.DefaultManager.ResetStatistic()
		local, remote := net.Pipe()
		go func() { _, _ = io.Copy(io.Discard, remote) }()
		tracker := statistic.NewTCPTracker(
			outbound.NewConn(local, test.outbound),
			statistic.DefaultManager,
			&constant.Metadata{},
			nil,
			0,
			0,
			true,
		)

		if _, err := tracker.Write([]byte("hello")); err != nil {
			t.Fatalf("write through %s: %v", test.outbound.Name(), err)
		}
		_ = tracker.Close()
		_ = remote.Close()

		all, _ := statistic.DefaultManager.TotalTraffic(false)
		proxied, _ := statistic.DefaultManager.TotalTraffic(true)
		if all != 5 || proxied != test.proxied {
			t.Errorf("%s: total %d, proxied %d; want 5 and %d", test.outbound.Name(), all, proxied, test.proxied)
		}
	}
	statistic.DefaultManager.ResetStatistic()
}

type fakeResettableAdapter struct {
	*outbound.Direct
	resets int
}

func (f *fakeResettableAdapter) ResetNetwork() {
	f.resets++
}

func TestResetProxyNetworksCalledOnLifecycleAndNetworkChanges(t *testing.T) {
	resettable := &fakeResettableAdapter{
		Direct: outbound.NewDirectWithOption(outbound.DirectOption{Name: "hy2-test"}),
	}
	tunnel.UpdateProxies(map[string]constant.Proxy{
		"hy2-test": adapter.NewProxy(resettable),
	}, nil)
	t.Cleanup(func() {
		tunnel.UpdateProxies(nil, nil)
		isRunning.Store(false)
	})

	handleStartListener()
	if resettable.resets != 1 {
		t.Fatalf("after handleStartListener: resets = %d, want 1", resettable.resets)
	}
	handleResetConnections()
	if resettable.resets != 2 {
		t.Fatalf("after handleResetConnections: resets = %d, want 2", resettable.resets)
	}
	handleNetworkChanged()
	if resettable.resets != 3 {
		t.Fatalf("after handleNetworkChanged: resets = %d, want 3", resettable.resets)
	}
	handleStopListener()
	if resettable.resets != 4 {
		t.Fatalf("after handleStopListener: resets = %d, want 4", resettable.resets)
	}
}

type resetCountingAdapter struct {
	*outbound.Base
	resets atomic.Int32
}

func (a *resetCountingAdapter) ResetNetwork() { a.resets.Add(1) }

func TestResetProxyNetworksReachesWrappedAdapters(t *testing.T) {
	inner := &resetCountingAdapter{Base: outbound.NewBase(outbound.BaseOption{Name: "quic", Type: constant.Hysteria2})}
	proxy := adapter.NewProxy(outbound.NewAutoCloseProxyAdapter(inner))
	if proxyResetter(proxy) == nil {
		t.Fatal("the auto-close wrapper hides the adapter's ResetNetwork")
	}
	proxyResetter(proxy).ResetNetwork()
	if got := inner.resets.Load(); got != 1 {
		t.Fatalf("resets = %d, want 1", got)
	}
}
