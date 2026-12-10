package core

import (
	"strings"
	"sync"
	"time"

	"github.com/metacubex/mihomo/component/resolver"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/dns"
	"github.com/metacubex/mihomo/tunnel"
	"github.com/metacubex/mihomo/tunnel/statistic"
)

// A rule usually targets a group such as a direct group, so the verdict follows
// each group's current pick down to the adapter that carries the traffic.
func resolveRoute(target string, metadata *C.Metadata) string {
	proxies := tunnel.Proxies()
	proxy := proxies[target]
	for depth := 0; proxy != nil && depth < 16; depth++ {
		switch proxy.Type() {
		case C.Direct:
			return "direct"
		case C.Reject, C.RejectDrop:
			return "reject"
		}
		next := proxy.Unwrap(metadata, false)
		if next == nil {
			break
		}
		proxy = next
	}
	switch strings.ToUpper(target) {
	case "DIRECT":
		return "direct"
	case "REJECT", "REJECT-DROP":
		return "reject"
	}
	return "proxy"
}

func handleDnsRoute(params DomainParams) DnsRoute {
	configMu.Lock()
	defer configMu.Unlock()
	metadata := &C.Metadata{Host: strings.TrimSuffix(params.Domain, ".")}
	for _, rule := range tunnel.Rules() {
		if matched, target := rule.Match(metadata, C.RuleMatchHelper{}); matched {
			return DnsRoute{Route: resolveRoute(target, metadata), Target: target, Rule: rule.RuleType().String() + "," + rule.Payload()}
		}
	}
	return DnsRoute{Route: "proxy", Target: "MATCH", Rule: "MATCH"}
}

func handleGetTraffic(params TrafficParams) Traffic {
	up, down := statistic.DefaultManager.NowTraffic(params.OnlyProxy)
	return Traffic{Up: up, Down: down}
}

func handleGetTotalTraffic(params TrafficParams) Traffic {
	up, down := statistic.DefaultManager.TotalTraffic(params.OnlyProxy)
	return Traffic{Up: up, Down: down}
}

func handleGetTrafficStats() TrafficStats {
	return currentTrafficAccounting.snapshot()
}

// traffic.reset clears the UI's speed and request totals only. The client
// accounting snapshot stays cumulative for the Core process, so stopping and
// starting a run cannot discard savings the host has not persisted yet.
func handleResetTraffic() {
	statistic.DefaultManager.ResetStatistic()
}

func handleGetConnections() *statistic.Snapshot {
	return statistic.DefaultManager.Snapshot()
}

func handleGetConnectionCount() int {
	count := 0
	statistic.DefaultManager.Range(func(statistic.Tracker) bool {
		count++
		return true
	})
	return count
}

func handleCloseConnections() {
	statistic.DefaultManager.Range(func(c statistic.Tracker) bool {
		_ = c.Close()
		return true
	})
}

type proxyNetworkResetter interface {
	ResetNetwork()
}

func proxyResetter(proxy C.Proxy) proxyNetworkResetter {
	if proxy == nil {
		return nil
	}
	if r, ok := proxy.(proxyNetworkResetter); ok {
		return r
	}
	if r, ok := proxy.Adapter().(proxyNetworkResetter); ok {
		return r
	}
	return nil
}

// A reset waits for a QUIC handshake already under way, up to its timeout on
// a dead node, so the resets run side by side and the caller, which holds
// configMu through a VPN start, waits only briefly for them.
const proxyResetWait = 300 * time.Millisecond

func resetProxyNetworks() {
	seen := map[proxyNetworkResetter]struct{}{}
	add := func(proxy C.Proxy) {
		if r := proxyResetter(proxy); r != nil {
			seen[r] = struct{}{}
		}
	}
	for _, proxy := range tunnel.Proxies() {
		add(proxy)
	}
	for _, provider := range tunnel.ProvidersSnapshot() {
		for _, proxy := range provider.Proxies() {
			add(proxy)
		}
	}
	var wg sync.WaitGroup
	for r := range seen {
		wg.Add(1)
		go func() {
			defer wg.Done()
			r.ResetNetwork()
		}()
	}
	done := make(chan struct{})
	go func() {
		wg.Wait()
		close(done)
	}()
	timer := time.NewTimer(proxyResetWait)
	defer timer.Stop()
	select {
	case <-done:
	case <-timer.C:
	}
}

func handleResetConnections() {
	resolver.ResetConnection()
	resetProxyNetworks()
}

// A network change clears rather than waits out the TTLs: mihomo serves an
// expired entry once more before it refreshes it.
func handleClearDnsCache() {
	configMu.Lock()
	defer configMu.Unlock()
	dns.ClearAll()
}

// handleNetworkChanged is how the desktop host reports a new network, which
// Android's NetworkObserver reports through handleResetNetwork.
func handleNetworkChanged() {
	// First: the steps below ask groups what they use, which can switch them.
	assured := forgetAssuredFailures()
	handleClearDnsCache()
	resetProxyNetworks()
	bumpRouteEpoch()
	rewarmActiveURLTestGroups()
	go testFallbacks(assured)
}

// A connection that went out over a network the device has left hangs until
// TCP gives up on it, and so do the DNS clients' pooled connections.
func handleResetNetwork() {
	handleCloseConnections()
	handleNetworkChanged()
}

// A connection that is already gone is closed as far as the host is concerned.
func handleCloseConnection(params IDParams) error {
	if c := statistic.DefaultManager.Get(params.ID); c != nil {
		_ = c.Close()
	}
	return nil
}
