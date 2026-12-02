# Q1：首页（`BusinessDashboardView`）Quiet 改造设计规范

> 目标：消除打开 App 第一屏与「线路 / 账号 / 活动 / 设置」之间的视觉与交互断层，把首页彻底纳入 Tianji Quiet 体系（一屏一事、布局绝对静止、表面层级清晰、状态只说一次），同时完整保留经过验证的连通探测、几何静止动画与核心业务功能。

## 一、现状问题盘点

当前 [lib/views/dashboard/business.dart](../../../lib/views/dashboard/business.dart) 与 `lib/views/dashboard/widgets/` 存在以下明显问题：

1. **视觉体系混杂**：
   - 使用旧版 `DashboardCard` / `BusinessPalette`（`18 dp` 圆角、`BusinessRadius.heroDesktop` / `dataDesktop` / `metricMobile`、`BusinessText.pageTitle` `22 dp`），与已改造页面（`TjRadius.card` `20 dp`、`TjText.title1` `26 dp`、`TjSpace.pageGutter`）割裂。
   - 分割线、横幅仍散落使用 `outlineVariant` 与描边边框（如 `_controlDivider`、`BusinessOutboundModeWarning`、`_MobileExpiryNotice`、`_ResidentialExitSheet` 提示框）。
2. **一屏多主按钮，视觉重心分散**：
   - Hero 中已经有核心连接圆形开关（`_StartToggle`），但下方的 `ProfilesCard` 又放 `BusinessPrimaryButton`（续费）+ `BusinessSecondaryButton`（详情），`BusinessLineCard` / `ResidentialExitCard` 里又放 `FilledButton` / `BusinessPrimaryButton`。单屏出现多个实心品牌色主按钮，削弱「一键连接」主任务。
3. **移动端提示重复且隐藏层未隔离交互**：
   - `CurrentOutboundCard` 在 `showBusinessSelection` 为真时，只给 3 列指标做了 `AnimatedOpacity(opacity: 0)`，缺少 `IgnorePointer` + `ExcludeSemantics` + `ExcludeFocus`，读屏或键盘焦点仍可能落入已隐藏的文本；左对齐的 `SelectionNotice` 嵌在居中 Hero 里也不协调。
   - 移动端顶部 `_MobileNotice` 与正文 `_MobileExpiryNotice` 同时提醒续费/天数，违背「每个状态只说一次」。
4. **弹层风格不统一**：
   - `_DefaultLineSheet`（使用旧 `SelectionSheet`）和 `_ResidentialExitSheet`（手写 `Scaffold` + `outlineVariant` 边框提示框 + 双重按钮）未统一到 `showTjSheet` + `TjSection` + `TjRow.check`。

---

## 二、改造后首页总体信息架构

### 1. 桌面端（`>= 640 dp`，Standard `>= 1040 dp` / Compact `640..1039 dp`）

从上到下严格遵循统一栅格与 Quiet 间距（`maxWidth: 1284 * scale`，左右留白优先对齐 `TjSpace.pageGutter(context)` 或与 `TjPageHeader` 同轴；卡片间距 `TjSpace.sm` 或保持 `14 dp`，圆角统一 `TjRadius.card` `20 dp`，**无卡片描边、无阴影**）：

1. **页头（Desktop Header）**：
   - **标题**：`TjPageHeader` 对齐高度与字号规范（正常为 `dashboard`；`_editing` 编辑态为 `editDashboard` + 返回/完成/重置按钮，并保持 `MacOSWindowDragArea` 可拖拽）。
   - **右侧状态区**：保留 `DesktopBarStatus`（`Key('desktop-bar-status-pill')` 不可丢失）+ `UpdateStatusButton` + 编辑入口图标按钮（`appLocalizations.editDashboard` tooltip 不可丢失）。
   - **`DesktopBarStatus` Quiet 化**：外观对齐 `TjChip`（高度、圆角 `AppShape.full`、6dp 状态圆点、`SurfaceLevel.block` / 语义 12% 透明底、tabular 数字与稳定最大宽度计算逻辑保留，防止文本切换抖动）。
2. **顶部状态通告槽（不推动下方 Hero 几何位置，只在出现时稳定展示）**：
   - `RemoteNoticeBanner` / `BusinessExitWarningBanner` / `UpdateStatusSlot`：视觉样式迁移到 Quiet `TjNotice`（10% 语义底、无描边、`TjRadius.card`、`20 dp` 图标、小号 `TjButton.secondary` 动作）。
   - ⚠️ **布局不动红线**：保留现有 `AnimatedSize` 或固定高度槽位机制，确保 `dashboard sections keep their rects as live state changes`、`hero card rect fixed`、`start button keeps its rect` 等测试通过。
3. **主 Hero 区（`CurrentOutboundCard`）**：
   - **保留灵魂**：保留 `_StartToggle` + `OrbitPainter` 动态连接环与按压脉冲，以及完整状态机（未连接、连接中、已连接、暂停 `suspended`、重启恢复中 `coreConnected == false`）。
   - **Quiet 化调整**：
     - 外容器统一使用 `SurfaceLevel.card` + `TjRadius.card` (`20 dp`)，无阴影，除非明确需求（如可访问性边框动画需保留既有语义或微弱轮廓兼容 `business_appearance_test.dart` 与 `current_outbound_test.dart`）。
     - 出口地址（`_BusinessIp` / IP 遮罩切换）、地区与网络标签（`_BusinessChips` 改为 `TjChip` 风格：地区、住宅/机房、IP 质量三叶草、ASN/组织名）、延迟与上下行速率列使用 `TjText.number` 固定列宽对齐。
4. **场景切换条（`SceneBar` / `_OutboundModeFallback`）**：
   - 卡片表面升级为 `SurfaceLevel.card` + `TjRadius.card`，无描边；内部 `BusinessSegmented` 保持 `SurfaceLevel.block` 底、`inset` 滑块；
   - 保留单行固定高度说明文字（日常/AI/追剧说明或未确认提示），高度不随状态跳变；当场景不可用时展示 `SceneUnavailableCard`（Quiet 提示风格）及桌面模式兜底卡。
5. **默认三联/双联摘要卡区（`BusinessLineCard` / `ResidentialExitCard` + `TrafficSavingsCard` + `ProfilesCard`）**：
   - 统一使用 `SurfaceLevel.card` + `TjRadius.card` (`20 dp`) + 内部 16~20 dp 内边距；**去掉卡片内实心 `BusinessPrimaryButton` / `FilledButton`**！
   - **线路卡（`BusinessLineCard` / `ResidentialExitCard`）**：
     - 顶部标题 + 状态 `TjChip`（如住宅锁定中、切换中、异常）；
     - 主题区域显示当前默认线路/节点名或已选住宅出口（含 34dp 地区徽章 + `TjChip`）；
     - 底部动作降级为轻量的 `TjButton.secondary(size: TjButtonSize.small)`（如「更换线路」「使用订阅策略」「重试」），**不抢占 Hero 连接开关的主视觉**。
   - **流量卡（`TrafficSavingsCard`）**：
     - 标题 + 本月总量（`TjText.number`），三色占比条（`AppShape.full`，主色/成功色/`block` 底），三行清晰图例 + `businessTrafficScope` 说明。
   - **订阅卡（`ProfilesCard`）**：
     - 标题 + 当前配置名称；主数字使用 `TjStat` / `TjText.title1`+`number` 展示剩余天数（<=7 天使用警告色），副行展示到期日期与已用/总流量，配 `6 dp` 进度条（`SurfaceLevel.inset` 底）；
     - 底部动作收口为 **左 `TjButton.plain(small)`「详情」+ 右 `TjButton.secondary(small)`「续费」**（去除卡片内的实心主按钮，或整卡轻触进详情 + 单一轻量操作）。
6. **桌面底部单条控制栏（`_ControlBar`）**：
   - 单张 `SurfaceLevel.card`、`TjRadius.card` 卡片容纳：系统代理 / TUN（或 VPN）开关块 + AI 服务可用性状态条（`BusinessAIStatusStrip`，使用 `TjChip` 风格胶囊并保留 `ValueKey('ai-status-pill-<id>')`）+ 「网络诊断」`TjButton.secondary(size: TjButtonSize.small)`；
   - 竖向分隔线 `_controlDivider` 从 `outlineVariant` 改为 `Divider.colorOf(context)`。

---

### 2. 移动端（`< 640 dp`）

移动端坚持「一屏轻量、单手可达、禁止文字拥挤」：

1. **页头**：左 `_MobileBrandTitle`（`BusinessBrandMark` + `brandName`），右最多 2 个轻量操作（合并状态/更新提示入口 `UpdateStatusButton` + 简洁胶囊或直接由下方/账号页承担到期提示——注意：若保留 `_MobileNotice`，去掉硬编码 `outlineVariant` 描边，改用 `TjChip` 语义色调；若正文已显示 `_MobileExpiryNotice` 到期条，不在胶囊和正文同时用两种强警告样式打架）。
2. **Hero（`CurrentOutboundCard` Mobile 模式）**：
   - 上：居中的圆形连接按钮 + 状态文本 + 出口 IP / 标签 / 3 列指标（延迟、下载、上传，统一使用 `TjStat` 风格与 tabular 数字）。
   - **修复隐藏态交互Bug**：当 `metricsHidden` 为 `true`（`showBusinessSelection` 展示切换提示时），必须用 `IgnorePointer` + `ExcludeSemantics` + `ExcludeFocus` 包裹隐藏的 3 列指标，确保焦点、点击与屏幕阅读器只感知当前前景显示的 `SelectionNotice`；`SelectionNotice` 改用轻量 Quiet 横条并适配居中视觉重心。
   - **几何不变红线**：`mobile hero keeps the start button and height fixed`、`mobile hero height ignores the selection notice` 必须 100% 通过。
3. **场景条（`SceneBar` Mobile）**：全宽 `BusinessSegmented<SceneKind>` + 固定 1 行提示槽位（不推挤下方内容）。
4. **快捷线路（`QuickLines`）**：
   - 标题行「常用线路」+ 右侧 `TjButton.plain(small)` 或轻触「全部线路 ›」（跳转 `PageLabel.proxies`）；
   - 每张快捷线路卡采用 `SurfaceLevel.card` / 选中时 `primary 8%` 底（**无描边或仅品牌轻描边贴合 Quiet `TjLineRow` 语义**）、`TjRadius.highlight` (`14 dp`) 或 `TjRadius.card` (`20 dp`)、34dp 地区块、`6 dp` 状态圆点 + `ms` 延迟。
5. **移动端摘要双卡 + 接管开关**：
   - 有套餐指标时：`MobileUsageCard`（使用 `TjStat` + 进度条）与 `BusinessAIStatusCard` 并排等高；无套餐指标时：`TrafficSavingsCard` + `ProfilesCard` 并排；宽于 `350 dp` 两列、窄于 `350 dp` 纵列，全部统一为 `SurfaceLevel.card` + `TjRadius.card` (`20 dp`)；
   - 底部 `_TakeoverRow` 改为一组 `TjSection` 内的 `TjRow.toggle`（系统代理 / TUN / VPN），彻底告别旧 `DashboardSwitchRow` 各自独立厚重小圆角卡片，视觉瞬间干净利落。

---

## 三、交互与弹层统一（必改项）

1. **默认线路选择 `_DefaultLineSheet`**（点击 `BusinessLineCard` 的「选择线路」打开）：
   - 将旧 `SelectionSheet` 替换为 `showTjSheet` + `TjSection(first: true, gutter: 0)` + `TjRow.check`；
   - 每行支持长名称换行不截断（保留测试 `long node names wrap in the picker instead of being ellipsized` 契约！注意 `TjRow` 默认 `maxLines: 2`，若作为选项行可给 `title` 允许多行或专用支持换行的 Quiet 行）；
   - 应用中/失败直接在 `TjSheet` 内用 `TjNotice`（失败时高亮提示并保持弹窗开启可重试）+ `busy` 状态展示，防止连续双击提交（保留 `pending selection prevents double submission`）。
2. **住宅出口选择 `_ResidentialExitSheet`**（点击 `ResidentialExitCard` 的「选择/更换」打开）：
   - 将手写 `Scaffold` 弹层替换为 `showTjSheet`（传入 `secondary`「恢复订阅策略」+ `primary`「使用此出口」）；
   - 列表项使用 `TjSection` + 地区码 `TjChip` + `TjRow.check`（保留分类/标签与禁用状态展示）；
   - 底部说明盒从 `outlineVariant` 边框改为 `TjNotice`（neutral/info 层次，`TjRadius.card`）。

---

## 四、必须保留的业务契约与测试门禁

实施修改时**严禁破坏**以下行为与测试（改动组件样式时如需同步更新测试里的颜色/圆角/Finder，**只能调整纯样式断言，不可削弱状态/交互/几何不变量测试**）：

1. **核心状态与探测**：
   - `outboundIpProbeProvider` 对 `routedOutbound` 的监听（`watch` / `unwatch` / `refresh`）、`ipQualityProvider` 刷新失效重查、`selectionCheckProvider` / `selectionVerdict` 一致性判定、`isVerifiedOutbound` 与 `DesktopBarStatus` 状态机。
   - `BusinessExitWarningBanner` 触发与重试/授权/打开诊断行为；`RemoteNoticeBanner`、`UpdateStatusSlot`。
   - 自定义卡片布局编辑模式 `_editing` 与 `businessDashboardCards` 持久化（新增、移除、拖拽排序、重置）。
2. **几何静止测试（绝对红线）**：
   - `test/views/dashboard/business_layout_test.dart`：`dashboard sections keep their rects as live state changes`、`desktop status capsule keeps its rect in English and Russian`
   - `test/views/dashboard/current_outbound_test.dart`：`live dashboard values keep the hero card rect fixed`、`mobile hero keeps the start button and height fixed`、`mobile hero height ignores the selection notice`、`desktop start button keeps its rect from idle to connected`
3. **本阶段验收命令（须全绿）**：
   ```bash
   flutter analyze --no-fatal-infos
   flutter test test/lint/ test/ui/tj/ \
     test/views/dashboard/business_layout_test.dart \
     test/views/dashboard/business_test.dart \
     test/views/dashboard/current_outbound_test.dart \
     test/views/dashboard/quick_lines_test.dart \
     test/views/dashboard/scene_bar_test.dart \
     test/views/dashboard/traffic_savings_test.dart \
     test/views/dashboard/service_status_test.dart \
     test/views/dashboard/business_appearance_test.dart \
     test/views/dashboard/light_surface_test.dart \
     test/widgets/views_smoke_test.dart
   ```

---

## 五、推荐拆分执行顺序（避免单次改动面过大）

1. **Q1-A（外观与基础容器对齐 + 修复 Mobile SelectionNotice 焦点问题）**：
   - 将 `BusinessDashboardView` 及 `widgets/` 中 Business 分支的卡片圆角、表面色（`SurfaceLevel.card`）、无描边规则、分割线（`Divider.colorOf(context)`）、`SelectionNotice` 隐藏焦点隔离、`BusinessOutboundModeWarning` / `_MobileExpiryNotice` / `BusinessExitWarningBanner` 对齐 `TjNotice` 视觉；统一跑完所有 dashboard 测试。
2. **Q1-B（卡片去重按钮 + 弹层 Quiet 化 + 移动端接管分组化）**：
   - 清理 `ProfilesCard`、`BusinessLineCard`、`ResidentialExitCard` 里的重实心按钮为 `TjButton.secondary` / `plain`；
   - `_DefaultLineSheet` 与 `_ResidentialExitSheet` 迁至 `showTjSheet` + `TjSection`；
   - 移动端 `_TakeoverRow` 收口进 `TjSection` + `TjRow.toggle`；
   - 更新/补充相关 widget 测试并通过全套验证。
