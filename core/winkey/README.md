# winkey：Windows 专线设备密钥

为每台 Windows 机器的当前用户创建一把机器级 ECDSA P-256、不可导出的签名密钥，
别名固定为 `TianjiCloud-device-<SID>`。密钥可通过两种 CNG provider 存放：

| provider | CNG 名称 | 说明 |
| --- | --- | --- |
| `ksp` | `Microsoft Software Key Storage Provider` | 默认。软件密钥，行为与第一阶段一致。 |
| `tpm` | `Microsoft Platform Crypto Provider`（PCP） | 密钥驻留 TPM，签名由 TPM 完成。 |

两种 provider 使用相同的算法（`ECDSA_P256`）、`NCRYPT_MACHINE_KEY_FLAG`、不可导出
策略和 DACL（SYSTEM / Administrators 全权，owner SID 只读）。

## 开关

默认走 `ksp`，只有显式打开才尝试 TPM：

- 提权子命令：`device-key provision|replace [--owner-sid SID] [--provider tpm|ksp] [--status-file F]`
  - `--provider` 省略时为 `ksp`。
- Dart 编译期常量：`windowsTpmKeyEnabled = bool.fromEnvironment('TJ_WINDOWS_TPM')`
  （默认 `false`）。为 `true` 时 `CoreDeviceKeyProvisioner` 会传 `--provider tpm`。

## 回落

请求 `tpm` 但 PCP 不可用（无法打开 provider、`NTE_DEVICE_NOT_READY`、机器没有
TPM、finalize 失败等）时，会自动回落到 `ksp` 并在子命令 JSON 结果里标注：

```json
{"ok":true,"provider":"ksp","fallback_reason":"open_provider: ..."}
```

成功使用 TPM 时结果为 `{"ok":true,"provider":"tpm"}`。回落前会清理 TPM 中的半成品
密钥，避免同一 owner 留下两把。`replace` 会先在两个 provider 中删除同名密钥，再
创建新的，因此从 KSP 迁移到 TPM（或反向）后只保留一把。

## 打开顺序

签名端（Go `Signer` 与 Dart `NcryptWindowsKsStore`）打开别名时先试 PCP，再试 KSP；
`NTE_BAD_KEYSET` 视为该 provider 中不存在，继续下一个。实际采用的 provider 用于：

- Dart `WindowsDeviceKeyProvider.modeLabel`：`tpm` / `ksp`（诊断行里的 `keyMode=`）。
- Go `Signer`：`BindCertificate` 成功后记录 provider，签名错误信息里带上它。

TPM 签名若连续 5 次超过 150ms，会以 `log.Warnln` 记录一次
`TPM signing slow: <ms>`，每 10 分钟最多一次，不改变签名行为。上报的保护等级仍为
`os_keystore`，服务端契约不变。

## 测试

纯逻辑（provider 选择顺序、回落 JSON 字段、慢签名日志节流）不依赖 Windows，可在
任意平台运行：

```sh
cd core
go test ./winkey/ ./deviceauth/
```

Windows 侧交叉检查：

```sh
cd core
GOOS=windows GOARCH=amd64 go vet ./winkey/ ./cmd/core/
GOOS=windows GOARCH=arm64 go build ./cmd/core/
```

Dart 测试位于 `test/core/windows_device_key_test.dart`，覆盖开关关闭时不传
`--provider tpm`、打开时传入，以及 `modeLabel` 的 `ksp` / `tpm`。

## 用 TPM 构建测试包

```sh
flutter build windows --dart-define=TJ_WINDOWS_TPM=true
```

构建后的包在首次绑定（或触发 replace）时会以提权子命令传入 `--provider tpm`；
若本机没有可用 TPM，会按上面的规则回落到 KSP，绑定仍能完成。

## Measured DACL (2026-12-10, GitHub windows-latest x64 and windows-11-arm, build 26100)

Created with `D:P(A;;GA;;;SY)(A;;GA;;;BA)(A;;GR;;;<owner>)`, the KSP stores:

| SID | mask |
|---|---|
| S-1-5-18 (SYSTEM) | `0xd01f01ff` |
| S-1-5-32-544 (Administrators) | `0xd01f01ff` |
| owner | `0x80120089` (GENERIC_READ, READ_CONTROL, SYNCHRONIZE, 0x89) |

The owner mask carries none of `ownerForbiddenMask` (DELETE, WRITE_DAC, WRITE_OWNER,
GENERIC_ALL, GENERIC_WRITE), so `validateDACL` accepts it. Provision, replace and a
second provision that reuses the key all succeeded. The runners have no TPM:
`--provider tpm` fell back to KSP with
`fallback_reason: open_provider: The device that is required by this cryptographic provider is not ready for use.`

## Reuse across providers (2026-12-10, same runners)

Without `replace`, provisioning first opens the alias in the signer's order (PCP, then KSP)
and reuses that key, so a `--provider tpm` request on a machine that already holds a KSP key
returns the KSP key instead of minting a second one the signer would never open. Measured:
provision, provision again and `provision --provider tpm` returned the same SPKI;
`replace --provider tpm` and `replace` each produced a new one.

## Install folder and TPM (2026-12-10)

- The app elevates the core when it lives under Program Files or in the folder the installer
  recorded (`HKLM\...\Uninstall\30364F38-..._is1`, `InstallLocation`). Measured with `/DIR=` on
  windows-latest. Any other folder counts as portable and falls back to the file key.
- Windows 11 build 26200 with a real TPM: `device-key replace --provider tpm` returned
  `provider: tpm` with no fallback.
- The installer provisions before the app runs, and an existing key is reused. A TPM release
  must therefore pass `--provider tpm` in `inno_setup.iss` as well as set `TJ_WINDOWS_TPM`.
