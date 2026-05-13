# macOS VibeBar / 刘海 Island 设计规范

> 适用范围：open-vibe-island 在 macOS 桌面端的「刘海 Island / VibeBar」增量功能。本文将 iOS Dynamic Island、Live Activities、Widgets 与 macOS 系统控件语言转译为桌面级 AI 状态中枢规范。

## 0. 官方规范依据

- Apple HIG Live Activities：Live Activities 用于让用户一眼追踪活动、事件或任务进度；在 Dynamic Island 中使用黑色不透明背景，并包含 compact、minimal、expanded 等展示语境。[Apple HIG - Live Activities](https://developer.apple.com/design/human-interface-guidelines/live-activities)
- Apple HIG Widgets：Widget 内容需要保持可扫读，常规 Widget 推荐使用 16pt 标准边距；Widget 文本推荐使用系统字体、文本样式与 SF Symbols。[Apple HIG - Widgets](https://developer.apple.com/design/human-interface-guidelines/widgets)
- Apple HIG Buttons：macOS 常规按钮尺寸为 44pt，按钮文案应清晰表达动作，短文案优先使用动词开头。[Apple HIG - Buttons](https://developer.apple.com/design/human-interface-guidelines/buttons)
- Apple HIG Typography：SF Pro 是 macOS 系统字体；界面文本应使用系统字体变量以匹配平台控件观感。[Apple HIG - Typography](https://developer.apple.com/design/human-interface-guidelines/typography)
- Apple HIG Design：Apple 平台界面强调 Hierarchy、Harmony、Consistency，组件应与硬件和系统体验的同心圆角语言保持协调。[Apple HIG](https://developer.apple.com/design/human-interface-guidelines)

## 1. 整体风格与共同视觉语言拆解

### 1.1 设计语言配比

VibeBar 的视觉来源采用明确比例：

```text
70% iOS 16 状态化设计语言
30% iOS 15 克制视觉语言
```

| 来源 | 占比 | 转译到 macOS VibeBar 的规则 | 具体落点 |
| --- | ---: | --- | --- |
| iOS 16 状态化设计语言 | 70% | 以实时活动、状态容器、语义色和状态转换为主；组件首先表达“正在发生什么”。 | Dynamic Island 黑色实体胶囊、Live Activity 式实时状态、Processing / Success / Warning / Error / Voice 语义色、收起/展开状态切换。 |
| iOS 15 克制视觉语言 | 30% | 降低装饰性、减少玻璃拟态和品牌化渐变；让信息、留白、系统字体和弱层级承担主要视觉表达。 | 少量半透明辅助层、轻边框、低阴影、简短文案、最多 3 个信息区块、动作入口克制。 |

执行原则：先用 iOS 16 的“状态化容器”建立识别和反馈，再用 iOS 15 的“克制视觉”限制装饰、层级和动效强度。任何新增组件都必须同时满足“状态优先”和“不过度打扰”。

### 1.2 整体风格关键词

| 关键词 | 可执行定义 |
| --- | --- |
| 系统级悬浮感 | 位于屏幕顶部中轴或刘海区域，默认不抢焦点，不创建普通窗口感。 |
| 低打扰 | 默认仅展示一个状态短句；除异常、确认、录音外不主动展开。 |
| 实时状态 | 文案、图标、进度条应表达当前正在发生的事情，而非历史通知列表。 |
| 黑色岛屿容器 | 主体使用不透明黑色，形成与桌面内容稳定分离的系统状态面。 |
| 胶囊化 | 收起态为完整胶囊，展开态仍保持高圆角，避免普通矩形弹窗。 |
| 高对比可扫读 | 主要文字使用白色，辅助文字降透明度，状态色只用于关键点。 |
| 信息密度克制 | 收起态 1 行，展开态最多 1 个主任务 + 2 个辅助操作。 |
| iOS 16 状态化 | 默认以实时状态、语义色、收起/展开形态变化组织信息。 |
| iOS 15 克制感 | 背景、边框、阴影、动效保持弱表达，不做炫技式视觉。 |
| 语义色驱动 | 蓝/绿/黄/红/紫分别对应处理中、成功、待确认、错误、语音。 |
| 克制动效 | 采用宽高伸缩、内容淡入、状态交叉溶解；避免夸张弹跳和炫光。 |

### 1.3 设计定位

VibeBar 不应被定义为普通菜单、通知中心或聊天窗口，而应定义为：

```text
Floating System Status Surface
悬浮系统状态面板
```

它始终优先回答三类问题：

1. 现在发生了什么？
2. AI、语音、设备或 workflow 处于什么状态？
3. 用户是否需要立即介入？

## 2. 颜色系统

### 2.1 基础色

| Token | 色值 | 用法 |
| --- | --- | --- |
| `island.black` | `#000000` | 收起态胶囊主体背景。 |
| `island.blackElevated` | `#050505` | 展开态主面板背景。 |
| `surface.dark` | `#111111` | 展开态内部卡片与分组背景。 |
| `surface.elevated` | `#1C1C1E` | 二级模块、悬浮控件背景。 |
| `text.primary` | `#FFFFFF` | 状态标题、关键数据、主操作文字。 |
| `text.secondary` | `rgba(255,255,255,0.64)` | 来源、时间、任务说明。 |
| `text.tertiary` | `rgba(255,255,255,0.38)` | 占位符、弱提示、历史状态。 |
| `separator.default` | `rgba(255,255,255,0.10)` | 展开态分割线、组间边界。 |
| `fill.soft` | `rgba(255,255,255,0.08)` | 图标底、次按钮底、输入框默认底。 |

### 2.2 状态语义色

| Token | 色值 | 状态 | 用法 |
| --- | --- | --- | --- |
| `accent.processing` | `#0A84FF` | AI 运行中 / 处理中 | 进度、loading、聚焦输入框、主按钮。 |
| `accent.success` | `#30D158` | 完成 / 连接成功 | 完成状态点、成功徽标。 |
| `accent.warning` | `#FFD60A` | 待确认 / 需要注意 | Approval 状态、权限确认。 |
| `accent.error` | `#FF453A` | 异常 / 失败 | 错误状态、断连、失败边框。 |
| `accent.voice` | `#BF5AF2` | 语音输入中 | 波形、录音状态、语音入口。 |

### 2.3 背景层级

| 层级 | 设计要求 |
| --- | --- |
| 桌面环境层 | 透明，不遮挡工作区，不制造遮罩。 |
| 主岛屿层 | 黑色不透明胶囊，负责品牌识别与系统级稳定感。 |
| 展开内容层 | 黑色 / 深灰为主，内部使用少量半透明填充组织信息。 |
| 状态强调层 | 只在图标、状态点、进度条、主操作上使用语义色。 |

禁止将 VibeBar 主体做成浅色卡片、重玻璃拟态或大面积品牌渐变。黑色实体胶囊是该组件的第一识别锚点。色彩策略按 70/30 配比执行：70% 的可见色彩服务于实时状态识别，30% 的弱层级使用 iOS 15 式低饱和半透明填充、轻边框和留白完成分组。

## 3. 字体层级与排版规律

### 3.1 字体族

| 内容 | 字体 |
| --- | --- |
| 英文、数字、通用 UI | SF Pro |
| 中文 UI | PingFang SC |
| 代码、Token、日志、快捷键 | SF Mono |

### 3.2 字号层级

| Token | 字号 | 字重 | 行高 | 用法 |
| --- | ---: | --- | ---: | --- |
| `type.display` | 22-28pt | Semibold / Bold | 28-34pt | 展开态关键数据、主标题。 |
| `type.title` | 16-18pt | Semibold | 22-24pt | 任务名、模块标题。 |
| `type.body` | 13-15pt | Regular / Medium | 18-21pt | 状态描述、正文。 |
| `type.caption` | 11-12pt | Regular | 14-16pt | 来源、时间、辅助说明。 |
| `type.micro` | 9-10pt | Medium | 12-13pt | 角标、快捷键、设备标识。 |

Widget 与 VibeBar 的微型信息至少使用 11pt 正文字号；低于 11pt 的文字只可用于非关键信息角标。

### 3.3 收起态排版

收起态采用一行结构：

```text
[状态点 / 宠物]  [6-12 字状态文案]        [语音 / 快捷操作]
```

规则：

- 状态文案 6-12 个中文字符优先，例如“Claude 正在生成代码”。
- 超过一行时截断，不换行。
- 左侧图标与文字间距 8pt；文字与右侧操作区间距至少 12pt。
- 右侧操作区只放 1 个主要入口，例如 Voice、Stop、Open。

### 3.4 展开态排版

展开态采用三段式：

```text
顶部：当前状态 + 来源 / 设备
中部：任务进度 / 语音转写 / 待确认内容
底部：主要操作 + 次要操作
```

规则：

- 顶部标题不超过 18pt，不做大弹窗标题栏。
- 中部只承载一个主任务；禁止堆叠多个不相关任务。
- 底部操作不超过 2 个，主操作在右侧或视觉权重最高处。

## 4. 组件设计语言

### 4.1 Capsule Island / 收起态胶囊

收起态是 iOS 16 状态化语言的核心载体：它不是装饰性刘海，而是一个持续表达当前状态的实时活动入口。视觉上只保留 iOS 15 式克制边界，避免额外描边、发光和复杂背景。


| 属性 | 规范 |
| --- | --- |
| 高度 | 36-44pt |
| 宽度 | 180-360pt，按内容自适应 |
| 圆角 | `height / 2` 或 999pt |
| 背景 | `island.black` |
| 内边距 | 水平 12-16pt，垂直 8-10pt |
| 元素间距 | 8-12pt |
| 投影 | `0 8 24 rgba(0,0,0,0.18)`，不可明显发光 |
| 动效 | 宽度自然伸缩，150-250ms；状态变化优先，装饰动效降级 |

### 4.2 Expanded Island Panel / 展开态面板

展开态延续 iOS 16 的状态面板逻辑：从胶囊自然生长为可操作的实时任务面板；内部层级采用 iOS 15 式克制分组，只用弱填充、轻边框和有限留白，不出现完整窗口式标题栏。


| 属性 | 规范 |
| --- | --- |
| 宽度 | 360-520pt |
| 高度 | 120-280pt |
| 圆角 | 28-36pt |
| 背景 | `island.blackElevated` / `surface.dark` |
| 内边距 | 16-24pt |
| 内容区块 | 2-3 个以内 |
| 最大信息量 | 1 个主任务 + 2 个辅助操作 |
| 边缘高光 | `inset 0 1 0 rgba(255,255,255,0.08)` |

展开态必须像从胶囊自然长出的状态面板，而不是普通 macOS 窗口或大弹窗。

### 4.3 Status Chip / 状态胶囊

| 属性 | 规范 |
| --- | --- |
| 高度 | 22-28pt |
| 圆角 | 999pt |
| 背景 | `rgba(255,255,255,0.08)` |
| 状态点 | 6-8pt 圆点，使用语义色 |
| 字号 | 11-12pt |
| 用法 | Processing、Connected、Approval、Error 等短状态。 |

### 4.4 AI Task Card / 任务卡片

| 属性 | 规范 |
| --- | --- |
| 背景 | `rgba(255,255,255,0.06)` |
| 圆角 | 16-20pt |
| 内边距 | 12-16pt |
| 边框 | `1px rgba(255,255,255,0.06)` |
| 信息结构 | 标题 + 1 行状态 + 可选进度条 |
| 禁止 | 大面积插画、复杂表格、多任务列表。 |

## 5. 控件设计语言

### 5.1 按钮

| 类型 | 高度 | 圆角 | 背景 | 字号 | 用法 |
| --- | ---: | ---: | --- | ---: | --- |
| 主按钮 | 36-44pt | 18-22pt | 系统蓝或当前状态强调色 | 13-15pt | 确认、继续、打开、发送。 |
| 次按钮 | 32-40pt | 16-20pt | `rgba(255,255,255,0.10)` | 13-15pt | 暂停、取消、稍后。 |
| 图标按钮 | 32-40pt，命中区 44pt | 50% / 胶囊 | 半透明圆形或胶囊 | - | 语音、关闭、展开、设置。 |

按钮文案规则：

- 使用动词，不使用抽象名词，例如“确认”“继续”“打开”“停止”。
- 同一视图内只能有一个主按钮。
- 图标优先使用 SF Symbols 语义，必要时加 tooltip。

### 5.2 输入框

| 属性 | 规范 |
| --- | --- |
| 高度 | 36-44pt |
| 圆角 | 18-22pt |
| 背景 | `rgba(255,255,255,0.08)` |
| 默认边框 | 无明显边框 |
| 聚焦边框 | `1px accent.processing` |
| 错误边框 | `1px accent.error` |
| 占位文字 | `text.tertiary` |
| 输入文字 | `text.primary` |
| 左侧 | 语音 / AI 图标 |
| 右侧 | 发送 / 停止按钮 |

状态：

```text
默认：Ask AI...
录音中：实时波形 + 转写文字
处理中：禁用输入 + loading
完成后：收合为状态胶囊
```

### 5.3 极简导航 / Segmented Control

VibeBar 不承载复杂导航。如必须切换，只使用 2-3 项分段控制器。

| 属性 | 规范 |
| --- | --- |
| 高度 | 28-32pt |
| 项数 | 2-3 项 |
| 背景 | `rgba(255,255,255,0.08)` |
| 选中态 | `rgba(255,255,255,0.18)` |
| 文案 | 单词或 2-4 字中文 |

推荐：

```text
Status / Voice / Device
任务 / 语音 / 设备
```

不推荐：

```text
Home / Workflow / Device / Settings / Profile
```

## 6. 圆角、阴影、边框、留白、间距

### 6.1 圆角系统

| Token | 数值 | 用法 |
| --- | ---: | --- |
| `radius.capsule` | 999pt | 收起态胶囊、状态 chip。 |
| `radius.panel` | 28-36pt | 展开主面板。 |
| `radius.card` | 16-20pt | 内部信息卡片。 |
| `radius.control` | 18-22pt | 主按钮、输入框。 |
| `radius.small` | 14-18pt | 小按钮、紧凑控件。 |
| `radius.circle` | 50% | 状态点、图标底。 |

### 6.2 阴影与边缘光

VibeBar 不依赖重阴影建立层级，而依赖黑色实体面、屏幕顶部位置和轻微边缘光。

```css
--shadow-island: 0 8px 24px rgba(0, 0, 0, 0.18);
--shadow-panel: 0 16px 40px rgba(0, 0, 0, 0.24);
--highlight-inset: inset 0 1px 0 rgba(255, 255, 255, 0.08);
```

避免：

- 大范围外发光。
- 彩色霓虹阴影。
- 多层厚重投影。
- 过强玻璃拟态导致桌面内容干扰可读性。

### 6.3 边框系统

| 场景 | 边框 |
| --- | --- |
| 主岛屿 | 无明显外边框，仅保留极弱内高光。 |
| 展开态 | `1px rgba(255,255,255,0.08)` 内描边。 |
| 卡片 | `1px rgba(255,255,255,0.06)`。 |
| 聚焦输入框 | `1px accent.processing`。 |
| 错误态 | `1px accent.error`。 |

### 6.4 4pt 间距系统

| Token | 数值 | 用法 |
| --- | ---: | --- |
| `space.xs` | 4pt | 图标与微文本、状态点与文字。 |
| `space.s` | 8pt | 小组件间距、图标与正文。 |
| `space.m` | 12pt | 收起态水平间距、按钮组间距。 |
| `space.l` | 16pt | 卡片内边距、标准内容边距。 |
| `space.xl` | 24pt | 展开态主留白、主要区块间距。 |
| `space.xxl` | 32pt | 大区块间距，仅在宽展开态使用。 |

## 7. 动效规范

动效同样遵循 70/30：70% 用于状态变化的可理解性，例如收起、展开、进度和完成反馈；30% 用于 iOS 15 式克制过渡，例如轻微淡入、4pt 位移和低弹性曲线。动效不承担装饰和品牌炫技职责。

| 场景 | 时长 | 曲线 | 规则 |
| --- | ---: | --- | --- |
| 收起态宽度变化 | 150-220ms | ease-out | 只改变容器宽度与内容透明度。 |
| 收起到展开 | 200-280ms | spring-light / ease-out | 圆角从胶囊过渡到 28-36pt。 |
| 内容进入 | 120-180ms | ease-out | 淡入 + 4pt 位移，不做大位移。 |
| 状态切换 | 150-250ms | ease-in-out | 图标、状态点、文案交叉溶解。 |
| 完成后收合 | 600-1200ms 延迟后 180-240ms | ease-in | 先展示完成，再自动回到收起态。 |

禁止：夸张弹跳、闪烁、长时间循环炫光、影响鼠标操作的漂浮动画。

## 8. 信息与交互策略

### 8.1 状态优先级

```text
1. Error / 权限缺失 / 设备断连
2. Approval / 需要用户确认
3. Voice / 正在录音或转写
4. Processing / AI 或 workflow 正在运行
5. Success / 刚完成
6. Idle / 默认待命
```

### 8.2 展开触发

| 触发 | 行为 |
| --- | --- |
| 用户点击收起态 | 展开当前状态详情。 |
| 需要确认 | 自动展开，并突出主按钮。 |
| 错误发生 | 保持可操作入口，直到用户处理或自动恢复。 |
| 录音开始 | 扩展到语音转写面板。 |
| 任务完成 | 展示完成态后自动收合。 |

### 8.3 文案规则

| 类型 | 规则 | 示例 |
| --- | --- | --- |
| 状态文案 | 6-12 个中文字符，直接说明状态。 | “正在生成代码” |
| 任务说明 | 不超过 1 行，超出省略。 | “正在更新 macOS VibeBar 组件” |
| 操作文案 | 动词开头，2-4 字中文优先。 | “确认”“暂停”“打开” |
| 错误提示 | 原因 + 下一步。 | “设备断开，点击重连” |
| 完成提示 | 结果明确，不写长说明。 | “已生成 PR 草稿” |

## 9. 70/30 可复用设计 Tokens

```text
Language Mix
- ios16.stateful: 70%
- ios15.restraint: 30%

Core Surface
- island.black: #000000
- island.blackElevated: #050505
- surface.dark: #111111
- surface.elevated: #1C1C1E

Text
- text.primary: #FFFFFF
- text.secondary: rgba(255,255,255,0.64)
- text.tertiary: rgba(255,255,255,0.38)

Accent
- accent.processing: #0A84FF
- accent.success: #30D158
- accent.warning: #FFD60A
- accent.error: #FF453A
- accent.voice: #BF5AF2

Radius
- capsule: 999pt
- panel: 28-36pt
- card: 16-20pt
- control: 18-22pt

Spacing
- xs: 4pt
- s: 8pt
- m: 12pt
- l: 16pt
- xl: 24pt
- xxl: 32pt

Typography
- display: 22-28pt / Semibold-Bold
- title: 16-18pt / Semibold
- body: 13-15pt / Regular-Medium
- caption: 11-12pt / Regular
- micro: 9-10pt / Medium

Motion
- resize: 150-220ms
- expand: 200-280ms
- contentFade: 120-180ms
- statusSwap: 150-250ms
```

## 10. 首版落地建议

### 10.1 推荐首版结构

```text
顶部居中黑色胶囊
左侧：像素宠物 / 状态点
中间：AI 当前状态短句
右侧：语音入口 / 快捷操作
点击：展开为任务状态面板
```

### 10.2 首版功能优先级

```text
1. AI 正在做什么
2. 任务是否需要用户确认
3. 设备是否连接正常
4. 语音输入是否正在进行
5. 当前 workflow 是否完成
```

### 10.3 首版组件清单

- Capsule Island
- Expanded Island Panel
- Status Chip
- Voice Capsule
- AI Task Card
- Device Status Card
- Approval Button
- Progress Indicator
- Compact Input Field
- Minimal Segmented Control

## 11. 验收标准

| 检查项 | 通过标准 |
| --- | --- |
| 70/30 配比 | 主要识别来自 iOS 16 式实时状态、黑色胶囊、语义色和状态转换；视觉克制来自 iOS 15 式弱边框、低阴影、少装饰和短文案。 |
| 形态 | 默认状态是顶部黑色胶囊，不是普通窗口或浅色卡片。 |
| 信息 | 收起态只显示一个当前状态，不展示多行信息。 |
| 展开 | 展开态不超过 3 个信息区块。 |
| 操作 | 单屏不超过 1 个主操作 + 1 个次操作。 |
| 可读性 | 主文本白色，辅助文本透明度分层明确。 |
| 触达 | 可点击控件命中区接近或达到 44pt。 |
| 间距 | 使用 4pt 栅格，核心内边距 16pt / 24pt。 |
| 动效 | 150-280ms 内完成主要状态变化，不出现夸张弹跳。 |

## 12. 开发落地说明

- React + Tailwind 高保真原型与首版客户端实现说明见 `docs/design/mac-vibebar-client-development.md`。该文档把本设计系统转译为页面结构、组件清单、交互状态、数据模型、Tailwind 配置和可直接粘贴给 Cursor / Claude Code 的开发任务 prompt。
