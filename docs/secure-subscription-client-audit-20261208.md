# 天机保障服务：客户端泄漏面审计报告（2026-12-08）

- 审计仓库：`tianjiyun-flclash`（当前分支 `tianjiyun-dev`）
- 审计方式：静态只读代码核查（未连接生产环境，未改动业务行为）
- 对照基线：`tianjiv3/docs/secure-subscription-v1.md`（§1、§3、§4、§5、§9）、CC 审核与 Codex 复核意见

---

## 一、配置与凭据落盘路径清单

以下逐条列出客户端（Dart 侧与 Go `core/` 侧）会将配置、节点定义、订阅凭据或运行态敏感数据写入磁盘或对外导出的全部路径。

| # | 位置（路径:行号） | 触发条件 | 写入/导出内容 | 谁能读（权限与访问面） | 保障 profile 下应如何处理 |
|---|---|---|---|---|---|
| 1 | `core/config.go:109-155`<br>`core/ENTRY_POOL.md:7-9` | `applyConfig` 在 `params.Base == nil` 时调用 `loadConfig`；若配置含 `x-tianji-entry-pool` 且原文件无 `age` 加密头，调用 `loadExpandedConfig(..., persist=true)` | 展开入口池后的**完整明文 YAML**（含全部代理服务器地址、端口、UUID/密码、TLS/Reality 参数），覆盖写入 `<homeDir>/config.yaml` | `writeDocumentFile` 固定 `os.Chmod(..., 0o644)`（`core/profile_base.go:310`）。桌面端同机其他本地用户可读；Android 私有目录内本应用（及 root/系统备份）可读 | **禁止落盘**。保障 profile 走独立内存加载路径（`persist=false`），由本机 AEAD 加密缓存在内存中解密、展开并直接 `config.ParseRawConfig`，绝不写回 `config.yaml` |
| 2 | `core/profile_base.go:101-132, 286-317` | `applyConfig` 在 `params.Base != nil` 时调用 `loadConfigWithBase`；仅当已存在的 `config.yaml` 以 `age` 头开头时跳过写盘，否则经临时文件 `.config-*.yaml` 原子替换 `config.yaml` | 合并 overlay（TUN/规则/设置）与原始 profile 后的**完整明文 YAML** | 同上，文件权限 `0o644`。Android VPN 服务冷启动（`ServiceStateMachine.kt:198` → `Core.quickSetup`）和 mihomo 控制器重载均依赖此文件 | **改造 Android 服务冷启动与 Core 加载**：保障 profile 绝不调用 `writeConfigDocument`。改为仅持久化 AEAD 密文缓存（权限 `0o600`），Android `quickSetup` 与桌面后台启动统一从加密缓存内存解开 |
| 3 | `core/profile_base.go:77-93`<br>`lib/providers/actions/setup.dart:782-785` | UI 请求预览/构建完整配置时调用 `core.buildProfile(base)` | 合并后的**完整明文 YAML** 写入 `<homeDir>/responses/*.yaml`（`0o644`），等待 Flutter 读取后删除 | 同机本地用户可读（`0o644`），若进程异常退出文件可能残留直至下次 `clearSpilledResponses` | 保障 profile **禁止调用 `buildProfile` / 预览明文配置**；UI 隐藏配置编辑与源码查看入口 |
| 4 | `core/spill.go:34-75` | 任意 Core RPC 响应超过 `1 MiB`（`responseSpillThreshold = 1 << 20`）时，自动溢出写盘 | 完整 RPC JSON 响应体写入 `<homeDir>/responses/*.json`（`0o644`） | 同机本地用户可读（`0o644`），读取前或崩溃时滞留磁盘 | ① 保障 profile 禁止经 RPC 返回原始配置/节点凭据；② `writeSpilledResponse` 权限应收紧为 `0o600`（配合属主回收机制），并确保不承载保障凭据 |
| 5 | `lib/models/profile.dart:331-345` | 订阅更新或导入完成后调用 `Profile.saveFile` | 先写入 `<tempDir>/temp<uniqueId>`，校验通过后复制到 `<homeDir>/profiles/<id>.yaml`（完整明文 YAML） | `<tempDir>` 在部分平台/配置下为共享临时目录；`<homeDir>/profiles/` 为应用数据目录（受系统备份与本机用户读取影响） | 保障 profile **不走 `saveFile` 写明文 YAML**。HPKE 解封后直接在内存校验，再使用系统密钥库保护的本机密钥做 AEAD 加密，原子写入受保护密文缓存（`0o600`），不经过明文临时文件 |
| 6 | `lib/core/controller.dart:89-117, 162-171` | `validateProfile` 校验配置；`validateConfigWithData` 校验内存字节 | ① 若文件含 `age` 加密头，`:98` 会**原地解密并覆盖为明文**；② 若为分享链接列表，`:115` 转为明文 YAML 写回；③ `validateConfigWithData` 写 `<tempDir>/temp<uniqueId>` | 临时文件与目标 profile 文件均为明文 | 保障 profile 使用独立的 Go 内存校验接口（直接传内存字节或由 Go 解封后内存校验），严禁调用 `validateProfile` / `validateConfigWithData` 落盘 |
| 7 | `lib/providers/actions/setup.dart:1014-1017` | `_setupConfig` 在 `setupParams.base == null` 时 | Dart 侧直接将 `yamlString` 原子写入 `<homeDir>/config.yaml` | 应用数据目录内明文文件 | 保障 profile 禁止走 `setupParams.base == null` 的 Dart 写盘分支；全程由受保护内存通道下发给 Core |
| 8 | `core/Clash.Meta/component/resource/vehicle.go:22, 38-48, 80, 115`<br>`lib/providers/actions/clash_providers.dart:92`<br>`lib/views/proxies/providers.dart:608` | 配置中声明 `proxy-providers` 或 `rule-providers`（HTTP/File）并拉取/更新时 | Provider 远程拉取的原始响应明文写入 `<homeDir>/providers/...`（`vehicle.go` 使用 `0o666` 受 umask 约束，通常 `0o644`） | 同机本地用户可读；且备份/诊断易误带 | 保障 profile **禁止使用外部 `proxy-providers` 交付保障节点**（所有保障网关均内联在密封响应的 `profile_yaml` 中）；若保留公开 `rule-providers`，需确认其仅含规则集不含凭据与后端定位 |
| 9 | `lib/views/profiles/profiles.dart:1918-1935`<br>`lib/providers/actions/proxies.dart:651`<br>`core/config.go:61-83` | 用户点击「导出配置文件」或查看节点详情/复制分享链接（调 `handleGetProxyDefinition`） | 导出完整 `<id>.yaml` 到用户所选路径；或从运行态 `config.yaml`/provider 读取单节点完整 map（含服务器、端口、UUID、密码等） | 导出后脱离应用沙箱，任意进程或用户可传播 | 保障 profile **强制禁用「导出文件」「编辑配置」「查看/复制节点分享链接」**；Go 侧 `handleGetProxyDefinition` 在保障模式下对保障节点返回拒绝或脱敏空值 |
| 10 | `lib/common/backup.dart:28-69, 120-142` | 用户触发本地备份或 WebDAV 备份 | 将 `config.json`、`database.sqlite`（含 profile 元数据与订阅 URL）及所有 `profiles/<id>.yaml` 明文打包为未加密 ZIP | ZIP 无加密，上传至第三方 WebDAV 或保存在外部存储后任何人可读 | 备份清单 `BackupEntries` **排除保障 profile 密文缓存与设备密钥元数据**；恢复到新设备后必须重新登录并走设备登记流程，仅保留普通配置备份能力 |
| 11 | `lib/common/print.dart:61, 140-164` | 应用正常运行时，所有 `commonPrint.log` 与 `[CORE]` 日志每 500ms 批量追加落盘 | 写入 `<homeDir>/diagnostic_logs.txt` 及 `.prev`（上限 256 KiB 轮转）。**注意：写盘前未经过 `redactReport`** | 应用数据目录内明文文本；若日志中打印 URL/错误堆栈/请求头会直接留盘 | ① 保障模块禁止向 `commonPrint` 或 `mihomo/log` 输出任何 `TJ-App-*` 签名/challenge、HPKE 明文、网关证书/私钥或内层凭据；② 建议在 `CommonPrint._recordDiagnostic` 写盘前统一过增强版 `redactReport` |
| 12 | `lib/providers/app.dart:68-76`<br>`lib/common/support_report.dart:8-32`<br>`lib/core/health/log_bundle.dart:110-120`<br>`lib/common/report_redaction.dart:1-76` | 用户导出日志、导出故障支持报告或授权上传健康日志包 | 先写 `<tempDir>/temp<uniqueId>` 再由用户另存，或上传至诊断接口。虽调用 `redactReport`，但当前正则仅脱敏标准 `password/token/uuid/secret`、URL token、分享链接与 PEM 私钥，**未覆盖 `TJ-App-Sig`/`TJ-App-Nonce`/`TJ-App-Pub`/`TJ-App-Device` 或网关域名** | 用户导出文件可被转发给第三方；上传包到达服务端 | 扩展 `redactReport`：增加对 `TJ-App-*` 请求头值、HPKE/base64url 长令牌及保障网关敏感元数据的脱敏规则；导出前删除临时文件；确保诊断包中不含任何后端定位信息 |
| 13 | `lib/common/boot_guard.dart:47-62`<br>`lib/common/preferences_store.dart:52`<br>原生崩溃转储 | 启动/崩溃恢复写 `BootRecord`；偏好设置写 `<homeDir>/shared_preferences.json`；系统级崩溃生成 tombstone/core dump | `BootRecord` 仅含 `stage/profileId/timestamp/failureCount`，无配置明文；`shared_preferences.json` 含订阅 ETag、更新间隔、通用设置；系统崩溃转储可能包含进程堆内存中的已解密配置 | `shared_preferences.json` 位于应用数据目录；原生崩溃转储由操作系统管理 | `shared_preferences.json` 不存保障密文/密钥/签名凭据；保障 profile 禁用 ETag/304（方案 §2）；Go 侧解析完临时 YAML 字节切片后及时清零（zeroize）并释放，减少内存驻留窗口 |
| 14 | `android/app/src/main/AndroidManifest.xml:33-38`<br>`android/app/build.gradle.kts:38` | Android 系统 Auto Backup（Google 云备份 / 设备迁移）或调试包 `adb backup` | `<application>` 标签**未声明 `android:allowBackup`**（Android 默认为 `true`），且未配置 `android:fullBackupContent` 与 `android:dataExtractionRules`。默认会备份 `<filesDir>`（即 Flutter `getApplicationSupportDirectory`，含 `profiles/`、`config.yaml`、`database.sqlite`、`shared_preferences.json`） | Google 云端备份、设备间换机传输（D2D）、或开启调试时的 `adb backup` | 明确设置 `android:allowBackup="false"`（或通过 `android:dataExtractionRules` + `android:fullBackupContent` 严格排除保障缓存目录、数据库与密钥状态文件，并禁用云端与 D2D 迁移） |

---

## 二、`core/hooks.go` 的 `relaxCertVerify` / `SkipCertVerify` 实际作用范围

### 1. 代码核查结论（验证 Codex 关于 `caOption` 的判断）

**结论：Codex 的判断属实，Go 侧 `relaxCertVerify` 并非作用于全部 TLS 连接，而是受 `caOption == (ca.Option{})` 条件约束；但 Dart 侧还存在第二个全局证书放宽钩子，必须一并隔离。**

#### Go 侧调用链
1. **注册点**：`core/hooks.go:17`
   ```go
   mihomoHttp.TLSConfigHook = relaxCertVerify
   ```
2. **实现点**：`core/certificate.go:14-29`
   当原子布尔值 `skipCertVerify`（由 `core/config.go:293` 根据 `CoreOptions.SkipCertVerify` 设置）为 `true` 时，将 `tlsConfig.InsecureSkipVerify = true`，并安装只打警告日志、始终返回 `nil` 的 `VerifyConnection`。
3. **唯一触发点**：`core/Clash.Meta/component/http/http.go:69` → `core/Clash.Meta/component/http/patch.go:11-15`
   ```go
   func applyTLSConfigHook(caOption ca.Option, tlsConfig *tls.Config) {
       if TLSConfigHook != nil && caOption == (ca.Option{}) {
           TLSConfigHook(tlsConfig)
       }
   }
   ```
4. **受影响的连接**（全仓仅以下 3 处调用 `mihomoHttp.HttpRequest` 且未传非空 `ca.Option`）：
   - `core/Clash.Meta/component/resource/vehicle.go:139`：Proxy/Rule Provider 远程拉取
   - `core/Clash.Meta/component/geodata/init.go:74`：GeoIP/GeoSite 下载
   - `core/Clash.Meta/component/updater/utils.go:19`：Geo 数据库/外部资源更新下载
5. **不受影响的连接**：
   - `core/Clash.Meta/component/updater/update_core.go:179, 202`：显式传入 `WithCAOption(ca.Option{ZeroTrust: true})`，因 `caOption != ca.Option{}` 被跳过。
   - mihomo 所有出站协议（`vless.go:207`、`trojan.go:134`、`anytls.go:155`、`hysteria2.go:181`、`vmess.go:232` 等）：各自读取单个节点配置中的 `skip-cert-verify` 字段，不走 `mihomoHttp.TLSConfigHook`。
   - 任何独立创建的 `http.Transport` / `tls.Dial` / 保障网关 dialer。

#### Dart 侧全局钩子（需特别注意）
- `lib/common/http.dart:11-15, 71-95`：`FlClashHttpOverrides.createHttpClient` 为 Dart 默认 `HttpClient` 安装了 `badCertificateCallback = allowBadCertificate(...)`。当用户关闭设置中的「证书校验」（`appSettingProvider.checkCertificate == false`）时，**所有经默认 `HttpClient` / Dio 发出的 HTTPS 请求（包括当前订阅拉取 `lib/models/profile.dart:241`）都会跳过证书校验**。

### 2. 保障 profile 下的处理建议
- **保障订阅拉取与设备登记/续签**：放在 Go 侧独立 `http.Client` / `http.Transport` 实现（不经 `mihomoHttp.HttpRequest`，也不经 Dart `FlClashHttpOverrides`），强制 `InsecureSkipVerify: false` 并叠加常规链 + 域名校验后的 SPKI Pin 校验（`VerifyConnection`）。
- **保障网关 mTLS 出站**：独立构造 `tls.Config`（TLS 1.3、`InsecureSkipVerify: false`、SPKI Pin + 专用 CA 校验），解析保障配置时强制拒绝任何 `skip-cert-verify: true` 的保障节点。
- **负对照验收**：在 UI 中关闭「证书校验」（即开启 `SkipCertVerify`）的状态下，分别用自签代理 CA 劫持保障订阅入口与保障网关，二者均必须握手失败。

---

## 三、`allow-lan`、`mixed-port`、`external-controller` 默认值与可改入口

### 1. 现状盘点

| 配置项 | 默认值（路径:行号） | 生效与下发路径 | 用户/外部可改入口 |
|---|---|---|---|
| `allow-lan` | `false`<br>（`lib/models/clash_config.dart:2158`） | `lib/common/task.dart:267` 写入配置；`core/config.go:232-234` 运行时热更新 | ① 设置页「局域网代理」`lib/views/config/general.dart:315-318`<br>② 仪表盘局域网 IP 卡片 `lib/views/dashboard/widgets/intranet_ip.dart:41-76, 119-141`<br>③ 桌面端外部控制器 `PATCH /configs`（`embedMode == false`） |
| `mixed-port` | `7890`<br>（`lib/models/clash_config.dart:44, 2152`） | `lib/common/task.dart:258` 写入配置；`core/config.go:229-231` 热更新。当 `allow-lan=false` 时监听 `127.0.0.1:7890`，默认无认证（`authentication` 为空） | ① 设置页端口表单 `lib/views/config/general.dart:87-109` & `lib/views/config/general/port_form.dart:26-119`<br>② 启动冲突换端口 `lib/views/core_startup_failure.dart:19`<br>③ 桌面端外部控制器 `PATCH /configs` |
| `external-controller` | `ExternalControllerStatus.close`（空字符串 `''`）<br>开启时固定 `127.0.0.1:9090`<br>（`lib/models/clash_config.dart:2201-2203`<br>`lib/enum/enum.dart:382-391`） | `lib/providers/actions/setup.dart:798-814`：Safe Mode 强制关闭，且 **`secret` 为空时强制关闭**；`lib/common/task.dart:223-232` 写入地址并强制清空 `external-controller-tls/unix/pipe`；`core/config.go:335-349` 热更新 | ① 设置页 `lib/views/config/general.dart:320-331`<br>② 开发者页 `lib/views/developer.dart:104-158`<br>③ 工具页 `lib/views/tools.dart:704-781` |

### 2. 外部控制器接口导出面（`core/Clash.Meta/hub/route/`）

控制器开启后挂载于 `server.go:105-160`（`secret` 非空时受 Bearer 认证保护）：
- `GET /configs`（`configs.go:134-137` → `executor.GetGeneral()`）：导出入站端口、`allow-lan`、**入站代理 `authentication` 明文账密**、TUN 配置、`tuic-server`/`ss-config`/`vmess-config`、模式、日志级别、GeoX URL。不导出出站节点凭据。
- `GET /proxies`、`GET /proxies/{name}`（`proxies.go:62-72` → `adapter/adapter.go:136-162` & `outbound/base.go:128-133`）：仅导出节点名称、类型、UUID（内存随机 ID，非节点凭据）、延迟历史、provider 名、dialer-proxy、策略组当前选中项；**不导出**服务器地址、端口、认证 UUID/密码或客户端私钥。
- `GET /providers/proxies`、`GET /providers/rules`（`provider.go:40-50, 123-128` → `adapter/provider/provider.go:130-141`）：导出 provider 名称、类型、成员列表（同 `/proxies`）、testUrl、subscriptionInfo；不导出订阅 URL 原文，但 `PUT` 可触发远端更新。
- `GET /connections`、`GET /logs`、`GET /rules`：实时连接目标、规则匹配和内核日志流。
- **高风险点（桌面端 `embedMode == false`）**：`core/Clash.Meta/hub/route/server.go:41` 默认 `embedMode = false`，仅 Android 在 `patch_android.go:6` 设为 `true`。这意味着桌面端开启外部控制器后，`PUT /configs`（可从任意路径或 payload 重载配置）、`PATCH /configs`（可改 `allow-lan: true`、`log-level: debug`）和 `POST /restart` 全部开放；且 `log-level == debug` 时还会挂载 `/debug/pprof`（`server.go:108-118`）。

### 3. 保障 profile 下的处理建议
- **`allow-lan`**：在 `_effectivePatchConfig`（`setup.dart:792`）及 Go Core `applyConfig`/`updateConfig` 双层**强制锁定为 `false`**，UI 上对保障 profile 置灰并提示原因，防止局域网共享转发。
- **`external-controller`**：保障 profile 激活时在 Dart 与 Go 双层**强制关闭**（`ExternalControllerStatus.close`，清空 `Addr/TLSAddr/UnixAddr/PipeAddr`）；同时建议在桌面端 Core 初始化时全局设置 `route.SetEmbedMode(true)`，杜绝普通模式下经控制器 `PUT /configs` 绕过客户端配置管线。
- **`mixed-port`**：保留本机回环监听（`127.0.0.1`）以支持系统代理和桌面应用，但严格绑定回环地址（配合 `allow-lan: false`）；同时尊重用户原有普通 profile 的端口设置，不破坏普通订阅行为。
