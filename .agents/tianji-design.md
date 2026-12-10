# 天机 Quiet

天机 Quiet 是客户端重做后唯一的一套界面组件，位于 `lib/ui/tj/`，由 `tj.dart` 统一导出。页面只组合这里的组件，
不再各自拼卡片、按钮、提示或行。组件只负责形状、间距、层级与状态，不持有业务数据。

## 五条原则

1. **一屏一事。** 每页只有一个主任务和一个主按钮。次要动作降为次按钮、行尾值或收进菜单。
2. **零配置可用。** 普通客户不需要打开的选项收进「高级」。首屏不出现需要理解协议、规则或内核才能做的选择。
3. **状态诚实。** 每个异常只出现一次，并带一个出路。连接失败、订阅过期、权限缺失各说一次，旁边给出重试、
   续费或授权的入口；同一件事不在页头、卡片和弹窗里重复三遍。
4. **布局不动。** 状态变化只改颜色、文字和显隐，不改变行高、列宽和兄弟节点的位置。加警告、切换选中、开始测速
   都不许把下面的内容推走。
5. **一套组件。** 新页面只用 `lib/ui/tj/` 的组件。缺什么就在组件库补齐并写测试，不在页面里另起一套。

## 令牌

所有令牌在 `lib/ui/tj/tokens.dart`。页面不写裸数字、不写十六进制颜色。

### 间距 `TjSpace`

| 名称 | 值（dp） | 用途 |
| --- | --- | --- |
| `xxs` | 4 | 图标与文字、圆点与数字 |
| `xs` | 8 | 标题与卡片、页脚与卡片、按钮之间 |
| `sm` | 12 | 行内图标与标题、提示图标与正文 |
| `md` | 16 | 行内边距、卡片内容、提示内边距 |
| `lg` | 20 | 按钮横向内边距、页面区块内边距 |
| `xl` | 24 | 分区标题上方 |
| `xxl` | 32 | 大块留白 |
| `pageGutter(context)` | 手机 20 / 桌面 32 | 页面左右边距 |

### 字号 `TjText`

`TjText` 的每个方法接收 `BuildContext` 并返回 `TextStyle`，颜色默认按角色取：正文用 `onSurface`，说明与标签用
`onSurfaceVariant`。数字统一用 `TjText.number(style)` 加上 `FontFeature.tabularFigures()`。

| 名称 | 字号/行高 | 字重 | 颜色 |
| --- | --- | --- | --- |
| `display` | 34/40 | w600 | `onSurface` |
| `title1` | 26/32 | w700 | `onSurface` |
| `title2` | 17/22 | w600 | `onSurface` |
| `body` | 16/22 | w400 | `onSurface` |
| `bodyStrong` | 16/22 | w600 | `onSurface` |
| `footnote` | 13/18 | w400 | `onSurfaceVariant` |
| `footnoteStrong` | 13/18 | w600 | `onSurface` |
| `caption` | 12/16 | w500 | `onSurfaceVariant` |

### 圆角 `TjRadius`

一律是 superellipse（`AppShape`/`AppRadius`），不用 `RoundedRectangleBorder`、`StadiumBorder`、`ClipRRect`。

| 名称 | 值（dp） | 用途 |
| --- | --- | --- |
| `card` | 20 | 分区卡片、提示、空状态图标底 |
| `highlight` | 14 | 线路行、独立行 |
| `button` | 14 | 按钮 |
| `chip` | 8 | 小标签、行首图标底 |
| `field` | 12 | 输入框（保留给表单） |

### 动效 `TjMotion`

状态变化 200 ms、`Curves.easeOut`。所有动画时长都经过 `context.motionDuration(...)`，在系统开启「减少动画」时
归零。`TjMotion.stateOf(context)` 返回已尊重该设置的时长。

## 表面

组件读 `context.raisedSurfaceLevel` 取得当前层级上一级的填充，并用 `SurfaceScope` 把这一级传给子树。页面是
`page`，分区卡片是 `card`，卡片里的块是 `block`，最内层标记是 `inset`。不要按「是否在底部弹层」分支选颜色，
也不要在页面上另写 `BoxDecoration`。状态色只落在文字、图标或小标签上，不铺满整张卡片。

层次用 `TjElevation`，不要自己写 `BoxShadow`：

- `card`：页面上的卡片。浅色是细边 + 贴地阴影 + 柔和环境阴影；深色页面看不出阴影，改为一道微亮的边。
- `edge`：只有 `card` 的那道边，给滚动列表里重复出现的项用。列表每项一个模糊阴影会拖慢滚动；整列连成一张卡片时用
  `TjRunCard`，只有末行画模糊阴影。
- `control`：小的浮起控件：选中的分段、筛选标签、直接放在页面上的次要按钮。卡片里的次要按钮是平的。
- `accent`：一页里那个主操作的柔光。

强调色分两个用法：填充用 `primary`，字用 `onPrimary`；写成文字或小图标用 `accentInkOf(scheme)`。饱和的强调色一律配
白字，底色加深到 4.5:1（`readablePrimaryScheme`），不要出现红底黑字、蓝底黑字；只有黄这类浅色才配深色字。
`vivid` 下所有强调色共用同一套中性色，不要为某个强调色写死蓝灰底色。

状态色复用 `lib/ui/business_style.dart` 的 `BusinessPalette`：连接用 `connectedForegroundFor`，警告用
`warningForegroundFor`，失败用 `errorForegroundFor`。不要新写十六进制色。

## 页面骨架

```
TjPageHeader（标题，最多两个动作；子页面自动显示返回）
  TjSection（标题）
    TjRow / TjRow.nav / TjRow.toggle / TjRow.check / TjRow.value
  TjSection（标题，页脚）
    TjLineRow
  TjNoticeSlot（固定高度的提示位，不推挤下方）
  TjButton.primary（页面唯一主按钮）
```

- 页面左右留 `TjSpace.pageGutter(context)`。分区标题与卡片内文字对齐，卡片内容行左右内边距 16。
- 页面首屏只有一个主任务。主按钮放页脚或当前分区的最后，不要每张卡片都放一个实心按钮。
- 子页面用 `TjPageHeader`，返回按钮由 `Navigator.canPop` 自动出现。
- 空状态用 `TjEmpty`；一个动作放进它的 `actionLabel`。

## 组件

### `TjSection`

**何时用：** 一组同类设置、状态或选项。标题说明这组是什么，页脚只补一句长期有效的说明。

**何时不用：** 上千行的日志、请求、连接不要包进一张卡片；它们用记录列表或表格。单行独立内容不需要分区。

标题 `title2`，上 24 下 8；卡片是当前层级上一级，`TjRadius.card`，`TjElevation.card`；子项之间画 1 物理像素
分隔线，左端与该行文字起点对齐（有图标时跳过图标），右端留 16。页脚 `footnote`，上 8。

### `TjRow`

**何时用：** 设置项、导航项、开关、单选列表、只读值。行内左图标放进 32×32 的 `inset` 圆块，图标 18。

**何时不用：** 需要三行以上说明的复杂表单用专用表单组件；线路选择用 `TjLineRow`。

- 无副标题最小 52 dp，有副标题最小 64 dp；标题 `body`，副标题 `footnote`，各最多两行省略。
- `TjRow.nav` 右侧是值文字和箭头；`TjRow.toggle` 整行点击切换；`TjRow.check` 右侧是选中勾（未选中保留同宽空位）；
  `TjRow.value` 只显示值，不可点。
- 按下和悬停只重绘行自身。形状随分区位置取圆角：第一行上圆角、最后一行下圆角、只有一行时四角全圆。
- `destructive: true` 时标题用错误色，只用于删除、退出、断开这类不可逆动作。

### `TjChip`

**何时用：** 一行内的短状态或分类：地区码、协议、线路标签、Beta 标记。

**何时不用：** 需要点击的主操作（用 `TjButton`），长句说明（用 `footnote` 文字），整张卡片的错误提示（用
`TjNotice`）。

高 22 dp，左右 8，`caption`。`neutral` 用块级底和 `onSurfaceVariant` 字；`brand`、`ok`、`warn`、`danger`
用对应状态色文字和该色 12% 透明度底。`dot: true` 在文字前加 6 dp 圆点。

### `TjNotice`

**何时用：** 一条需要被看到、但不阻塞操作的提示：订阅将过期、当前为直连、权限未授予。每个异常只出现一次。

**何时不用：** 一次性成功提示用轻量反馈；必须确认的危险操作才用对话框；不要把同一个连接错误同时写进页头、卡片
和弹窗。

左边 20 dp 图标，标题 `bodyStrong`，说明 `footnote`，底色是状态色 10% 透明度，`TjRadius.card`，无描边。
动作是 `TjButton.secondary` 小号：宽度 ≥ 360 时在右侧，窄于 360 时换到底部。

### `TjNoticeSlot`

**何时用：** 警告、限速、维护等「可能出现也可能不出现」的提示位，尤其当它位于内容上方时。

**何时不用：** 永远存在的说明；它有自己的高度，不需要槽位。

槽位始终占 `height`（传 0 就不占）。内容出现或消失只做淡入淡出，不改变槽位高度，因此槽位下面的兄弟节点不会移动。
`AnimatedSwitcher` 只切换淡入淡出，不切换尺寸。

### `TjButton`

**何时用：** 页面或弹层的唯一主动作；表单的提交与取消；提示里的次级动作。

**何时不用：** 行内导航用 `TjRow.nav`，纯图标操作用 `IconButton` 并带 tooltip，危险行内动作直接用
`TjRow(destructive: true)`。

`primary` 品牌色底、`onPrimary` 字；`secondary` 块级底、`onSurface` 字；`plain` 无底、品牌色字。常规高度：
手机 48 / 桌面 36；小号：手机 36 / 桌面 28。`busy` 时原位显示转圈，**宽度不变**；禁用时整体 38% 不透明度且
不触发回调。

### `TjStat`

**何时用：** 一组短指标：上传、下载、延迟、连接数。

**何时不用：** 长表格数据；需要很多列对齐的统计用表格。

标签 `caption` 在上，值 `title2`（`large` 用 `display`），单位 `footnote` 紧随。数字用 tabular figures。
`minWidth` 给右对齐场景固定值列宽，避免数字变化时抖动。

### `TjLineRow`

**何时用：** 线路、节点、地区选择列表。

**何时不用：** 普通设置项用 `TjRow`；一行需要超过两个标签时改用详情页。

高固定 64 dp。左侧地区码 `RegionCodeBadge` 在 34 宽里居中，名称单行省略，下方一行标签；右侧延迟固定 72 宽右对齐：
6 dp 圆点 + 数字 + ` ms`。`< 150` 用成功色，`< 300` 用警告色，`≥ 300` 用错误色；超时显示「超时」错误色；
未测显示「—」灰色；`testing` 把圆点换成 12 dp 转圈。选中时品牌色 8% 透明底（`TjRowSurface`，在卡片里内缩 4、圆角与卡片同心，整行仍可点）、名称加粗、最右出现 20 dp 勾，
**不画描边**。任何状态变化都不改变尺寸；未选中时也保留勾的 20 dp 空位。

### `TjPageHeader`

**何时用：** 每个页面的静态页头。

**何时不用：** 需要滚动收起或随滚动变化的复杂栏留给后续任务；表单弹层内部用弹层自己的标题。

`title1` 标题，右侧最多两个动作（超过抛 `assert`）。子页面在 `Navigator.canPop` 时自动显示返回按钮。

### `TjEmpty`

**何时用：** 列表或页面确实为空，且空是正常结果。

**何时不用：** 正在加载（用加载状态），加载失败（用 `TjNotice` 或错误页），筛选无结果（优先在搜索框附近说明）。

40 dp 图标放在 72 dp 的 `inset` 圆块里，一句 `body` 说明，可选一个 `TjButton.secondary`。

### `TjSheet`

**何时用：** 手机上需要短暂选择或补充信息的底部弹层：选线路、选策略、看详情、改一个值。

**何时不用：** 会长期停留的任务用整页；需要键盘连续输入的大表单用表单弹层。

`showTjSheet(context, title:, child:, primary:)` 复用现有 `showSheet` 路由：手机是底部弹层，桌面是侧边弹层。
顶部抓手（手机）+ `title2` 标题，内容区最高为屏幕 60% 并可滚动，主按钮固定在底部安全区上方。

## 状态切换不许改变布局

- 会出现的提示放进 `TjNoticeSlot`，槽位高度由页面固定；不要用 `AnimatedSize` 或条件插入普通组件把下方推走。
- 选中、开关、加载、测速只改颜色、字重和图标显隐。`TjRow.check` 和 `TjLineRow` 在未选中时保留勾的位置；
  `TjButton` 忙碌时保留文字宽度；`TjLineRow` 的延迟列固定 72。
- 只做淡入淡出时用 `AnimatedSwitcher`，不要用带尺寸变化的过渡。列表项的增删属于内容变化，可以改变布局；状态
  变化不行。
- 组件不在 `build` 里做与数据量相关的计算。按压和悬停只重绘自身，不重建页面；需要独立重绘的动画放在
  `RepaintBoundary` 内。

## 测试

组件测试在 `test/ui/tj/`：行高、开关整行点击、勾选、按压不改变尺寸、线路各状态尺寸一致与延迟阈值、按钮忙碌宽度
与禁用、提示槽位不推动下方、分区分隔线数量，以及浅色/深色和手机/桌面四个组合下的整体目录泵送。新增组件时
同步补测试。
