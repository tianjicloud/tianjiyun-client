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

const urlTestWarmupTimeout = 2500 * time.Millisecond

var urlTestWarming sync.Map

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
		walkActiveURLTests(ut.Now(), proxies, visited)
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
		proxies := ut.Proxies()
		if len(proxies) == 0 {
			return
		}
		var meta urlTestMeta
		if raw, err := ut.MarshalJSON(); err == nil {
			_ = json.Unmarshal(raw, &meta)
		}
		if meta.Fixed != "" {
			return
		}
		testURL := meta.TestURL
		if testURL == "" {
			testURL = "https://www.gstatic.com/generate_204"
		}
		expectedStatus, _ := utils.NewUnsignedRanges[uint16](meta.ExpectedStatus)
		ctx, cancel := context.WithTimeout(context.Background(), urlTestWarmupTimeout)
		defer cancel()

		var firstWon atomic.Bool
		var wg sync.WaitGroup
		for _, proxy := range proxies {
			p := proxy
			wg.Add(1)
			go func() {
				defer wg.Done()
				if _, err := p.URLTest(ctx, testURL, expectedStatus); err == nil {
					if firstWon.CompareAndSwap(false, true) {
						ut.ForceSet("")
					}
				}
			}()
		}
		wg.Wait()
		if firstWon.Load() {
			ut.ForceSet("")
		}
	}()
}
