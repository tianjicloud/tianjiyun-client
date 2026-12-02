# Q7：强隐私防泄漏与防“送中”加固规范

> 目标：在「零配置可用」的前提下，于客户端「隐私与安全」分组提供一键式 **强隐私防泄漏保护（Anti-Leak Shield）**，联动内核 DNS、TUN 严格路由、协议旁路拦截（WebRTC STUN / QUIC / DoT）与 IPv6 防泄漏，并诚实说明代理层与浏览器层指纹的边界。

## 一、保护矩阵与技术实现

新增 `NetworkProps.antiLeakMode`（`@Default(false) bool antiLeakMode`，位于 `lib/models/config.dart`）：

| 防护维度 | 作用机制 | 实现位置 |
| --- | --- | --- |
| **WebRTC / STUN UDP 泄漏拦截** | 向最终 `rules` 最前置注入 `AND,((NETWORK,UDP),(DST-PORT,3478/19302)),REJECT-DROP`，阻止浏览器/客户端通过 UDP STUN 探测暴露真实公网出口 | `lib/common/task.dart` (`_makeRealProfileTask`) 复用 `RulePreset.blockStun` |
| **QUIC (UDP 443) 降级与特征消除** | 前置注入 `AND,((NETWORK,UDP),(DST-PORT,443)),REJECT-DROP`，迫使 HTTPS/HTTP3 回落加密 TCP + 节点代理链路 | `lib/common/task.dart` 复用 `RulePreset.blockQuic` |
| **DoT (853) 绕过拦截** | 前置注入 `DST-PORT,853,REJECT` 与 TUN 入站 853 拦截，防止系统绕开 Fake-IP 发起明文/旁路 DoT 查询 | `lib/common/task.dart` 复用 `RulePreset.blockDot` |
| **DNS 防泄漏与防“送中”锁定** | 强制 `dns.enable = true`、`dns.enhanced-mode = fake-ip`、`dns.respect-rules = true`、`dns.ipv6 = false`；忽略 `appendSystemDns`（不追加 `system://`）；若 `proxy-server-nameserver` 为空则注入暗号 DoH（`https://1.1.1.1/dns-query`, `https://dns.google/dns-query`） | `lib/common/task.dart` (`MakeRealProfileState.antiLeakMode`) |
| **IPv6 与严格路由锁定** | 桌面端锁定 `tun.strict-route = true` 且顶层 `ipv6 = false`；Android `vpnOptionsProvider` 锁定 `ipv6: false` 与 `dnsHijacking: true`；监听 `setupPatchProvider` 变更并自动防抖重载 | `lib/providers/state/system.dart`、`lib/common/task.dart`、`lib/providers/core.dart` |

## 二、设置界面与多语言文案

1. **桌面设置 → 隐私与安全**（`lib/views/settings/business_settings_part.dart` -> `_generalSections`）：
   - 在 `TjSection(title: l10n.businessSettingsPrivacy)` 顶部新增：
     - `TjRow.toggle(leading: GlyphIcon(AppGlyphs.shield), title: l10n.antiLeakMode, subtitle: l10n.antiLeakModeDesc, ...)`
   - 下方保留既有健康统计开关（`healthServiceProvider`），并在 Section `footer` 放置诚实边界脚注 `l10n.antiLeakModeBoundaryNote`（说明代理层可防 DNS / IPv6 / QUIC / STUN 泄漏；浏览器内部 JS / WebGL / Canvas 等本地指纹需在浏览器内控制）。
2. **移动端工具/设置**（`lib/views/tools.dart`）：
   - 确保移动端 `_BusinessMobileSettingsSections` 与桌面端共用 `_generalSections` 隐私分组，或同步挂载该开关。
3. **7 语言本地化（`arb/intl_{en,zh_CN,ja,ru,fr,es,ko}.arb`）**：
   - 新增：`antiLeakMode`、`antiLeakModeDesc`、`antiLeakModeBoundaryNote`，并运行 `dart run intl_utils:generate`。

## 三、变更传播链路检查（遵循 `.agents/setting-changes.md`）

- `setupPatch`（`lib/providers/state/system.dart`）纳入 `networkSettingProvider.select((state) => state.antiLeakMode)`，改动后自动触发 `applyProfileDebounce`。
- 构建 `MakeRealProfileState` 的全部调用方（`lib/providers/core.dart` 或 `lib/common/task.dart`）传入 `antiLeakMode`。
- `vpnOptions`（`lib/providers/state/system.dart`）读取 `antiLeakMode`，使 Android VPN 启动参数同步禁止 IPv6 泄漏并在状态差异时按现有机制提示重启隧道。

## 四、测试验收

1. 运行 `build_runner` 生成 `config.freezed.dart` / `config.g.dart` / `state.freezed.dart` / `state.g.dart` / `system.g.dart` 后，不得手改生成代码。
2. 单元测试覆盖：
   - `_makeRealProfileTask` 开启 `antiLeakMode` 与关闭 `antiLeakMode` 的规则前置注入、`fake-ip`/`respect-rules`/`system://` 屏蔽、`strict-route`、`ipv6` 断言；
   - `vpnOptionsProvider` 开启 `antiLeakMode` 时强制关闭 `ipv6` 与开启 `dnsHijacking`。
3. Widget 测试覆盖桌面与手机设置中隐私分组开关渲染与切换。
4. `dart format`、`comment_density.sh`、`flutter analyze --no-fatal-infos` 及全部相关测试通过。
