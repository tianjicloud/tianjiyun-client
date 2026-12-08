# 天机保障服务：Android 单钥 mTLS 可行性原型与四端 Signer 结论（2026-12-08）

- 所属分支：`wip/secure-sub-android-signer-20261208`（未合并，待真机验收）
- 原则：最小独立原型，不改动现有出站与连接行为，默认关闭，不修改 `core/Clash.Meta` submodule

---

## 一、原型文件清单与边界

| 文件 | 职责 |
|---|---|
| `core/deviceauth/signer.go` | 平台无关的 `CallbackSigner`（实现 `crypto.Signer`，强制校验 P-256 SPKI），提供 `SignMessageSHA256`（订阅请求签名）、`BuildMihomoMTLSConfig`（基于 `mihomo/component/ca.GetTLSConfig` + `github.com/metacubex/tls` 的 TLS 1.3 `GetClientCertificate` 回调，强制校验叶证书 SPKI 与 Signer 一致、禁用会话恢复、不落 PEM、不导出私钥）及 `DialMTLS` |
| `core/deviceauth/signer_test.go` | Go 单元测试：用内存 P-256 密钥模拟不可导出私钥回调，验证同一把密钥完成订阅请求签名、CSR 签发与本地 TLS 1.3 `RequireAndVerifyClientCert` 服务端 mTLS 握手及收发数据，并覆盖错证书、回调失败、非 P-256 公钥负对照 |
| `core/mobile/device_signer.go` | Android gomobile 独立入口（`//go:build android`）：定义 `DeviceSignerCallback`（每方法均返回 `error`，遵守 gobind JNI 异常清理规则）和原型测试函数 `RunDeviceMTLSPrototype` |
| `android/service/src/main/java/com/follow/clash/service/deviceauth/AndroidDeviceKeyStore.kt` | Android Keystore Kotlin 封装：生成硬件保护（StrongBox 优先、自动回落 TEE）P-256 密钥并携带 `attestationChallenge`、导出证明证书链、导出规范 SPKI、`SHA256withECDSA` 签消息、`NONEwithECDSA` 签 32 字节摘要、提供 `DeviceSignerCallback` 适配器 |

### 关键实现约束：`DIGEST_SHA256` 与 `DIGEST_NONE` 必须同时声明
- Go `crypto.Signer.Sign(rand, digest, opts)` 在 TLS 1.3 `CertificateVerify` 阶段收到的是 **32 字节已计算好的 SHA-256 摘要**，而不是原始报文。
- Android Keystore 对已计算摘要签名需使用 `Signature.getInstance("NONEwithECDSA")`，而对原始订阅请求签名使用 `Signature.getInstance("SHA256withECDSA")`。
- 因此 `KeyGenParameterSpec.Builder` **必须同时配置 `setDigests(DIGEST_SHA256, DIGEST_NONE)`**；若只配 `DIGEST_SHA256`，TLS 1.3 握手阶段回调 Keystore 会抛出 `InvalidKeyException`（摘要不匹配）。

---

## 二、已证明范围 vs 待真机验证范围

### 本机单测已证明（软件模拟回调）
1. 同一 `CallbackSigner`（仅暴露 `PublicKeySPKI` 与 `SignDigest` 回调，不接触私钥字节）可同时完成：
   - 订阅请求 UTF-8 文本的 ECDSA-SHA256 ASN.1 DER 签名与验签；
   - `x509.CreateCertificateRequest` 签发 CSR；
   - 通过 mihomo 使用的 `github.com/metacubex/tls` + `component/ca.GetTLSConfig` 建立 TLS 1.3 mTLS 连接并收发数据；
   - 服务端核验对端客户端证书公钥 SPKI 与 Signer 完全一致。
2. 负对照通过：叶证书公钥与 Signer 不匹配被拒绝；回调返回错误时握手失败；非 P-256（RSA）公钥被拒绝。
3. Android 侧 `GOOS=android GOARCH=arm64 CGO_ENABLED=0 go vet -tags=with_gvisor ./mobile ./deviceauth` 静态检查通过（无 cgo 依赖）。

### 必须由真机验证（本轮未执行，待运营方真机配合）
1. 目标机型（含大陆 OEM / 无 GMS / 侧载 APK）上 `KeyPairGenerator("EC", "AndroidKeyStore")` 带 `attestationChallenge` 能否稳定生成 TEE / StrongBox 密钥并返回可验证的 Key Attestation 证书链。
2. `DIGEST_NONE` + `NONEwithECDSA` 在目标机型 StrongBox 与 TEE 上是否均支持（部分老旧 StrongBox 芯片对 `DIGEST_NONE` 存在厂商差异，若 StrongBox 拒绝需记录并回落 TEE）。
3. Android VPN 服务进程（`com.follow.clash.service.VpnService` 所在进程，注意 Android 多进程 UID 相同但需实测 Keystore IPC 访问稳定性与熄屏/后台锁屏态访问）中能否正常调用 `AndroidDeviceKeyStore.asMobileCallback(alias)` 完成跨 JNI 回调签名。
4. 真机 VPN 服务进程通过 `com.follow.clash.core.mobile.Mobile.runDeviceMTLSPrototype(...)` 真实握手隔离测试 TLS 1.3 服务端并完成数据收发。

---

## 三、Android 真机验证步骤（运营方配合执行）

> 前提：不连接生产服务器；测试服务端运行在隔离测试机或局域网开发机上，测试完即关闭端口。

1. **构建带原型的测试 APK**：
   - 切到分支 `wip/secure-sub-android-signer-20261208`，使用 JDK 17 构建 Android `:core`（gomobile AAR）、`:service` 与 debug/测试 APK，安装到目标真机（含未 root 正常机、无 GMS 机、侧载安装）。
2. **准备隔离测试 mTLS 服务端**：
   - 在开发机/隔离测试机起一个仅监听测试端口的 TLS 1.3 服务端（`ClientAuth: RequireAndVerifyClientCert`，使用测试 CA 签发服务端证书），并准备一个测试签发脚本（收 CSR 签发 24 小时测试客户端证书）。
3. **步骤 1 — 生成受证明密钥并取证明链**：
   - 在真机 App（或测试触发入口）传入服务端下发的 32 字节随机 `attestationChallenge`，调用：
     ```kotlin
     val ks = AndroidDeviceKeyStore()
     val res = ks.generateAttestedKey("tj_proto_device_key", challenge, preferStrongBox = true)
     ```
   - 导出 `res.attestationChainDer`（Base64）与 `res.publicKeySpkiDer`，在服务端侧按 Google Key Attestation 规范校验：根证书、证书链、challenge 一致、叶公钥等于 SPKI、安全级别（StrongBox/TEE）、`verifiedBootState=VERIFIED`、`deviceLocked=true`、包名与签名摘要匹配。
4. **步骤 2 — 在 VPN 服务进程验证请求签名与 `NONEwithECDSA`**：
   - 启动 `VpnService`，在其进程内调用 `ks.signMessageSha256(alias, sampleSubInput)` 与 `ks.signDigestNone(alias, sha256(sampleSubInput))`，将两份 DER 签名发回测试脚本用步骤 1 的 SPKI 验签，确认均通过（且验证锁屏/后台态不会触发 `UserNotAuthenticatedException`）。
5. **步骤 3 — 签发测试客户端证书并完成 mTLS 握手**：
   - 用同一把密钥生成 CSR，由测试 CA 签发测试客户端证书 `clientCertPEM`。
   - 在 `VpnService` 进程中调用：
     ```kotlin
     val info = com.follow.clash.core.mobile.Mobile.runDeviceMTLSPrototype(
         testServerAddr,
         "gw.test.local",
         testRootCaPem,
         clientCertPem,
         ks.asMobileCallback("tj_proto_device_key"),
     )
     ```
   - 核对返回值包含 `tls_version=0x304`（TLS 1.3），且测试服务端日志打印的对端证书公钥 SPKI 与步骤 1 登记公钥逐字节一致。
6. **步骤 4 — 负对照**：
   - 替换成另一把密钥签发的客户端证书 → 客户端构建 TLS 配置直接失败；
   - 删除 Keystore 别名后再握手 → 回调报错，握手失败；
   - 关闭测试服务端并清理测试密钥别名。

---

## 四、桌面三端走同一 `crypto.Signer` 接口的可行性与障碍（结论与依据）

> 说明：以下为基于平台安全机制与当前仓库构建事实的静态结论与依据，本轮不实现代码。

| 平台 | 推荐密钥库与后台身份 | 走同一 `crypto.Signer` 接口的可行性 | 核心障碍与边界 |
|---|---|---|---|
| **Windows** | **CNG KSP**：优先 `Microsoft Platform Crypto Provider`（TPM 2.0），无 TPM 回落 `Microsoft Software Key Storage Provider`（仍不可导出但属软件级） | **可行（中等工作量）**。Go/Rust 可通过 `ncrypt.dll`（`NCryptCreatePersistedKey` / `NCryptSignHash`）直接对 32 字节 SHA-256 摘要签名，天然适配 `CallbackSigner` | ① **后台服务运行身份差异**：FlClash 在 Windows 上开启 TUN 时 Core 由 `TianjiCloudHelperService` 以 **`SYSTEM`（LocalSystem）** 运行，而 UI 以登录用户运行。CNG 用户级密钥（`CurrentUser`）对 `SYSTEM` 不可见；需改为 `NCRYPT_MACHINE_KEY_FLAG` 并设置严格 ACL，或由 UI 进程持有用户密钥并通过既有命名管道/RPC 代理签名回调。<br>② **无官方应用身份证明**：TPM 只能证明密钥在 TPM 内，无法证明调用进程是天机官方客户端；且无 TPM 机器只能降级软件 KSP。<br>③ **DPAPI 不可用于签名**：DPAPI 只做对称加解密，不能充当不可导出的 P-256 `crypto.Signer`。 |
| **macOS** | **Keychain / Secure Enclave**（`SecKeyCreateRandomKey` + `kSecAttrTokenIDSecureEnclave` + `SecKeyCreateSignature`） | **接口本身可行，但当前未签名安装包直接阻断** | ① **未签名安装包是硬障碍**：当前 macOS 发行包未做 Apple Developer ID 签名（下载页提示「首次右键打开」）。使用 **Secure Enclave** 与 **Data Protection Keychain**（`kSecUseDataProtectionKeychain`）强依赖有效的代码签名与 `keychain-access-groups` entitlement，未签名/ad-hoc 签名二进制无法使用 Secure Enclave，且每次更新都会破坏旧版 File-based Keychain 的 ACL 导致弹窗或无法静默访问。<br>② **后台提权身份**：TUN 提权运行时需确认 root helper 与用户态登录 Keychain 的访问边界（建议签名留在用户态进程或通过 IPC 回调）。<br>③ **结论**：在解决 Apple Developer ID 签名与公证前，macOS 无法提供硬件级不可导出密钥，只能按方案 §4 暂保留普通 CN2 或先以软件级降级标注。 |
| **Linux** | 无统一硬件密钥库；可选 **TPM 2.0（`/dev/tpmrm0` / PKCS#11）** 或 **Secret Service / 文件权限隔离** | **接口可行，但安全保证最弱** | ① **无通用硬件与证明能力**：大量 Linux 桌面无 TPM 或未给普通用户开放 `/dev/tpmrm0` 权限，且没有任何应用身份证明机制。<br>② **Secret Service 局限**：`gnome-keyring` / `kwallet` 仅提供会话级密文存储（非不可导出签名器），同一桌面会话内任意进程均可读出私钥；且无桌面会话或以 `root` 运行 `tianjicloud-helper.service` 时无法访问用户 D-Bus Secret Service。<br>③ **结论**：Linux 若走同一 `crypto.Signer` 接口，除显式检测到可用 TPM2 外，普遍只能落在软件级保护（标记保护等级为 `software`），无法防本机私钥复制。 |
