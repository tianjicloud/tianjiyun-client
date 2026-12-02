# Q5：在线更新发现、下载与安装体验 Tianji Quiet 重构规范

> 目标：全面替换目前基于普通 `AlertDialog` + `TextButton` 与旧版 `DashboardCard` / `FilledButton` 的在线更新 UI，打造安静、克制、状态连贯的一体化更新体验——从发现新版本、阅读结构化更新日志、后台非阻塞下载到校验就绪与一键重启安装，桌面与移动端均遵循 Tianji Quiet 语言，且用户在首页、账号页、关于页与设置页均可看到统一反馈。

## 一、现状痛点诊断

1. **发现新版本弹窗（`lib/providers/actions/common.dart` -> `checkUpdateResultHandle`）**：
   - 目前直接复用通用 `dialogs.showMessage`（Material `AlertDialog` + 原始 `TextButton`），版本号变更、`tag` 与更新日志混排在普通 `TextSpan` 中，缺少视觉主次与分组层次；
   - 取消下载确认与就绪安装提示也使用通用纯文本弹窗，按钮没有使用 `TjButton.primary` / `TjButton.secondary`。
2. **下载与就绪状态卡（`lib/views/dashboard/widgets/update_status.dart` -> `_UpdateStatusCard`）**：
   - 仍依赖旧版 `DashboardCard`、`DashboardCardHeader`、`DashboardChip`、`DashboardIconButton`、`DashboardText`；
   - `UpdateReady` 阶段仅有文字提示与卡片点击，缺少明确的 **`TjButton.primary(size: TjButtonSize.small)` 安装按钮** 与放弃/稍后次操作；
   - `LinearProgressIndicator` 直接裸露（直角 4 dp），未包在超椭圆（`ClipRSuperellipse`）与 Quiet 轨道底色（`SurfaceLevel.inset`）中。
3. **顶部/状态栏胶囊按钮（`UpdateStatusButton`）**：
   - 仍使用 Material `FilledButton.icon`，与工具栏及 Quiet 控件的按压表面不一致。
4. **账号与设置入口反馈断层**：
   - 在 `AccountView`（`_AboutSection`）或桌面「设置 -> 检查更新」（`business_settings_part.dart`）点检查更新并开始下载后，界面上看不到实时下载进度与「立即安装」入口，只能切回首页或关于页才能看见。

## 二、新交互与视觉设计方案

### 1. 发现新版本 Quiet Sheet / Modal（`lib/views/update/update_release_sheet.dart` 或同模块组件）

- **展示容器**：
  - 统一通过 `showTjSheet<bool>`（移动端）或 Quiet 超椭圆浮层对话框（桌面端使用 `TjRadius.sheetShape` / `SurfaceLevel.card` 约束宽 `min(460, width - 48)`）展示，亦可用统一封装的 `showUpdateReleaseModal(...)` 根据断点自适应，避免混用丑陋的 `AlertDialog`。
  - **严格保留现有测试约定**：支持取消/关闭返回 `false` 或 `null`，不阻碍测试中 `ModalRoute` 关闭断言。
- **头部信息**：
  - 主标题：`appLocalizations.discoverNewVersion`（`TjText.title2`）。
  - 版本对比胶囊行：左侧 `TjChip` 显示 `v{current} → v{target}`（或当前版本 + `TjChip.accent` 目标版本标签），数字使用等宽数字（`tabularFigures`）。
- **结构化更新日志（Changelog）**：
  - 若 `changelogGroups` 非空，按分组渲染结构化列表块（`SurfaceLevel.block` + `TjRadius.cardShape` 内嵌卡片，`maxHeight` 约束并支持内部滚动）：
    - 每组头部用紧凑标签/色块区分语义（如 `changelogBreaking` 用 `TjChipTone.warn`/`bad`，`changelogFeatures` 用 `accent`，`changelogFixes` 用 `ok`，其余中性）；
    - 每条条目保持单行或多行自然换行，保留原始可读前缀，不丢弃任何来自 `release` 的文本字段。
  - 若无分组 changelog，仅展示 `body` 摘要（去除冗长 Markdown 噪点，保留关键说明）或精简副标题。
- **底部操作栏**：
  - 右对齐 / 等比动作按钮：
    - 次操作：`TjButton.secondary`（`appLocalizations.later`）
    - 主操作：`TjButton.primary`（可执行应用内下载更新时为 `appLocalizations.update`，需跳转发布页时为 `appLocalizations.goDownload`）

### 2. 下载与安装就绪卡片（`lib/views/dashboard/widgets/update_status.dart` -> `_UpdateStatusCard`）

- **表面与形状**：
  - 移除 `DashboardCard`、`DashboardCardHeader`、`DashboardChip`、`DashboardIconButton`、`DashboardText` 依赖；
  - 使用 Quiet `SurfaceLevel.card.colorOf(scheme)` 搭配 `TjRadius.cardShape`，内部使用 `TjSpace.md` 内边距，`ValueKey('update-status-card')` 便于稳定定位。
- **两态等高稳定结构（零跳动）**：
  - 保留 `UpdateStatusSlot` 外层高度折叠动画，并且 **`UpdateDownloading` 与 `UpdateReady` 卡片外框高度完全一致**（通过固定或等高双槽主体保证 `cardRect` 切换零抖动）。
  - 头部一行：
    - 左侧状态图标（下载中用 `AppGlyphs.download` / accent，就绪用 `AppGlyphs.checkCircle` / `BusinessPalette.okForegroundFor`）+ 标题（`downloadingUpdate` / `updateReady`，`TjText.title3`）+ 版本 `TjChip(label: download.tag)`；
    - 右侧关闭/取消图标操作（下载中触发 `cancelUpdateDownload`，就绪触发 `discardUpdate`）。
  - 主体区：
    - **下载中（`UpdateDownloading`）**：
      - 上行：状态与流量进度文本（`_progressText`，使用 `TjText.caption` 等宽数字，如 `25% · 3.2 MB / 12.8 MB`）+ 右侧轻量 `TjButton.plain(size: TjButtonSize.small, label: cancel)`；
      - 下行：`ClipRSuperellipse(borderRadius: AppRadius.all(4))` 包裹 `LinearProgressIndicator(value: total > 0 ? received / total : null, minHeight: 6, backgroundColor: SurfaceLevel.inset.colorOf(scheme), valueColor: AlwaysStoppedAnimation(scheme.primary))`。
    - **校验就绪（`UpdateReady`）**：
      - 左侧：`appLocalizations.updateReadyTip`（`TjText.caption`，最多两行省略）；
      - 右侧：显式 **`TjButton.primary(size: TjButtonSize.small, label: appLocalizations.update)`**，点击触发确认安装弹窗（或直接安装确认 Sheet）。

### 3. 状态栏胶囊按钮（`UpdateStatusButton`）

- 移除 `FilledButton.icon`；
- 使用 `PressRegion(shape: AppShape.full)` + `Container`：
  - 下载中背景使用 `SurfaceLevel.block.colorOf(scheme)`、图标/文字使用 `scheme.onSurface`；
  - 就绪背景使用 `okForeground.withValues(alpha: 0.14)`、文字使用 `BusinessPalette.okForegroundFor(brightness)`；
  - 保留 `TextPainter` 预计算 `labelWidth` 与 `ValueKey` `AnimatedSwitcher` 逻辑，切换进度百分比到 `updateReady` 时胶囊宽度不抖动。

### 4. 更新动作弹窗与确认流程（`lib/providers/actions/common.dart`）

- **`checkUpdateResultHandle`**：
  - `data != null`：弹出新的 Quiet 更新详情面板（`showUpdateReleaseModal`），替换原纯文本 `dialogs.showMessage(...)`。
  - `data == null && isUser`：保持调用 `dialogs.showAlert(...)` 提示当前已是最新版（即 `appLocalizations.checkUpdateError`），不打断自动检查静默行为。
- **安装确认与停止下载确认**：
  - 点击卡片/按钮安装更新时，使用统一 Quiet 确认弹窗或 `dialogs.showMessage`（配合 `TjButton` 明确表达 `updateRestartTip` 与重启行为）。
  - 不改变 `_downloadUpdate`、`installUpdate`、`cancelUpdateDownload`、`discardUpdate` 的底层 SHA-256 校验、断点/临时文件清理与并发锁语义。

### 5. 账号页 & 设置页即时同步

- **`lib/views/account/account_view.dart`（`_AboutSection`）**：
  - 监听 `updateDownloadStateProvider`：当处于 `UpdateDownloading` 或 `UpdateReady` 时，在 `_AboutSection` 下方挂载 `UpdateStatusSlot(gap: TjSpace.sm)`，让用户在账号页检查更新后直接看到进度条与「安装」按钮。
- **`lib/views/settings/business_settings_part.dart`（版本与更新行）**：
  - 同理挂载 `UpdateStatusSlot(gap: TjSpace.sm)`（或就地显示实时状态与 `TjButton.primary(small)` 安装操作）。
- **`lib/views/about.dart`（Business 版本卡片）**：
  - 当 `download is UpdateReady` 时提供显式安装入口（或挂载 `UpdateStatusSlot`），不再让已下载就绪后点击只重复检查更新。

## 三、测试与验收门禁

1. `test/widgets/update_dialog_test.dart`：
   - 保持全部行为断言不降级：`autoCheckUpdate` 开关过滤、版本号与分组 changelog 文案完整渲染、校验失败告警弹窗、非阻塞下载状态更新、`cancel` 静默、关闭后无残余 `ModalRoute`；仅将旧按钮类型查找器同步为 `TjButton`。
2. `test/views/dashboard/update_status_test.dart`：
   - 保持 `UpdateDownloading` `LinearProgressIndicator(value: 0.25)` 断言、各屏幕宽度下 `UpdateStatusButton` 宽度稳定断言、以及 `UpdateDownloading` → `UpdateReady` 时更新卡片外框尺寸 `getRect` 完全一致的零抖动断言。
3. `test/views/account/account_view_test.dart`、`test/views/dashboard/business_layout_test.dart`、`test/widgets/views_smoke_test.dart`、`test/lint/` 全部通过。
4. `dart format --output=none --set-exit-if-changed lib test`、`comment_density.sh`、`flutter analyze --no-fatal-infos` 全部通过。
