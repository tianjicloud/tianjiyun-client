package core

import (
	"context"
	"encoding/json"
	"sync"
	"sync/atomic"
	"time"

	"github.com/metacubex/mihomo/adapter/outboundgroup"
	"github.com/metacubex/mihomo/common/utils"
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
	for name, proxy := range tunnel.AllProxies() {
		if ut, ok := adapterAs[*outboundgroup.URLTest](proxy); ok {
			warmURLTest(name, ut)
		}
	}
}

func warmURLTestGroup(name string) {
	if !isRunning.Load() || name == "" {
		return
	}
	if ut, ok := adapterAs[*outboundgroup.URLTest](tunnel.AllProxies()[name]); ok {
		warmURLTest(name, ut)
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
