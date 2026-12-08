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
)

type urlTestMeta struct {
	TestURL        string `json:"testUrl"`
	ExpectedStatus string `json:"expectedStatus"`
	Fixed          string `json:"fixed"`
}

func normalizeWarmTestURL(raw string) string {
	trimmed := strings.TrimSpace(raw)
	if trimmed == "" {
		return defaultWarmTestURL
	}
	// Mihomo sends two sequential HEAD requests for HTTP test URLs; upgrading
	// well-known 204 endpoints to HTTPS avoids second-response timeouts on QUIC/Hy2.
	lower := strings.ToLower(trimmed)
	for _, prefix := range []string{
		"http://www.gstatic.com/",
		"http://cp.cloudflare.com/",
		"http://connectivitycheck.gstatic.com/",
		"http://www.google.com/generate_204",
	} {
		if strings.HasPrefix(lower, prefix) {
			return "https://" + trimmed[len("http://"):]
		}
	}
	return trimmed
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
	if _, loaded := urlTestWarming.LoadOrStore(name, struct{}{}); loaded {
		return
	}
	safeGo("warmURLTest", func() {
		defer urlTestWarming.Delete(name)
		ctx, cancel := context.WithTimeout(context.Background(), urlTestWarmupTimeout)
		defer cancel()
		warmURLTestSync(ctx, ut, 0)
	})
}

func warmFallback(name string, fb *outboundgroup.Fallback) {
	if _, loaded := urlTestWarming.LoadOrStore(name, struct{}{}); loaded {
		return
	}
	safeGo("warmFallback", func() {
		defer urlTestWarming.Delete(name)
		ctx, cancel := context.WithTimeout(context.Background(), urlTestWarmupTimeout)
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
	testURL := normalizeWarmTestURL(meta.TestURL)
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
	testURL := normalizeWarmTestURL(meta.TestURL)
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
