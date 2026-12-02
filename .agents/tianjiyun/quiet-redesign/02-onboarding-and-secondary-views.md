# Q2 & Q3：Onboarding 与高频二级页 Quiet 改造设计规范

> 目标：在 Q1 首页完成后，将「新用户首次引导」与「从首页 / 账号 / 设置点进去的高频子页面」全部统一为 Tianji Quiet 组件体系，消灭新老视觉切换感，并为最终清理历史 `BusinessSettingsCard` 等旧组件创造条件。

---

## 一、Q2：Onboarding 首次引导页（`lib/views/onboarding/onboarding.dart`）

保留现有状态机 `lib/providers/onboarding.dart`（`welcome` → `confirm` → `importing` → `imported` → `failed` → `connecting` → `connected` → `done`）及 [`.agents/tianjiyun/onboarding.md`](../tianjiyun/onboarding.md) 的全部功能约束（**仅点击按钮时才读剪贴板**、`total == 0` / `expire == 0` 字段显隐逻辑、安卓授权说明弹层等），重构界面层：

1. **整体骨架**：
   - 居中单栏限宽容器（手机全宽留 `TjSpace.pageGutter(context)`；桌面最大宽 `520 dp` 居中，配顶部静默品牌标识或 `TjPageHeader`）。
   - **唯一主按钮原则**：每一步只放 1 个 `TjButton.primary`，次要动作使用 `TjButton.secondary` 或 `TjButton.plain`。
   - **废除旧实现**：移除 `_BusinessFailureButton`、手写带边框卡与 `BusinessText`，统一用 `TjButton`、`TjSection`、`TjRow`、`TjStat`、`TjNotice`。
2. **各阶段 UI 结构**：
   - **Welcome 欢迎页**：`BusinessBrandMark(size: 56)` + `TjText.title1` 标题 + 一行 `footnote` 说明 → 主按钮 `TjButton.primary`「从剪贴板粘贴订阅链接」 + 次按钮 `TjButton.secondary`「扫描面板二维码」（仅支持扫码平台） → `TjText.footnote` 隐私提示 + `TjButton.plain`「打开用户面板复制 ›」。
   - **Confirm 确认导入**：`TjSection` 包裹可选择/复制的明文 URL + 提示语 → 底部双按钮 `TjButton.secondary`「取消」+ `TjButton.primary`「导入」。
   - **Importing / Connecting 进行中**：`TjSection` 内居中 `ActivityIndicator` + `TjText.title2` 状态标题 + `TjText.footnote` 说明，容器尺寸固定不闪烁跳动。
   - **Imported / Connected 已导入/已连接**：顶部状态横幅（成功为 `TjChip(tone: ok)`，连通失败/未确认用 `TjNotice` 给「重试」/「继续使用」出口）；套餐卡使用 `TjSection` + 双列 `TjStat`（剩余流量 / 到期时间，值为 0 则不显示该项，全为 0 不显示整张卡）+ `6 dp` 进度条；主按钮 `TjButton.primary`（「连接」或「完成」）+ `TjButton.plain`（「暂不连接」）。
   - **Android VPN 授权弹层**：直接用 `showTjSheet` 承载（标题 + 正文 + `secondary: 暂不连接` + `primary: 继续`）。
   - **Failed 失败页**：`TjNotice(tone: danger)` 展示归类原因与解决建议，下方主按钮重试 + 次按钮返回粘贴/扫码。

---

## 二、Q3：高频二级页与导航壳 Quiet 化

按用户从「账号 / 首页 / 设置」触达频率排序，分批推进：

### 1. 订阅管理 & 添加订阅（`lib/views/profiles/profiles.dart` & `add.dart`）
- **列表页 `ProfilesView`**：在 Business 模式或统一视图下升级为 `TjPageHeader`（右侧 1 个添加图标动作）+ `TjSection`（每个订阅使用 `TjRow`，当前选中带勾选/状态 `TjChip` 和单行剩余天数/更新时间，操作菜单用 `showTjSheet` 提供更新/编辑/复制链接/删除，其中删除用 `destructive: true`）。
- **添加/导入弹层 `showBusinessProfileAddDialog` (`add.dart`)**：改为 `showTjSheet` 或 Quiet `Dialog`，输入框统一 `TjRadius.field` (`12 dp`)、`SurfaceLevel.inset`，底部 `secondary: 取消` + `primary: 确定`。

### 2. 网络诊断（`lib/views/diagnostics.dart`）
- 顶部 `TjPageHeader(title: l10n.diagnosticsTitle)`（子页自动带返回按钮），去掉重复的页面标题和多个重按钮。
- 状态总览使用 `TjNotice`（全部正常 / 发现阻塞问题 / 正在诊断），整页唯一主按钮 `TjButton.primary`（「重新诊断」，`busy` 状态保持宽度）。
- 诊断条目分组放入 `TjSection`，每条使用 `TjRow`（左侧 `AppGlyphs` + 右侧 `TjChip` 显示结果/耗时）；可展开详细排查建议时不破坏同一卡内对齐。

### 3. 关于 & 外观 & 常规配置子页（`about.dart`, `theme.dart`, `general.dart`, `remote_update_required.dart`）
- **关于页 [about.dart](../../../lib/views/about.dart)**：`business == true` 时使用 `TjPageHeader` + 品牌头区 + `TjSection`/`TjRow` 承载版本号、检查更新、日志与声明入口，取消与 `AccountView` 重复的外链堆叠。
- **外观页 [theme.dart](../../../lib/views/theme.dart)**：补齐遗留分割线（将第 212、227、232、278、313 行附近及任意残余 `outlineVariant` 分割线全部改为 `Divider.colorOf(context)`），统一用 `TjSection` + `TjRow`。
- **子配置页**（`GeneralView`、`OnDemandView`、`BusinessMobileDnsResourcesView`）：使用 `TjPageHeader` + `TjSection` + `TjRow.toggle`/`TjRow.nav` 替代 `BusinessSettingsCard`。
- **强制更新门禁页 [remote_update_required.dart](../../../lib/views/remote/remote_update_required.dart)**：使用 `TjEmpty` / `TjNotice` + 单一 `TjButton.primary`「立即更新」。

### 4. 全局导航壳（`lib/widgets/business_navigation.dart`）
- 检查桌面侧边栏 `BusinessNavigationSidebar` 与手机底栏 `BusinessNavigationDock` 的选中圆角（对齐 superellipse）、品牌色强调、字号与 `TjText.caption`/`footnote` 对齐；确认侧栏与内容区之间无需多余边框分割线（沿用 `.agents/surfaces.md` 对窗口外壳与侧栏的例外或规范）。

### 5. 旧组件退场检查
当 Q1~Q3 完成后，使用 `rg` 盘点以下旧符号剩余引用：
- `BusinessSettingsCard`
- `BusinessPrimaryButton` / `BusinessSecondaryButton`
- `BusinessText` / `BusinessRadius` / `DashboardCard`（Business 专属分支）

仅确认无 Business 用户界面引用且保留/隔离好 `developerMode` 兼容路径后，再决定清理或标明仅限开发者调试页使用。
