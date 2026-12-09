package core

import (
	"bytes"
	"fmt"
	"os"
	"sync"

	"github.com/metacubex/mihomo/component/age"
	"github.com/metacubex/mihomo/config"
	"go.yaml.in/yaml/v3"
)

const sealedMarkerKey = "tianji-sealed"

var sealedRuntime struct {
	sync.Mutex
	source string
}

func setRunningSealedSource(source string) {
	sealedRuntime.Lock()
	sealedRuntime.source = source
	sealedRuntime.Unlock()
}

func runningSealedSource() string {
	sealedRuntime.Lock()
	defer sealedRuntime.Unlock()
	return sealedRuntime.source
}

// readExpandedProfileDocument decrypts a protected profile and applies the
// entry-pool expansion, so the skeleton and the backfill see the same names.
func readExpandedProfileDocument(path string) (*yaml.Node, []byte, error) {
	buf, _, err := readProfileSource(path)
	if err != nil {
		return nil, nil, err
	}
	if buf, err = age.DecryptBytes(buf); err != nil {
		return nil, nil, fmt.Errorf("decrypt config error: %w", err)
	}
	buf, _, err = expandTianjiEntryPools(buf)
	if err != nil {
		return nil, nil, err
	}
	var document yaml.Node
	if err := yaml.Unmarshal(buf, &document); err != nil {
		return nil, nil, err
	}
	return &document, buf, nil
}

func handleGetProfileSkeleton(params PathParams) (string, error) {
	defer scheduleLoadMemoryRelease()
	if !isSealedProfilePath(params.Path) {
		return "", &MethodError{Code: "invalid_arguments", Message: "profile skeleton is only available for a protected profile"}
	}
	document, _, err := readExpandedProfileDocument(params.Path)
	if err != nil {
		return "", err
	}
	root, err := documentMapping(document)
	if err != nil {
		return "", err
	}
	redactSealedProxies(root)
	redactSealedProxyProviders(root)
	inlineAliases(document)

	var output bytes.Buffer
	encoder := yaml.NewEncoder(&output)
	encoder.SetIndent(2)
	if err := encoder.Encode(document); err != nil {
		return "", err
	}
	if err := encoder.Close(); err != nil {
		return "", err
	}
	return output.String(), nil
}

func redactSealedProxies(root *yaml.Node) {
	proxies := mappingValue(root, "proxies")
	if proxies == nil || proxies.Kind != yaml.SequenceNode {
		return
	}
	for i, proxy := range proxies.Content {
		proxy = resolveAlias(proxy)
		proxies.Content[i] = mappingNode(
			"name", stringNode(nodeString(mappingValue(proxy, "name"))),
			"type", stringNode(nodeString(mappingValue(proxy, "type"))),
			sealedMarkerKey, boolNode(true),
		)
	}
}

func redactSealedProxyProviders(root *yaml.Node) {
	providers := mappingValue(root, "proxy-providers")
	if providers == nil || providers.Kind != yaml.MappingNode {
		return
	}
	redacted := &yaml.Node{Kind: yaml.MappingNode, Tag: "!!map"}
	for i := 0; i+1 < len(providers.Content); i += 2 {
		key := providers.Content[i]
		value := resolveAlias(providers.Content[i+1])
		redacted.Content = append(redacted.Content, key, mappingNode(
			"type", stringNode(nodeString(mappingValue(value, "type"))),
			sealedMarkerKey, boolNode(true),
		))
	}
	providers.Content = redacted.Content
}

func sealedMarked(node *yaml.Node) bool {
	node = resolveAlias(node)
	return node != nil && node.Kind == yaml.MappingNode && yamlBool(mappingValue(node, sealedMarkerKey))
}

func sealedStaleError(section, name string) error {
	return &MethodError{
		Code:    "sealed_skeleton_stale",
		Message: fmt.Sprintf("protected profile has no %s %q; the skeleton is stale", section, name),
	}
}

func backfillSealedSections(appRoot, sealedRoot *yaml.Node) error {
	if err := backfillSealedProxies(appRoot, sealedRoot); err != nil {
		return err
	}
	return backfillSealedProxyProviders(appRoot, sealedRoot)
}

func backfillSealedProxies(appRoot, sealedRoot *yaml.Node) error {
	appProxies := mappingValue(appRoot, "proxies")
	if appProxies == nil || appProxies.Kind != yaml.SequenceNode {
		return nil
	}
	real := sealedProxyNodes(sealedRoot)
	for i, proxy := range appProxies.Content {
		proxy = resolveAlias(proxy)
		if !sealedMarked(proxy) {
			continue
		}
		name := nodeString(mappingValue(proxy, "name"))
		value, ok := real[name]
		if !ok {
			return sealedStaleError("proxy", name)
		}
		appProxies.Content[i] = cloneYAMLNode(value)
	}
	return nil
}

func sealedProxyNodes(sealedRoot *yaml.Node) map[string]*yaml.Node {
	nodes := map[string]*yaml.Node{}
	proxies := mappingValue(sealedRoot, "proxies")
	if proxies == nil || proxies.Kind != yaml.SequenceNode {
		return nodes
	}
	for _, proxy := range proxies.Content {
		proxy = resolveAlias(proxy)
		nodes[nodeString(mappingValue(proxy, "name"))] = proxy
	}
	return nodes
}

func backfillSealedProxyProviders(appRoot, sealedRoot *yaml.Node) error {
	appProviders := mappingValue(appRoot, "proxy-providers")
	if appProviders == nil || appProviders.Kind != yaml.MappingNode {
		return nil
	}
	real := map[string]*yaml.Node{}
	providers := mappingValue(sealedRoot, "proxy-providers")
	if providers != nil && providers.Kind == yaml.MappingNode {
		for i := 0; i+1 < len(providers.Content); i += 2 {
			real[providers.Content[i].Value] = resolveAlias(providers.Content[i+1])
		}
	}
	for i := 0; i+1 < len(appProviders.Content); i += 2 {
		name := appProviders.Content[i].Value
		if !sealedMarked(appProviders.Content[i+1]) {
			continue
		}
		value, ok := real[name]
		if !ok {
			return sealedStaleError("proxy provider", name)
		}
		appProviders.Content[i+1] = cloneYAMLNode(value)
	}
	return nil
}

// readSealedBackfilledRaw merges a protected profile's real nodes into the
// host's skeleton config entirely in memory.
func readSealedBackfilledRaw(configPath, sealedSource string) (*config.RawConfig, error) {
	appData, err := os.ReadFile(configPath)
	if err != nil {
		return nil, err
	}
	var appDocument yaml.Node
	if err := yaml.Unmarshal(appData, &appDocument); err != nil {
		return nil, err
	}
	sealedDocument, sealedPlain, err := readExpandedProfileDocument(sealedSource)
	if err != nil {
		return nil, err
	}
	appRoot, err := documentMapping(&appDocument)
	if err != nil {
		return nil, err
	}
	sealedRoot, err := documentMapping(sealedDocument)
	if err != nil {
		return nil, err
	}
	if err := backfillSealedSections(appRoot, sealedRoot); err != nil {
		return nil, err
	}
	if bytes.Contains(sealedPlain, []byte("short-id")) {
		retagShortIDs(appRoot)
	}
	raw := config.DefaultRawConfig()
	if err := appRoot.Decode(raw); err != nil {
		return nil, err
	}
	return raw, nil
}

func loadSealedConfig(configPath, sealedSource string) (*config.Config, error) {
	if !isSealedProfilePath(sealedSource) {
		return nil, &MethodError{Code: "invalid_arguments", Message: "sealed source must be a protected profile"}
	}
	raw, err := readSealedBackfilledRaw(configPath, sealedSource)
	if err != nil {
		return nil, err
	}
	if err := rewriteDeviceAuthProxies(raw); err != nil {
		return nil, err
	}
	cfg, err := config.ParseRawConfig(raw)
	if err != nil {
		return nil, err
	}
	return withPlatformLimits(cfg), nil
}

func readRawConfigForPath(path string) (*config.RawConfig, error) {
	if path == runningConfigPath() {
		if source := runningSealedSource(); source != "" && fileHasSealedMarker(path) {
			return readSealedBackfilledRaw(path, source)
		}
	}
	return readRawConfig(path)
}

func fileHasSealedMarker(path string) bool {
	data, err := os.ReadFile(path)
	return err == nil && bytes.Contains(data, []byte(sealedMarkerKey))
}
