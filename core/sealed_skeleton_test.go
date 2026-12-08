package core

import (
	"bytes"
	"encoding/json"
	"errors"
	"os"
	"path/filepath"
	"strings"
	"testing"

	"go.yaml.in/yaml/v3"
)

const sealedSkeletonProfile = `mixed-port: 7000
proxies:
  - {name: Tokyo-Special, type: trojan, server: example.net, port: 443, password: hunter2-secret}
  - name: Node-B
    type: vless
    server: 198.51.100.7
    port: 443
    uuid: 2a70e3a9-b4ce-4f20-908d-e99950a0a611
    tls: true
proxy-providers:
  extra:
    type: http
    url: https://sub.example/s/token-secret
    path: ./extra.yaml
proxy-groups:
  - {name: Select, type: select, proxies: [Tokyo-Special, Node-B]}
sub-rules:
  sub: ["MATCH,Select"]
rules:
  - DOMAIN-SUFFIX,example.com,Select
  - MATCH,Select
`

func writeSealedSkeletonProfile(t *testing.T, profileID, profile string) (string, string) {
	t.Helper()
	home := setSealedTestHome(t)
	resetSealedStore(t)
	setSealedTestCacheKey(t)
	if _, err := handleSealedOpen(buildSealedOpenRequest(t, "device-abc", profileID, profile)); err != nil {
		t.Fatalf("open sealed profile: %v", err)
	}
	return home, sealedProfilePath(home, profileID)
}

func skeletonMap(t *testing.T, path string) map[string]any {
	t.Helper()
	skeleton, err := handleGetProfileSkeleton(PathParams{Path: path})
	if err != nil {
		t.Fatalf("profile skeleton: %v", err)
	}
	var document map[string]any
	if err := yaml.Unmarshal([]byte(skeleton), &document); err != nil {
		t.Fatalf("decode skeleton: %v", err)
	}
	return document
}

func writeRunningConfig(t *testing.T, home string, config map[string]any) {
	t.Helper()
	data, err := yaml.Marshal(config)
	if err != nil {
		t.Fatalf("encode running config: %v", err)
	}
	if err := os.WriteFile(filepath.Join(home, "config.yaml"), data, 0o600); err != nil {
		t.Fatalf("write running config: %v", err)
	}
}

func TestSealedSkeletonRedactsCredentials(t *testing.T) {
	_, path := writeSealedSkeletonProfile(t, "51", sealedSkeletonProfile)

	skeleton, err := handleGetProfileSkeleton(PathParams{Path: path})
	if err != nil {
		t.Fatalf("profile skeleton: %v", err)
	}
	for _, secret := range []string{"example.net", "hunter2-secret", "198.51.100.7", "2a70e3a9", "token-secret", "https://sub.example"} {
		if strings.Contains(skeleton, secret) {
			t.Fatalf("skeleton leaks %q:\n%s", secret, skeleton)
		}
	}

	document := skeletonMap(t, path)
	proxies := document["proxies"].([]any)
	if len(proxies) != 2 {
		t.Fatalf("skeleton proxies = %d, want 2", len(proxies))
	}
	for _, item := range proxies {
		proxy := item.(map[string]any)
		if proxy[sealedMarkerKey] != true {
			t.Errorf("proxy %v is not marked sealed", proxy)
		}
		if _, ok := proxy["name"]; !ok {
			t.Errorf("proxy %v lost its name", proxy)
		}
		if _, ok := proxy["type"]; !ok {
			t.Errorf("proxy %v lost its type", proxy)
		}
		for _, field := range []string{"server", "port", "password", "uuid", "tls"} {
			if _, ok := proxy[field]; ok {
				t.Errorf("proxy %v kept %q", proxy, field)
			}
		}
	}
	provider := document["proxy-providers"].(map[string]any)["extra"].(map[string]any)
	if provider[sealedMarkerKey] != true || provider["type"] != "http" {
		t.Errorf("provider skeleton = %v", provider)
	}
	if _, ok := provider["url"]; ok {
		t.Errorf("provider skeleton kept its URL: %v", provider)
	}
	if len(document["proxy-groups"].([]any)) != 1 || len(document["rules"].([]any)) != 2 {
		t.Errorf("skeleton lost groups or rules: %v", document)
	}
	if _, ok := document["sub-rules"].(map[string]any)["sub"]; !ok {
		t.Errorf("skeleton lost sub-rules: %v", document)
	}
}

func TestSealedSkeletonRejectsPlainProfiles(t *testing.T) {
	path := writeBaseProfile(t, baseProfile)

	_, err := handleGetProfileSkeleton(PathParams{Path: path})
	var methodErr *MethodError
	if !errors.As(err, &methodErr) || methodErr.Code != "invalid_arguments" {
		t.Fatalf("skeleton of a plain profile = %v, want invalid_arguments", err)
	}
}

func TestSealedBackfillRestoresProxies(t *testing.T) {
	home, path := writeSealedSkeletonProfile(t, "52", sealedSkeletonProfile)
	config := skeletonMap(t, path)
	config["proxies"] = append(config["proxies"].([]any), map[string]any{
		"name":   "Home-Exit",
		"type":   "socks5",
		"server": "127.0.0.1",
		"port":   1080,
	})
	config["proxy-groups"] = append(config["proxy-groups"].([]any), map[string]any{
		"name":    "Added",
		"type":    "select",
		"proxies": []any{"Tokyo-Special", "Home-Exit"},
	})
	writeRunningConfig(t, home, config)

	cfg, err := loadSetupConfig(&SetupParams{SealedSource: path})
	if err != nil {
		t.Fatalf("loadSetupConfig = %v", err)
	}
	t.Cleanup(func() { closeUnappliedConfig(cfg) })
	for _, name := range []string{"Tokyo-Special", "Node-B", "Home-Exit"} {
		if cfg.Proxies[name] == nil {
			t.Errorf("loaded config has no proxy %s", name)
		}
	}

	definition, err := backfilledProxy(t, "Tokyo-Special")
	if err != nil {
		t.Fatalf("proxy definition: %v", err)
	}
	want := map[string]any{
		"name":     "Tokyo-Special",
		"type":     "trojan",
		"server":   "example.net",
		"port":     443,
		"password": "hunter2-secret",
	}
	for key, value := range want {
		if definition[key] != value {
			t.Errorf("backfilled %s = %#v, want %#v", key, definition[key], value)
		}
	}
	added, err := backfilledProxy(t, "Home-Exit")
	if err != nil {
		t.Fatalf("definition of the added proxy: %v", err)
	}
	if added["server"] != "127.0.0.1" {
		t.Errorf("added proxy = %v, want it left as the host wrote it", added)
	}
}

func TestSealedBackfillRejectsUnknownName(t *testing.T) {
	home, path := writeSealedSkeletonProfile(t, "53", sealedSkeletonProfile)
	config := skeletonMap(t, path)
	proxies := config["proxies"].([]any)
	proxies[0].(map[string]any)["name"] = "Ghost"
	writeRunningConfig(t, home, config)

	_, err := loadSetupConfig(&SetupParams{SealedSource: path})
	var methodErr *MethodError
	if !errors.As(err, &methodErr) || methodErr.Code != "sealed_skeleton_stale" {
		t.Fatalf("loadSetupConfig with a stale skeleton = %v, want sealed_skeleton_stale", err)
	}
	if !strings.Contains(err.Error(), "Ghost") {
		t.Errorf("error = %v, want it to name the missing proxy", err)
	}
}

func TestSealedBackfillRejectsUnknownProvider(t *testing.T) {
	home, path := writeSealedSkeletonProfile(t, "54", sealedSkeletonProfile)
	config := skeletonMap(t, path)
	providers := config["proxy-providers"].(map[string]any)
	providers["ghost"] = map[string]any{sealedMarkerKey: true, "type": "http"}
	writeRunningConfig(t, home, config)

	_, err := loadSetupConfig(&SetupParams{SealedSource: path})
	var methodErr *MethodError
	if !errors.As(err, &methodErr) || methodErr.Code != "sealed_skeleton_stale" {
		t.Fatalf("loadSetupConfig with a stale provider = %v, want sealed_skeleton_stale", err)
	}
}

func TestSealedBackfillNeverWritesPlaintext(t *testing.T) {
	home, path := writeSealedSkeletonProfile(t, "55", sealedSkeletonProfile)
	config := skeletonMap(t, path)
	writeRunningConfig(t, home, config)

	cfg, err := loadSetupConfig(&SetupParams{SealedSource: path})
	if err != nil {
		t.Fatalf("loadSetupConfig = %v", err)
	}
	t.Cleanup(func() { closeUnappliedConfig(cfg) })

	err = filepath.WalkDir(home, func(path string, entry os.DirEntry, err error) error {
		if err != nil || entry.IsDir() || isSealedProfilePath(path) {
			return err
		}
		data, readErr := os.ReadFile(path)
		if readErr != nil {
			return readErr
		}
		for _, secret := range []string{"hunter2-secret", "example.net", "token-secret", "2a70e3a9"} {
			if bytes.Contains(data, []byte(secret)) {
				t.Errorf("%s holds the plaintext %q", path, secret)
			}
		}
		return nil
	})
	if err != nil {
		t.Fatalf("walk home: %v", err)
	}
	running, err := os.ReadFile(filepath.Join(home, "config.yaml"))
	if err != nil {
		t.Fatal(err)
	}
	if !bytes.Contains(running, []byte(sealedMarkerKey)) {
		t.Errorf("config.yaml is not the host's skeleton anymore: %s", running)
	}
}

func TestSealedSkeletonEntryPoolNamesMatchBackfill(t *testing.T) {
	home, path := writeSealedSkeletonProfile(t, "56", entryPoolProfile)

	document := skeletonMap(t, path)
	names := map[string]bool{}
	for _, item := range document["proxies"].([]any) {
		names[item.(map[string]any)["name"].(string)] = true
	}
	for _, want := range []string{"edge / east", "edge / west"} {
		if !names[want] {
			t.Fatalf("skeleton names = %v, want the expanded %q", names, want)
		}
	}
	writeRunningConfig(t, home, document)

	cfg, err := loadSetupConfig(&SetupParams{SealedSource: path})
	if err != nil {
		t.Fatalf("loadSetupConfig = %v", err)
	}
	t.Cleanup(func() { closeUnappliedConfig(cfg) })
	for _, want := range []string{"edge / east", "edge / west"} {
		if cfg.Proxies[want] == nil {
			t.Errorf("backfilled config has no expanded proxy %q", want)
		}
	}
	if cfg.Proxies["edge"] == nil || cfg.Proxies["edge"].Type().String() != "URLTest" {
		t.Errorf("entry pool group was not restored: %#v", cfg.Proxies["edge"])
	}
	definition, err := backfilledProxy(t, "edge / west")
	if err != nil {
		t.Fatalf("definition of an expanded proxy: %v", err)
	}
	if definition["server"] != "2001:db8::10" || definition["port"] != 8443 {
		t.Errorf("expanded proxy = %v, want the pool entry's server", definition)
	}
}

func TestSealedProxyDefinitionStaysSkeleton(t *testing.T) {
	home := setSealedTestHome(t)
	resetSealedStore(t)
	setSealedTestCacheKey(t)
	const profileYAML = "proxies:\n" +
		"  - {name: Tokyo-Special, type: trojan, server: example.net, port: 443, password: hunter2-secret}\n" +
		"rules:\n  - MATCH,Tokyo-Special\n"
	if _, err := handleSealedOpen(buildSealedOpenRequest(t, "device-abc", "51", profileYAML)); err != nil {
		t.Fatalf("open sealed profile: %v", err)
	}
	source := sealedProfilePath(home, "51")
	skeleton, err := handleGetProfileSkeleton(PathParams{Path: source})
	if err != nil {
		t.Fatalf("skeleton: %v", err)
	}
	if err := os.WriteFile(runningConfigPath(), []byte(skeleton), 0o600); err != nil {
		t.Fatal(err)
	}
	setRunningSealedSource(source)
	t.Cleanup(func() { setRunningSealedSource("") })

	definition, err := handleGetProxyDefinition(NameParams{Name: "Tokyo-Special"})
	if err != nil {
		t.Fatalf("proxy definition: %v", err)
	}
	encoded, _ := json.Marshal(definition)
	for _, secret := range []string{"hunter2-secret", "example.net"} {
		if bytes.Contains(encoded, []byte(secret)) {
			t.Fatalf("proxy definition hands %q to the host", secret)
		}
	}
}

func backfilledProxy(t *testing.T, name string) (map[string]any, error) {
	t.Helper()
	raw, err := readSealedBackfilledRaw(runningConfigPath(), runningSealedSource())
	if err != nil {
		return nil, err
	}
	for _, proxy := range raw.Proxy {
		if proxy["name"] == name {
			return proxy, nil
		}
	}
	return nil, nil
}
