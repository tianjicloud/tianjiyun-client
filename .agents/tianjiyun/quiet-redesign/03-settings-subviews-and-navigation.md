# Q4：设置深层子页、页面入口与导航壳 Quiet 统一规范

> 目标：在 Q1~Q3 完成主流程全部核心页后，消除设置二级子页（备份恢复、免责声明、快捷键、系统服务、高级配置、按需连接、应用访问控制、DNS/网络页）、错误/扫码页以及导航侧栏/底栏上残余的旧版 `BusinessSettingsCard`、`BusinessPrimaryButton`、`BusinessSecondaryButton` 与 `BusinessText`。

## 一、Q4-A：设置与账号下钻高频子页 & 独立功能页

1. **`lib/views/settings/business_settings_part.dart`**：
   - 将 `_BusinessDelayTestTimeoutPage` 中唯一残余的 `BusinessSettingsCard(items: [DelayTestTimeoutItem()])` 改为 `TjSection(first: true, ...)`。
2. **`lib/views/tools.dart`（Business 移动端 DNS/网络辅助页面）**：
   - `BusinessMobileDnsResourcesView` / `_BusinessDnsResourcesPage` / `_BusinessNetworkPage` 中仍引用 `BusinessSettingsCard` 与 `BusinessPrimaryButton`/`BusinessSecondaryButton` 的分支，全部迁为 `TjPageHeader` / `TjSection` / `TjRow` / `TjButton`（保留普通非 Business `ToolsView` 的现有结构与 `views_smoke_test` 兼容）。
3. **`lib/views/backup_and_restore.dart`**：
   - 去除 `BusinessSettingsCard`、`BusinessPrimaryButton`、`BusinessSecondaryButton`；WebDAV 配置、备份、导出/恢复分段分别使用 `TjSection`、`TjRow.nav`/`TjRow.value` 与 `TjButton.primary` / `TjButton.secondary`（`TjButtonSize.small`），确保备份操作提示和 `views_smoke_test` / `dialog_test` 不受影响。
4. **`lib/views/disclaimer.dart`**：
   - 去除 `BusinessPrimaryButton`、`BusinessSecondaryButton`，确认与拒绝/退出按钮统一使用 `TjButton.primary` / `TjButton.secondary`（保留弹窗与整页两种渲染入口）。
5. **`lib/views/hotkey.dart` & `lib/views/system_service.dart`**：
   - 去除 `BusinessSettingsCard`、`BusinessPrimaryButton`、`BusinessSecondaryButton`；分组列表使用 `TjSection` / `TjRow`，操作按钮使用 `TjButton`；严格保住 `test/views/hotkey_view_test.dart` 与 `test/views/system_service_test.dart`。
6. **`lib/pages/error.dart` & `lib/pages/scan.dart`**：
   - 将错误页与扫码页中的 `BusinessPrimaryButton` / `BusinessSecondaryButton` 替换为 `TjButton.primary` / `TjButton.secondary`（注意 `test/pages/error_test.dart` 与 `test/pages/scan_test.dart` 是否注入了 `ViewScope`）。

## 二、Q4-B：高级配置子页 & 业务导航壳统一

1. **`lib/widgets/business_navigation.dart`（全局桌面侧栏 + 手机底栏）**：
   - 选中条目圆角与超级椭圆（`AppShape`）、字号角色与 `TjText` 令牌、订阅摘要文本对比度全面对齐 `.agents/surfaces.md` 与 `.agents/tianji-design.md`，保住 `test/pages/business_navigation_test.dart` 全部键盘焦点与断点断言。
2. **`lib/views/config/general.dart` / `on_demand.dart` / `lib/views/access.dart` / `lib/views/developer.dart` / `lib/views/dashboard/edit.dart`**：
   - 当用于 Business 设置（如 `GeneralView(advancedOnly: true)`、`OnDemandView`、`AccessView`、`DeveloperView(business: true)`、`BusinessDashboardEditor`）时，去除 `BusinessSettingsCard`、`BusinessPrimaryButton`、`BusinessSecondaryButton`，迁入 `TjSection`、`TjRow`、`TjButton`。
3. **最终验证门禁**：
   - 对全仓执行 `dart format --output=none --set-exit-if-changed lib test`
   - `flutter analyze --no-fatal-infos`
   - `bash tool/hooks/comment_density.sh`（覆盖改动文件）
   - `flutter test test/lint/ test/ui/tj/` 及覆盖改动页面的测试集（有条件时运行 `dart run tool/test.dart`）。
