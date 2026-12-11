# 个性化（外观与布局偏好）总表

客户能调的所有「长什么样、怎么排」的设置都列在这里，不含网络类设置。改动或新增任何个性化项之前先读这份；改完同步更新本表，
否则下一个人又得重新翻代码。路径相对仓库根目录，中文名取自 `arb/intl_zh_CN.arb`。

> 状态基准：`persona` 分支（2026-12-11），包含「外观与个性化」改版。改动任何客户可调的外观或布局项后同步更新本表。

> 外观页的定稿设计与验收标准在 `design/appearance/`（运营方要求 100% 高保真还原），改页面前先读那里的 README。

## 入口与渲染链路

- **业务外观页**：设置 › 通用 › 外观与个性化（手机端设置分类页单独一行；桌面端位于通用页首项）
  → `ThemeView(business: true)` → `_BusinessThemeContent`（`lib/views/theme.dart`）。页面顺序：简洁实时预览、主题套装/我的主题/自定义、外观模式（含日出日落与纯黑）、安卓桌面图标、文字大小、桌面紧凑侧栏。强调色、背景和遮罩只在自定义面板中。
- 已保存主题最多 3 个，保存强调色、背景、背景遮罩档位；自定义图片复制到 `homeDir/theme-backgrounds/<id>.jpg`。
  右键或长按主题卡可重命名、删除。云备份保留主题色和预设背景名，自定义背景降级为纯色，不含图片文件或本机 ID。
- `ThemeView()` 不带 `business` 是上游 FlClash 页面（经 `lib/views/tools.dart` 进入），不是客户路径，只作参考，不要往里加客户功能。
- **主题生成**：`application.dart` 把 `themeMode`、`textScale`、`liquidGlass` 交给 `PrismApp`；
  `watchAppTheme`（`lib/manager/theme_manager.dart`）用 `fontFamily` 与配色生成 `ThemeData`；
  配色由 `genColorScheme`（`lib/providers/state/theme.dart`）按 `primaryColor`（或系统强调色）、`colorStyle`、`pureBlack` 生成，
  `vivid` 风格套用天机自己的中性色。
- **背景**：`AppBackground`（`lib/ui/app_background.dart`）画背景并叠页面色遮罩；品牌暗背景使用 0.64、亮背景使用 0.86，
  自定义图使用用户选定的三档遮罩。预设由 `ThemeManager` 里的 `AppBackgroundScope` 下发；有图背景时首页变透明。
- **品牌标志**：矢量母版 `assets_source/images/icon/tianjiyun-mark-v2.svg`（渐变 #2BD4FF→#1F5BFF）。所有应用、托盘、通知、
  APP 内 logo（含 Linux 托盘）由 `tool/generate_brand_icons.py` 生成（macOS 带白色圆角底板）。
- **启动画面**（只在手机端显示，桌面端没有启动画面）：背景是 `assets_source/images/splash/*.svg`，中间叠运营方提供的 3D 标志
  `assets_source/images/icon/蓝色光泽无限云标志.png`，由 `tool/generate_splash.sh` 合成；安卓 12+ 系统启动 logo 也用这张 3D 图。
  小尺寸位置一律用扁平标志，3D 图缩小会糊。不要手改生成出的图片，改源文件或脚本后重新生成。

## 设置清单

「备份」= 是否随云备份（`lib/core/backup/cloud_backup.dart` 的 `buildCloudBackupData`）往返。

### 主题与颜色（`ThemeProps`，`lib/models/config.dart`）

| 字段 | 默认 | 可选值 | 平台 | 客户入口 | 备份 |
|---|---|---|---|---|---|
| `themeMode` | light | 跟随系统 / 浅色 / 深色 | 全部 | 外观模式 | ✔ |
| `followSunriseSunset` | false | 按本地时间 06:00/18:00 切换浅深色 | 全部 | 外观模式 › 日出日落 | ✔ |
| `primaryColor` | 天机蓝 0xFF0A55F5 | 8 个主题精选色 +「更多」自定义颜色 | 全部 | 自定义面板 › 强调色 | ✔ |
| `primaryColors` | 8 个 iOS 色 | 自定义色会追加进来 | 全部 | 只能间接追加，编辑删除仅上游页 | ✔ |
| `colorStyle` | vivid | 鲜明 / 氛围 / 柔和 / 单色 | 全部 | 主题套装内部设置 | ✔ |
| `followSystemAccent` | false | 开关 | 仅 macOS | 不再提供客户入口 | ✔ |
| `pureBlack` | false | 开关，仅深色生效 | 全部 | 纯黑模式 | ✔ |

内置套装定义集中在 `lib/views/theme_presets.dart`：默认（天机蓝、纯色、无玻璃）、深夜（蓝色、星轨、极致玻璃）、极光（青绿、极光、标准玻璃）、极简（蓝色、纯色、柔和配色、无玻璃）、暖金（金色、暖金背景、标准玻璃）。选择套装不改变浅/深/跟随系统模式；后续手动更改套装项会显示「自定义」。桌面玻璃选项只在桌面套装应用。

注意：业务强调色选择器总写非空颜色，所以安卓、Windows、Linux 的「跟随系统动态色」（`primaryColor = null`）客户进不去。

### 背景与质感（`ThemeProps`）

| 字段 | 默认 | 可选值 | 平台 | 客户入口 | 备份 |
|---|---|---|---|---|---|
| `background` | solid | 纯色、星轨、晨雾、极光、暖金、光晕、暮色、自定义（`assets/images/backgrounds/`） | 全部 | 自定义面板 › 背景缩略图 | ✔ |
| `customBackgroundOverlay` | 1 | 较浅 / 标准 / 较深 | 全部，仅自定义背景 | 自定义面板 › 背景遮罩 | ✔ |
| `customBackgroundId` | null | 保存主题图片 ID | 全部 | 随已保存主题应用 | 不备份 ID |
| `savedThemes` | 空 | 最多 3 个 `SavedThemeProps` | 全部 | 外观页主题套装区 | ✔（图片降级纯色） |
| `liquidGlass` | none | 无 / 标准 / 极致 | 桌面有效 | 主题套装内部设置 | ✔ |
| `sidebarBlur` | false | 开关 | Windows（macOS 强制开） | 随主题套装设置 | ✔ |

### 字体与文字

| 字段 | 默认 | 可选值 | 平台 | 客户入口 | 备份 |
|---|---|---|---|---|---|
| `ThemeProps.fontFamily` | 默认 | 系统已安装字体（`lib/common/system_fonts.dart`） | 全部 | 不再提供客户入口，升级时重置 | ✔ |
| `ThemeProps.textScale` | 不启用 1.0 | 业务页：标准 1.0 / 大 1.1 / 超大 1.2 | 全部 | 文本缩放；选过后回不到「跟随系统」 | ✔ |
| `AppSettingProps.locale` | 跟随系统 | 7 种语言 | 全部 | 设置 › 语言 | ✔ |
| `editorFontSize` / `editorLineWrap` | 16 / false | 16 / 18 / 20 | 全部 | 只在编辑器页内 | ✔ |

### 导航与布局（`AppSettingProps`）

| 字段 | 默认 | 说明 | 客户入口 | 备份 |
|---|---|---|---|---|
| `floatingNavigationBar` | true | 只在手机布局生效 | 不再提供客户入口，升级时恢复默认 | ✔ |
| `tabAnimation` | fade | 滑动 / 淡入；只在非 macOS 的手机布局有效果 | 不再提供客户入口，升级时恢复默认 | ✔ |
| `sidebarExpanded` | true | 桌面；界面上是反向的「紧凑侧栏」 | 外观页 › 紧凑侧栏 | ✔ |

### 首页

| 字段 | 默认 | 说明 | 客户入口 | 备份 |
|---|---|---|---|---|
| `AppSettingProps.businessDashboardCards` | 桌面：快捷线路、网络接管；安卓：快捷线路、本月已用 | 10 种卡片（`lib/views/dashboard/business_widget_registry.dart`）；安卓不能加网络接管；状态卡与出站模式固定在顶部 | 设置 › 首页卡片 | ✔ |
| `AppSettingProps.hideIp` | false | 隐藏出口 IP | 当前线路卡 › IP 质量面板 | ✔ |

### 线路页（`ProxiesStyleProps`，整组都不进云备份）

| 字段 | 默认 | 说明 | 客户入口 |
|---|---|---|---|
| `cardType` | standard | 宽松 / 标准 / 紧凑（行高 72/64/46） | 线路页 › 更多 › 显示布局 |
| `businessLineColumns` | 0 自动 | 单 / 双 / 三列（手机最多 2，桌面最多 3） | 线路页 › 显示布局 |
| `sortType`（JSON 键 `lineSortType`） | delay | 业务页只在 延迟 / 默认 间切换 | 线路页右上「排序」 |
| `iconStyle` | filled | **业务线路页不读它**，只有上游 `lib/views/proxies/list.dart` 读 | 仅上游线路页 |
| `hideTimeoutProxies` | false | 仍会过滤业务线路列表 | 未暴露 |
| `AppSettingProps.businessLineGroupOrder`（这项进备份） | 空 | 分组顺序 | 线路页 › 更多 › 调整分组顺序 |

### 图标

- 图标集存在 Drift `IconSets` 表（`lib/database/icons.dart`），经 `iconSetsProvider` 读取；入口：设置 › 高级 › 图标 → `IconSetsView`。不进云备份。
- 安卓桌面图标由 Android `PackageManager` 组件状态决定，外观页用 `App` 平台通道读写；不写入设置或云备份。桌面端没有可选图标。
- UA 不是个性化：2026-12-11 起锁死，后端靠它选订阅格式、统计版本（见 git 记录 `feat(settings): keep the User-Agent fixed`）。

### 托盘与窗口

| 字段 | 默认 | 平台 | 客户入口 | 备份 |
|---|---|---|---|---|
| `showTrayTitle` | true | 仅 macOS（菜单栏显示网速） | 托盘 › 偏好 › 网速统计 | ✔ |
| `monochromeTrayIcon` | true | 仅 macOS 有效 | 托盘 › 偏好 › 单色图标 | ✔ |
| `minimizeOnExit` / `silentLaunch` | true / false | 桌面 | 设置 › 启动 | ✔ |
| `WindowProps`（窗口位置大小） | 1280×880 | 桌面，自动记录 | 无 | ✘ |
| `hotKeyActions` | 5 个默认（Windows 为空） | 桌面 | 设置 › 通用 › 快捷键管理 | ✘ |

## 模型里有、客户进不去

- `ProxiesStyleProps.type`、`layout`：只在上游线路菜单。
- `ProxiesStyleProps.businessProxiesView`：没有任何地方读取，属于死字段。
- `hideTimeoutProxies`、按名称排序、强调色色板编辑、动态系统色（非 macOS）、文本缩放「跟随系统」与自定义值：只在上游页面。
- `AppSettingProps.dashboardWidgets`：上游首页编辑器用的，业务首页用 `businessDashboardCards`。

## 云备份边界

往返：全部 `AppSettingProps`、主题设置、已保存主题、网络与规则设置、选中线路等偏好。外观版本 11 升级会将已移除的字体、玻璃/模糊、配色风格、底栏、页签动画和线路卡片密度恢复默认，同时保留深浅模式、强调色、背景、纯黑和文本缩放。
不往返：`ProxiesStyleProps`（线路密度、列数、排序）、`WindowProps`、`hotKeyActions`、图标集。
自定义背景图片不上传；当前背景或已保存主题引用自定义图片时，云备份降级为纯色，并移除本机图片 ID。新增个性化项时要明确它该不该随备份走；存本机文件路径的项只能备份预设名，不能备份路径或文件。

## 平台差异速查

- 只在 macOS：跟随系统强调色、菜单栏网速、单色托盘图标、侧栏模糊强制开。
- 只在 Windows：背景模糊开关。
- 只在桌面：紧凑侧栏、关闭时最小化、静默启动、快捷键、窗口记忆。
- 只在手机布局：悬浮底栏、选项卡动画（且非 macOS）。
- 可选桌面图标只做安卓（`activity-alias`）；macOS 只能运行时改程序坞、Windows 改不了快捷方式，运营方定为桌面不做。
