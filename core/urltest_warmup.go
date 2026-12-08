package core

import (
	"context"
	"encoding/json"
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
	if sel, ok := adapterAs[*outboundgroup.Selector](proxy); ok {
		walkActiveURLTests(sel.Now(), proxies, visited)
	}
}

func warmURLTest(name string, ut *outboundgroup.URLTest) {
	if _, loaded := urlTestWarming.LoadOrStore(name, struct{}{}); loaded {
		return
	}
	go func() {
		defer urlTestWarming.Delete(name)
		ctx, cancel := context.WithTimeout(context.Background(), urlTestWarmupTimeout)
		defer cancel()
		warmURLTestSync(ctx, ut, 0)
	}()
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
	testURL := meta.TestURL
	if testURL == "" {
		testURL = "https://www.gstatic.com/generate_204"
	}
	expectedStatus, _ := utils.NewUnsignedRanges[uint16](meta.ExpectedStatus)

	var firstWon atomic.Bool
	var wg sync.WaitGroup
	for _, proxy := range proxies {
		p := proxy
		wg.Add(1)
		go func() {
			defer wg.Done()
			if sub, ok := adapterAs[*outboundgroup.URLTest](p); ok {
				if !warmURLTestSync(ctx, sub, depth+1) {
					return
				}
			}
			if probeWithLimit(ctx, p, testURL, expectedStatus) {
				if firstWon.CompareAndSwap(false, true) {
					ut.ForceSet("")
				}
			}
		}()
	}
	wg.Wait()
	ut.ForceSet("")
	return firstWon.Load()
}
