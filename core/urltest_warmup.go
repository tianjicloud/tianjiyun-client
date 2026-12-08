package core

import (
	"context"
	"encoding/json"
	"strings"
	"sync"
	"sync/atomic"
	"time"

	"github.com/metacubex/mihomo/adapter/outboundgroup"
	"github.com/metacubex/mihomo/common/utils"
	"github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/tunnel"
)

const (
	urlTestWarmupTimeout = 2500 * time.Millisecond
	maxWarmConcurrency   = 24
	defaultWarmTestURL   = "https://www.gstatic.com/generate_204"
)

var (
	urlTestWarming sync.Map
	warmSem        = make(chan struct{}, maxWarmConcurrency)

	warmRouteMu     sync.Mutex
	warmRoute       uint64
	warmRouteCtx    context.Context
	warmRouteCancel context.CancelFunc = func() {}
)

type warmKey struct {
	name  string
	route uint64
}

func currentWarmRoute() (uint64, context.Context) {
	warmRouteMu.Lock()
	defer warmRouteMu.Unlock()
	if warmRouteCtx == nil {
		warmRouteCtx, warmRouteCancel = context.WithCancel(context.Background())
	}
	return warmRoute, warmRouteCtx
}

// rewarmActiveURLTestGroups measures again after the route changed. A warm-up
// still running measured the old route, and a route change also kills its
// tests, which marks every member dead and leaves a group on its first member;
// skipping the new warm-up as its duplicate kept the group there.
func rewarmActiveURLTestGroups() {
	warmRouteMu.Lock()
	warmRouteCancel()
	warmRoute++
	warmRouteCtx, warmRouteCancel = context.WithCancel(context.Background())
	warmRouteMu.Unlock()
	warmActiveURLTestGroups()
}

type urlTestMeta struct {
	TestURL        string `json:"testUrl"`
	ExpectedStatus string `json:"expectedStatus"`
	Fixed          string `json:"fixed"`
}

// A proxy's alive state is kept per test URL and a group reads only its own, so
// a warm-up against any other URL never moves the group's pick.
func warmTestURL(raw string) string {
	if trimmed := strings.TrimSpace(raw); trimmed != "" {
		return trimmed
	}
	return defaultWarmTestURL
}

func warmActiveURLTestGroups() {
	if !isRunning.Load() {
		return
	}
	proxies := tunnel.AllProxies()
	visited := make(map[string]struct{})
	for name, proxy := range proxies {
		if sel, ok := adapterAs[*outboundgroup.Selector](proxy); ok {
			walkActiveURLTests(sel.Now(), proxies, visited)
		} else if _, ok := adapterAs[*outboundgroup.URLTest](proxy); ok && len(proxies) == 1 {
			walkActiveURLTests(name, proxies, visited)
		} else if _, ok := adapterAs[*outboundgroup.Fallback](proxy); ok && len(proxies) == 1 {
			walkActiveURLTests(name, proxies, visited)
		}
	}
}

const stalledProbeWarmInterval = 10 * time.Second

var lastStalledProbeWarm atomic.Int64

// warmAfterStalledProbe measures again once traffic through the routes is seen
// to fail. It never cancels a warm-up already measuring, which would only push
// the answer back, and runs at most once per interval.
func warmAfterStalledProbe() {
	now := time.Now().UnixNano()
	last := lastStalledProbeWarm.Load()
	if last != 0 && now-last < int64(stalledProbeWarmInterval) {
		return
	}
	if lastStalledProbeWarm.CompareAndSwap(last, now) {
		warmActiveURLTestGroups()
	}
}

func warmURLTestGroup(name string) {
	if !isRunning.Load() || name == "" {
		return
	}
	proxies := tunnel.AllProxies()
	walkActiveURLTests(name, proxies, make(map[string]struct{}))
}

func walkActiveURLTests(name string, proxies map[string]constant.Proxy, visited map[string]struct{}) {
	if name == "" {
		return
	}
	if _, seen := visited[name]; seen {
		return
	}
	visited[name] = struct{}{}
	proxy := proxies[name]
	if proxy == nil {
		return
	}
	if ut, ok := adapterAs[*outboundgroup.URLTest](proxy); ok {
		warmURLTest(name, ut)
		return
	}
	if fb, ok := adapterAs[*outboundgroup.Fallback](proxy); ok {
		warmFallback(name, fb)
		return
	}
	if sel, ok := adapterAs[*outboundgroup.Selector](proxy); ok {
		walkActiveURLTests(sel.Now(), proxies, visited)
	}
}

func warmURLTest(name string, ut *outboundgroup.URLTest) {
	route, routeCtx := currentWarmRoute()
	key := warmKey{name: name, route: route}
	if _, loaded := urlTestWarming.LoadOrStore(key, struct{}{}); loaded {
		return
	}
	safeGo("warmURLTest", func() {
		defer urlTestWarming.Delete(key)
		ctx, cancel := context.WithTimeout(routeCtx, urlTestWarmupTimeout)
		defer cancel()
		warmURLTestSync(ctx, ut, 0)
	})
}

func warmFallback(name string, fb *outboundgroup.Fallback) {
	route, routeCtx := currentWarmRoute()
	key := warmKey{name: name, route: route}
	if _, loaded := urlTestWarming.LoadOrStore(key, struct{}{}); loaded {
		return
	}
	safeGo("warmFallback", func() {
		defer urlTestWarming.Delete(key)
		ctx, cancel := context.WithTimeout(routeCtx, urlTestWarmupTimeout)
		defer cancel()
		warmFallbackSync(ctx, fb, 0)
	})
}

func probeWithLimit(ctx context.Context, p constant.Proxy, testURL string, expectedStatus utils.IntRanges[uint16]) bool {
	select {
	case warmSem <- struct{}{}:
		defer func() { <-warmSem }()
	case <-ctx.Done():
		return false
	}
	_, err := p.URLTest(ctx, testURL, expectedStatus)
	return err == nil
}

func warmURLTestSync(ctx context.Context, ut *outboundgroup.URLTest, depth int) bool {
	if depth > 3 {
		return false
	}
	proxies := ut.Proxies()
	if len(proxies) == 0 {
		return false
	}
	var meta urlTestMeta
	if raw, err := ut.MarshalJSON(); err == nil {
		_ = json.Unmarshal(raw, &meta)
	}
	if meta.Fixed != "" {
		return false
	}
	testURL := warmTestURL(meta.TestURL)
	expectedStatus, _ := utils.NewUnsignedRanges[uint16](meta.ExpectedStatus)

	var firstWon atomic.Bool
	var wg sync.WaitGroup
	for _, proxy := range proxies {
		p := proxy
		wg.Add(1)
		safeGo("warmURLTestMember", func() {
			defer wg.Done()
			if sub, ok := adapterAs[*outboundgroup.URLTest](p); ok {
				if !warmURLTestSync(ctx, sub, depth+1) {
					return
				}
			} else if fb, ok := adapterAs[*outboundgroup.Fallback](p); ok {
				if !warmFallbackSync(ctx, fb, depth+1) {
					return
				}
			}
			if probeWithLimit(ctx, p, testURL, expectedStatus) {
				if firstWon.CompareAndSwap(false, true) {
					ut.ForceSet("")
				}
			}
		})
	}
	wg.Wait()
	ut.ForceSet("")
	return firstWon.Load()
}

func warmFallbackSync(ctx context.Context, fb *outboundgroup.Fallback, depth int) bool {
	if depth > 3 {
		return false
	}
	proxies := fb.Proxies()
	if len(proxies) == 0 {
		return false
	}
	var meta urlTestMeta
	if raw, err := fb.MarshalJSON(); err == nil {
		_ = json.Unmarshal(raw, &meta)
	}
	if meta.Fixed != "" {
		return false
	}
	testURL := warmTestURL(meta.TestURL)
	expectedStatus, _ := utils.NewUnsignedRanges[uint16](meta.ExpectedStatus)

	var anyAlive atomic.Bool
	var wg sync.WaitGroup
	for _, proxy := range proxies {
		p := proxy
		wg.Add(1)
		safeGo("warmFallbackMember", func() {
			defer wg.Done()
			if sub, ok := adapterAs[*outboundgroup.URLTest](p); ok {
				if warmURLTestSync(ctx, sub, depth+1) {
					anyAlive.Store(true)
				}
				return
			}
			if sub, ok := adapterAs[*outboundgroup.Fallback](p); ok {
				if warmFallbackSync(ctx, sub, depth+1) {
					anyAlive.Store(true)
				}
				return
			}
			if probeWithLimit(ctx, p, testURL, expectedStatus) {
				anyAlive.Store(true)
			}
		})
	}
	wg.Wait()
	return anyAlive.Load()
}
