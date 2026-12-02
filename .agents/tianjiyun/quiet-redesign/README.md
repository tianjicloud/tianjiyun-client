# 天机 Quiet 界面与交互改造设计规范总览

本目录保存 **Tianji Cloud 客户端（Business 模式）** 后续全部 Quiet 改造的设计稿、交互规范、业务契约与验收门禁，确保无论由哪位开发者或 AI 模型接手实施，都能产出视觉一致、交互克制、且不破坏现有核心稳定性的实现。

## 设计基线（必读前置）

所有设计与代码均须同时遵守以下仓库规范：

1. [`.agents/tianji-design.md`](../tianji-design.md)：Quiet 五条核心原则、令牌（`TjSpace` / `TjText` / `TjRadius` / `TjMotion`）及基础组件（`lib/ui/tj/tj.dart`）。
2. [`.agents/surfaces.md`](../surfaces.md)：四层表面层级（`page` → `card` → `block` → `inset`）、分割线必须使用 `Divider.colorOf(context)`（禁止新写 `outlineVariant` 分割线）、无卡片描边/阴影。
3. [`.agents/rules.md`](../rules.md)：
   - 全部圆角使用 superellipse（`AppShape` / `AppRadius`），禁止 `RoundedRectangleBorder`、`StadiumBorder`、`ClipRRect`、`drawRRect`、`BoxDecoration.borderRadius`。
   - 禁止在应用代码导入 `package:flutter/material.dart`（统一 `package:flutter/widgets.dart` 与 `prism_ui`）。
   - 严格控制 UI 帧预算（120 Hz 下过渡不掉帧）与注释密度（`<= 5%`）。
   - 禁止手改生成代码（`lib/l10n/`、`*.freezed.dart`、`*.g.dart`）。

## 当前改造全景进度

| 阶段 | 模块 | 状态 | 规范文档 |
| --- | --- | --- | --- |
| D1 | `lib/ui/tj/` Quiet 基础组件库 | 已完成并合入 | `.agents/tianji-design.md` |
| D2 | 业务主导航 + 账号页（`AccountView`）+ 活动页（`ActivityView`） | 已完成并合入 | — |
| D3 | 线路页（`BusinessLinesPage`，含住宅节点合入） | 已完成并合入 | — |
| D4 | 设置页（`business_settings_part.dart` 四分组 + 语言弹窗） | 已完成并合入 | — |
| P1 | 主题配色与对比度统一（`ThemeView` / `BusinessAppearance`） | 已完成并合入 | — |
| **Q1** | **首页（`BusinessDashboardView` 及子卡片/弹层）** | **已完成（`cd38f7ed`, `21c8a3d7`）** | [`01-dashboard.md`](./01-dashboard.md) |
| **Q2** | **Onboarding 首次导入/连接/失败恢复** | **已完成（`b109cbe9`）** | [`02-onboarding-and-secondary-views.md`](./02-onboarding-and-secondary-views.md) |
| **Q3** | **高频二级页（订阅管理与导入、网络诊断、关于、强制更新）** | **已完成（`f61633df`, `e701d8cf`）** | [`02-onboarding-and-secondary-views.md`](./02-onboarding-and-secondary-views.md) |
| **Q4** | **设置深层子页、错误/扫码入口与导航壳 Quiet 统一** | **已完成（`0620fa5d`, `4d99420e`）** | [`03-settings-subviews-and-navigation.md`](./03-settings-subviews-and-navigation.md) |
| **Q5** | **在线更新弹窗、下载/就绪状态卡、胶囊与入口同步重构** | **已完成（`fe17ca29`, `47e3bf66`, `ad6ac436`）** | [`04-online-update.md`](./04-online-update.md) |
| **Q6** | **高阶配置/编辑子页 Quiet 收尾及旧 Business 控件物理退场** | **已完成（`a1a47be8`, `0f4e1fdd`, `dc4028b5`）** | [`05-expert-editors-cleanup.md`](./05-expert-editors-cleanup.md) |
| **Q7** | **强隐私防泄漏保护（DNS/WebRTC STUN/QUIC/DoT/IPv6 防送中）** | **进行中** | [`06-privacy-anti-leak.md`](./06-privacy-anti-leak.md) |

## 如何派单给模型 / OpenCode 执行

每个阶段按「**小步拆分 → 严格验收**」推进，不要在单次运行里同时重写多个不相关页面：

1. 阅读对应规范文档（如 `01-dashboard.md`）以及目标源码与现有测试。
2. 允许重构交互、删减冗余卡片装饰与重按钮，但**必须保住文档中列出的全部业务状态逻辑与布局静止不变量**。
3. 每个子阶段完成后，必须在目标 worktree 跑通以下验证门禁才算完成：
   - `git diff --name-only --diff-filter=ACM '*.dart' | xargs -r dart format --output=none --set-exit-if-changed`
   - `for f in $(git diff --name-only --diff-filter=ACM 'lib/*.dart'); do bash tool/hooks/comment_density.sh "$f"; done`
   - `flutter analyze --no-fatal-infos`（0 error，0 warning）
   - `flutter test test/lint/`
   - 对应功能测试集与 `flutter test test/widgets/views_smoke_test.dart`
