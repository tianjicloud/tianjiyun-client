# Q6：高阶配置与编辑子页 Quiet 收尾及旧组件退场规范

> 目标：清除全仓剩余的 `BusinessSettingsCard`、`BusinessPrimaryButton`、`BusinessSecondaryButton` 调用点，覆盖首页 macOS 编辑态、日志/DNS 查询、代理与规则提供方、MITM、内核详情、连接详情以及配置/自定义配置编辑器，最终实现三类旧 Business 控件的 100% 物理退场。

## 一、Q6-A：监控、网络提供方与连接调试子页

1. **`lib/views/dashboard/business.dart`**：
   - 将 `_editing && MacOSStyle.of(context)` 时的重置动作按钮 `BusinessSecondaryButton` 替换为 `TjButton.secondary(size: TjButtonSize.small)`。
2. **`lib/views/logs.dart` & `lib/views/dns_queries.dart`**：
   - 迁移残留的 `BusinessSecondaryButton` 与 `BusinessSettingsCard` 到 `TjButton.secondary(size: TjButtonSize.small)` 与 `TjSection`。
3. **`lib/views/proxies/providers.dart` & `lib/views/config/providers.dart`**：
   - 迁移 `BusinessSettingsCard` 与 `BusinessSecondaryButton` 到 `TjSection`、`TjButton.secondary(size: TjButtonSize.small)`；严格保住 `test/views/proxy_providers_view_test.dart` 与 `test/views/clash_providers_view_test.dart`。
4. **`lib/views/config/mitm.dart`**：
   - 迁移 `BusinessSettingsCard` 与 `BusinessSecondaryButton` 到 `TjSection`、`TjButton.secondary(size: TjButtonSize.small)`；保住 `test/views/mitm_view_test.dart`、`test/views/mitm_modules_view_test.dart`。
5. **`lib/views/dashboard/core_detail.dart` & `lib/features/connection/tracker_info_item.dart`**：
   - 迁移 `BusinessSettingsCard` 与 `BusinessSecondaryButton` 到 `TjSection`、`TjButton.secondary(size: TjButtonSize.small)`；保住 `test/views/dashboard/core_detail_test.dart`、`test/widgets/connection_item_test.dart`、`test/widgets/tracker_info_mitm_host_test.dart`。

## 二、Q6-B：配置与自定义配置编辑器

1. **`lib/views/profiles/edit.dart` & `lib/views/profiles/extend/extend.dart`**：
   - 迁移全部 `BusinessSettingsCard`、`BusinessPrimaryButton`、`BusinessSecondaryButton`（并按需消除该文件中的 `DashboardCard` 包装）到 `TjSection`、`TjRow`、`TjButton.primary` / `TjButton.secondary`、`SurfaceLevel.card` / `TjRadius.cardShape`。
   - 严格保住 `test/features/profile_views_test.dart`、`test/views/custom_profile_edit_test.dart`、`test/widgets/edit_profile_focus_test.dart`、`test/widgets/views_smoke_test.dart`。
2. **`lib/views/profiles/custom/` 目录全部子文件**：
   - `custom.dart`、`custom_proxies.dart`、`groups.dart`、`rules.dart`、`dialers.dart`、`providers.dart`：
     - 将 `BusinessPrimaryButton` / `BusinessSecondaryButton` 替换为 `TjButton.primary` / `TjButton.secondary`（保留弹窗/表单原有职责分工与尺寸语义，行尾使用 `TjButtonSize.small`）。
     - 严格保住 `test/features/custom_profile_views_test.dart`、`test/features/custom_quick_edit_test.dart`、`test/features/custom_rule_form_test.dart`、`test/views/custom_providers_view_test.dart`。

## 三、Q6-C：旧控件退场与全量验收

1. 在 `rg -n "BusinessSettingsCard|BusinessPrimaryButton|BusinessSecondaryButton" lib/ test/` 确认调用点全部归零后：
   - 删除无引用定义（或移除孤立文件 `lib/views/business_settings_card.dart`，并从 `lib/views/dashboard/widgets/card.dart` 移除 `BusinessPrimaryButton` 与 `BusinessSecondaryButton`）。
2. 验证门禁：
   - `dart format --output=none --set-exit-if-changed lib test`
   - `bash tool/hooks/comment_density.sh`（全部改动文件）
   - `flutter analyze --no-fatal-infos`
   - `flutter test test/lint/ test/ui/tj/` 及上述全部覆盖功能测试集（尤其确保 `dead_file_test.dart` 与 `superellipse_corners_test.dart` 全部通过）。
