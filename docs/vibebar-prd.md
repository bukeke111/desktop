# AhaKey VibeBar 产品需求文档（PRD）

**文档版本**：1.0（内测）  
**产品名称**：AhaKey VibeBar  
**代码基线**：本仓库 `open-vibe-island` fork（GPL v3）  
**平台**：macOS 14+  
**受众**：产品、设计、客户端 / FED、内测  
**状态**：内测专用 — 不对外分发时的功能与验收口径；公开发布前需单独做法务与 GPL 合规评审。

**关联文档**：

- [vibebar-design-spec.md](./vibebar-design-spec.md) — 界面与交互设计规范（工程验收）
- [product.md](./product.md) — 上游 Open Island 产品边界（Agent / 终端矩阵）
- [notch-surface-model.md](./notch-surface-model.md) — 通知面与 session 列表路由
- [architecture.md](./architecture.md) — 运行时架构

---

## 0. 文档信息

| 项 | 说明 |
|----|------|
| 技术栈 | Swift 6、SwiftUI、AppKit、`OpenIslandCore` Bridge、Apple Speech（待接入）、CoreBluetooth（AhaKey 侧） |
| 定位 | macOS 原生「AI 状态感知 + 语音输入 + 审批控制 + 游戏化反馈」桌面悬浮层 |
| 与主端关系 | VibeBar 为**全局前台层**；复杂配置留在设置 / AhaKey Desktop，VibeBar 承载高频状态与控制 |
| 改造策略 | **在 `open-vibe-island` 上分层改造**，保留 Hook / Bridge / Session 核心，不另起 Electron / 第二套 NSWindow 栈 |

### 0.1 内测范围声明

- 本文档描述 **内测目标产品**，允许功能未完备、埋点仅本地、品牌与上游 Open Island 并存。
- **内测不分发安装包给公众**时，仍以 GPL 源码义务为底线；若向外部测试者分发二进制，需按 GPL 提供对应源码与修改说明。
- 指标默认 **本地统计**（UserDefaults / 诊断导出），**不上报**第三方分析（与 [PRIVACY_POLICY.md](../PRIVACY_POLICY.md) 一致）。

---

## 1. 背景与问题

### 1.1 用户问题

| 问题 | 表现 | 影响 |
|------|------|------|
| AI 状态不可见 | Agent 是否在跑、是否卡住、是否等审批 | 反复切 IDE / 终端 |
| 语音入口分散 | 能力存在但非系统级入口 | 难形成习惯 |
| 审批割裂 | 需回源窗口点 approve | 心流打断 |
| 反馈不足 | 成功 / 失败 / 等待缺少情绪反馈 | 可玩性弱 |
| 无硬件用户价值不足 | 缺独立软件体验 | 难转化硬件 |

### 1.2 产品机会

将 AhaKey 从「配置型客户端」升级为 **macOS 顶部的 AI 工作流状态层**：可见、可唤起、可审批、可语音。

### 1.3 与 Open Island 的关系

| 维度 | Open Island（上游） | VibeBar（本产品） |
|------|---------------------|-------------------|
| 核心能力 | 多 Agent Hook、Session、跳终端 | **保留并扩展** |
| 品牌 | Open Island | AhaKey / VibeBar |
| UI | 刘海 overlay + 设置 | 闭岛 / 展开岛 AhaKey 化 + 虚拟键盘 + 组件库 |
| 语音 / BLE | 无完整 STT / 无硬件 | **AhaKey 模块接入**（内测迭代） |

---

## 2. 产品定位

### 2.1 一句话

**VibeBar 是 AhaKey 在 macOS 桌面顶部的 AI 工作流灵动岛：显示 Agent 状态、承载语音输入、处理一键审批，并通过游戏化反馈让 vibe coding 更可感知、更连续。**

### 2.2 产品角色（五层）

| 层级 | 角色 | 说明 |
|------|------|------|
| 状态层 | AI 状态中心 | 任务进度、等待审批、执行结果 |
| 输入层 | 语音入口 | 全局 voice-first，复用 AhaKey STT / HUD |
| 控制层 | 虚拟审批器 | 无硬件用户虚拟拨杆 / 一键审批 |
| 反馈层 | 情绪反馈 | 宠物、音效、动效、token（V2+） |
| 转化层 | 硬件预演 | 无硬件用户体验软硬一体价值 |

### 2.3 产品原则

1. **macOS 原生优先** — 轻、稳、克制，非网页浮窗感。  
2. **状态中心化，配置边缘化** — VibeBar 不做复杂配置。  
3. **V1 接入现有能力** — 语音、Agent 状态、审批、菜单栏；不急皮肤 / 完整游戏系统。  
4. **Fail-open** — Bridge / App 不可用时不阻断 Agent（继承 Open Island）。  
5. **分层状态机** — 产品态（VibeBar）与运行时态（Island）组合，见 §8。

---

## 3. 目标用户

| 用户 | 场景 | 需求 |
|------|------|------|
| vibe coding 用户 | Cursor / Claude / Codex / Terminal Agent | 看状态、快审批 |
| 无硬件用户 | 未购 AhaKey | 软件态状态 + 语音 + 虚拟审批 |
| 硬件用户 | 按键 / 拨杆 / OLED | 软硬状态同步 |
| DIY 用户 | 自定义 workflow | 可配置、可扩展（V3） |

---

## 4. 目标与指标（内测）

### 4.1 阶段目标

| 阶段 | 目标 | 关键词 |
|------|------|--------|
| V1（内测） | 稳定入口 + 语音 + 状态 + 审批 + 组件库 | 可用、原生 |
| V1.5 | 多任务、审批历史、低风险自动审批、硬件 CTA | 体验 |
| V2 | 专注、token、宠物、成就 | 留存 |
| V3 | 皮肤、社区、扩展 | 传播 |

### 4.2 内测指标（本地）

| 指标 | 定义 | 内测参考 |
|------|------|----------|
| 岛展开率 | 7 日内至少展开岛 1 次 / 内测用户 | 跟踪趋势 |
| 语音触发 | 每用户每日语音开始次数 | STT 接入后统计 |
| 审批经岛完成率 | 经岛审批 / 总审批事件 | ≥ 30%（有审批场景时） |
| 组件库编辑率 | 使用过编辑+保存布局 | 定性观察 |
| 崩溃 / 卡死 | 会话内异常 | 0 阻断级 |

**实现**：`UserDefaults` 计数 + 可选「导出诊断包」；无默认远程上报。

---

## 5. 产品范围

### 5.1 V1（内测必达）

| # | 模块 | 需求 | 仓库现状（2026-05） |
|---|------|------|---------------------|
| 1 | 顶部悬浮岛 | 刘海 / 顶栏 overlay | ✅ `OverlayPanelController` |
| 2 | 菜单栏 | 显示/隐藏、入口 | ✅ Menu bar extra |
| 3 | 闭岛语音胶囊 | idle / listening / awaiting | ✅ `ClosedIslandVoiceInputPhase`；STT 待接 |
| 4 | 展开 · 会话 | Agent 列表、审批、问答、完成 | ✅ `SessionPhase` + 通知面 |
| 5 | 展开 · 虚拟键盘 | 语音历史 + live + 四快捷键 + 拷贝 | ✅ `ExpandedIslandVirtualKeyboardView` |
| 6 | 展开 · 组件看板 | 7×4 网格、编辑/保存摇晃拖拽 | ✅ `ExpandedIslandWidgetBoardView` + 设置 |
| 7 | 看板高度 | 滑块实时改高、组件库时保持展开 | ✅ `expandedWidgetBoardMinHeightPoints` |
| 8 | 设置 | 设备名、展开岛默认体、组件库、高级·虚拟键盘 | ✅ `SettingsView` |
| 9 | 审批 | 内联审批卡片 | ✅；虚拟拨杆 **待开发** |
| 10 | 权限引导 | 麦克风 / Speech / AX | **待开发**（首次语音） |

**V1 明确不做**：皮肤商城、完整成就、Skill Store、Workflow Builder、社区上传、多宠物养成。

### 5.2 V1.5

多任务列表、审批历史、低风险自动审批、无硬件引导、基础音效、硬件状态同步。

### 5.3 V2

专注模式、token 统计、Vibe Buddy、Combo、每日 summary、成就、硬件 CTA。

### 5.4 V3

皮肤、宠物形象、主题色、声音包、社区导入导出、Skill Store 入口。

### 5.5 与 Open Island 能力矩阵

| PRD 能力 | V1 | 实现 / 工作 |
|----------|-----|-------------|
| 悬浮条 | P0 | 扩展 `IslandPanelView`，非新 Window |
| 语音 | P0 | 接 AhaKey STT → `voiceInputLiveTranscript` / `closedIslandVoiceInputPhase` |
| Agent 状态 | P0 | 映射 `SessionPhase` |
| 审批 | P0 | 现有 inline + 虚拟拨杆 UI |
| Quick Actions | P1 | VK 四键 → Skill 路由 |
| Focus / Buddy / 皮肤 | V2/V3 | 新模块 |

---

## 6. 信息架构

### 6.1 VibeBar 逻辑架构

```text
VibeBar
├── 入口层：顶部岛、菜单栏、全局快捷键、硬件键
├── 状态层：Idle / Listening / Running / Approval / …
├── 功能层：语音、Agent、审批、快捷操作、组件看板
├── 反馈层：宠物、动效、音效（V2+）
└── 配置层：设置 App（边缘化）
```

### 6.2 展开岛三模式（已实现）

```text
Expanded Island (opened)
├── Sessions      — 默认；通知时可强制会话列表
├── Virtual Keyboard — 语音历史 ScrollView + Quick Pad
└── Widget Board  — 7×4 组件；设置·组件库 → 编辑/保存
```

### 6.3 设置 IA（内测）

```text
Settings
├── 系统：通用（设备名）、安装、显示、声音、外观、Watch、展开岛
├── 高级：组件库、虚拟键盘（侧栏名）、实验室
└── App：关于
```

**展开岛 · 组件库**：简介、**编辑 / 保存**、看板高度滑块（实时）、恢复默认布局。  
**高级 · 虚拟键盘**：子列表「全局快捷键（占位）」「虚拟键盘」行为设置。

### 6.4 与 AhaKey Desktop 关系

VibeBar **不替代**主客户端；通过 `showSettings()`、`openIslandSelectVirtualKeyboardTab` 等深链打开设置。

---

## 7. 核心用户流程

### 7.1 语音输入

```text
触发（点击岛 / 快捷键 / 硬件）
→ closedIslandVoiceInputPhase = listening
→ 实时写入 voiceInputLiveTranscript（STT）
→ awaitingResponse → 收尾入 voiceInputHistory
→ 确认发送（通道 A：注入前台 / 通道 B：VK 缓冲 + 拷贝）
→ Agent running → 岛展示 Session 状态
```

| 触发 | V1 内测 |
|------|---------|
| 点击闭岛 / 展开 VK | 是 |
| 全局快捷键 | 待配置 UI |
| 硬件键 | 有硬件时 |
| 唤醒词 | 否 |

**内测默认**：通道 B（岛内缓冲 + 拷贝）可先验收；通道 A 与 AhaKey HUD 对齐为 P0.5。

### 7.2 一键审批

```text
Hook → permissionRequested
→ SessionPhase.waitingForApproval
→ 通知展开或会话列表 actionable
→ 用户 Approve / Deny（V1）；虚拟拨杆（P0.5）
→ Bridge 回传 → running / completed
```

### 7.3 Agent 状态查看

```text
session 更新 → 闭岛 live 计数 / 展开列表
→ hover 展开（0.15s 延迟，见设计规范）
→ 点击 session 行 → 详情 / 跳终端
```

### 7.4 组件库布局编辑

```text
设置 → 组件库
→ 岛展开 widgets + 保持展开（移出不收拢）
→ 编辑 → settingsWidgetLibraryBoardEditingActive
→ 摇晃 + 减号 + 拖拽吸附网格 → 松手持久化 placements
→ 保存 → 退出编辑态
→ 滑块调 expandedWidgetBoardMinHeightPoints → 实时 replot 窗口高
```

### 7.5 专注模式（V2）

```text
开启 Focus → 极简胶囊 → 结束 summary（token、任务数）
```

---

## 8. 状态机设计

### 8.1 双层模型（必遵）

```text
┌─────────────────────────────────────────┐
│ VibeBarPresentationState（产品层，扩展）   │
│  focus / buddy / hidden / …              │
└──────────────────┬──────────────────────┘
                   │ derives from
┌──────────────────▼──────────────────────┐
│ IslandChromeState（本 fork 运行时）       │
│  notchStatus: closed | opened | popping  │
│  islandSurface: sessionList(sessionID?)    │
│  expandedIslandContentMode               │
│  closedIslandVoiceInputPhase             │
│  settingsWidgetLibrary* flags            │
└──────────────────┬──────────────────────┘
                   │ fed by
┌──────────────────▼──────────────────────┐
│ AgentDomainState（OpenIslandCore）        │
│  SessionPhase + AgentSession + AgentEvent  │
└─────────────────────────────────────────┘
```

### 8.2 产品态一览

| 产品态 | 英文 | 触发 | UI |
|--------|------|------|-----|
| 静息 | Idle | 无 attention | 闭岛胶囊 |
| 监听 | Listening | 语音开始 | 波纹 / VK live |
| 转写 | Transcribing | 语音结束 | awaiting / 文案 |
| 执行 | Running | phase.running | 列表 / 闭岛计数 |
| 审批 | Waiting Approval | waitingForApproval | 通知 / 行内卡片 |
| 问答 | Waiting Answer | waitingForAnswer | 同审批优先级 |
| 成功 | Success | completed 通知 | 卡片 → 收起 |
| 失败 | Failed | 错误事件 | 简短错误 |
| 专注 | Focus | V2 | 极简胶囊 |
| 隐藏 | Hidden | 用户关闭 overlay | 仅菜单栏 |

### 8.3 展示优先级

```text
waitingForApproval ≈ waitingForAnswer
> listening
> running
> transcribing / thinking（文案层）
> failed
> success
> focus
> idle
```

### 8.4 与 `SessionPhase` 映射

| SessionPhase | VibeBar 展示 | 展开行为 |
|--------------|--------------|----------|
| running | Running / 「执行中」 | 列表行 |
| waitingForApproval | Waiting Approval | 通知或列表 actionable |
| waitingForAnswer | 问答 | 同审批 |
| completed | Success | 通知卡，可自动收起 |

### 8.5 语音域 API（集成契约）

| API / 状态 | 用途 |
|------------|------|
| `closedIslandVoiceInputPhase` | 闭岛胶囊动画 |
| `voiceInputLiveTranscript` | STT 流式 partial |
| `setVoiceInputLiveTranscriptForSTT(_:)` | STT 层写入 |
| `voiceInputHistory` |  finalized 句列表 |
| `clearVirtualKeyboardVoiceTranscripts()` | 清空 |
| phase → awaiting/idle | `finalizeVoiceUtteranceIntoHistory()` |

Demo：`OPEN_ISLAND_CLOSED_ISLAND_VOICE_DEMO=1` 循环演示。

---

## 9. 功能需求（FR）

### FR-01 顶部悬浮 VibeBar

- **位置**：主屏顶部居中；刘海屏适配；`OverlayPanelController` 定宽 680–740（0.46 屏宽）。
- **高度**：内容驱动；widgets 用 `expandedWidgetBoardMinHeightPoints`；VK 用 `measuredVirtualKeyboardContentHeight`。
- **层级**：`statusBar` panel；全 Space；全屏辅助显示。
- **验收**：启动可见；不挡菜单栏关键区；hover 展开；设置可关；多屏默认单实例。

### FR-02 菜单栏入口

- 项：Show/Hide、语音、Agent 状态、Focus（V2）、审批中心、设备状态、打开设置、退出。
- **验收**：主窗口关闭后仍可用；切换显示即时。

### FR-03 语音输入

- 闭岛 + 展开 VK 双展示；历史可上滚；拷贝合并历史+live。
- 权限：麦克风、Speech、按需 AX。
- **验收**：Demo 或真实 STT 不闪断；失败有文案；首次权限引导（待做）。

### FR-04 Agent 状态

- 字段：taskName、agent、phase、elapsed、needApproval（见 Session 模型）。
- 多 session：默认 attention 最高。
- **验收**：phase 变化 3s 内反映到岛；失败短文案无堆栈。

### FR-05 审批 / 虚拟拨杆

- V1：内联审批（已有）。
- P0.5：虚拟拨杆卡片；高风险禁止自动通过。
- 硬件：拨杆事件 ↔ `AppModel` 同步（AhaKey BLE）。

### FR-06 Quick Actions

- V1：VK 四键（voice/device/approve/oled → `\t` `/` `./` `\n`）插入 live。
- V1.5+：可配置 Skill。

### FR-07 组件库（V1 差异化）

- 编辑/保存；7×4 网格；碰撞解析；高度 220–560 实时。
- 组件库 Tab 时 `settingsWidgetLibraryArrangeSessionActive`；编辑时 `settingsWidgetLibraryBoardEditingActive`。
- **验收**：见 §7.4。

### FR-08～FR-10

专注、token、宠物、皮肤 — 见 §5.3–5.4，V2/V3。

---

## 10. 非功能需求

| 类别 | 要求 |
|------|------|
| 性能 | 闭岛动画 60fps 目标；TimelineView jiggle 仅在编辑态 |
| 无障碍 | Reduce Motion 关闭 jiggle；VoiceOver 标签 on 按钮 |
| 隐私 | 无默认上报；语音非触发不录音 |
| 稳定性 | Bridge fail-open；岛移出收拢除组件库编排 / 编辑例外 |
| 本地化 | en、zh-Hans、zh-Hant（keys 在 `Localizable.strings`） |

---

## 11. 权限与隐私

| 权限 | 用途 | V1 |
|------|------|-----|
| 麦克风 | 语音 | 必需 |
| Speech | 转写 | 必需 |
| Accessibility | 注入文本 | 视通道 A |
| Bluetooth | AhaKey | 有硬件 |
| 自动化 | IDE / 飞书 | 视集成 |

飞书凭证不进 App（延续 lark-cli 用户身份原则）。

---

## 12. 技术实现（本仓库）

### 12.1 目录建议

```text
Sources/OpenIslandApp/
├── AppModel.swift                 # 状态中枢
├── OverlayPanelController.swift   # 窗口尺寸
├── OverlayUICoordinator.swift     # 开闭岛、自动收起
├── Views/IslandPanelView.swift    # 闭岛 + 展开 chrome
├── Views/ExpandedIsland*.swift
├── MacOSVibeBarDesignSystem.swift
├── IslandChromeMetrics.swift
└── AhaKey/                        # 建议新增
    ├── VibeBarStateComposer.swift
    ├── Voice/STTBridge.swift
    ├── Hardware/BLEBridge.swift
    └── Approval/VirtualLeverView.swift
```

**禁止**：并行第二套 `VibeBarWindowController` 替代 `NotchPanel`（除非架构评审通过）。

### 12.2 关键类型（已有）

- `ExpandedIslandContentMode`：sessions | virtualKeyboard | widgets  
- `ClosedIslandVoiceInputPhase`：idle | listening | awaitingResponse  
- `SessionPhase`：running | waitingForApproval | waitingForAnswer | completed  
- `IslandSurface.sessionList(actionableSessionID:)`

### 12.3 数据模型（审批 / 任务 — 目标 JSON）

见内测接口附录；与 `AgentSession`、`permissionRequest` 对齐 OpenIslandCore。

---

## 13. 设置项（内测已实现 + 规划）

| 路径 | 内容 |
|------|------|
| 通用 · 展开岛 | 设备名（右对齐输入） |
| 展开岛 | 默认体：会话 / 键盘 / 组件 |
| 高级 · 组件库 | 编辑、保存、高度滑块、恢复布局 |
| 高级 · 虚拟键盘 | 按键音；子页 Hotkeys 占位 |
| 规划 | 审批策略、Focus、皮肤 |

---

## 14. 日志与内测观测

**本地日志**：岛状态切换、STT 错误、审批请求/结果、布局保存、窗口高度重算、BLE 连接。

**可选埋点事件**（仅本地）：`vibebar_shown`、`voice_started`、`approval_approved`、`widget_layout_saved` 等 — 实现为 `LocalAnalyticsStore`。

---

## 15. 异常与边界

| 场景 | 处理 |
|------|------|
| 无麦克风权限 | 引导 |
| Bridge 断开 | Reconnecting；Agent 继续 |
| 多审批 | 最高风险优先 |
| 组件库编辑 | 禁用 pointer-exit 收岛 |
| 切设置 Tab | 退出 `settingsWidgetLibraryBoardEditingActive` |
| token 不可得 | 不展示或 estimated |

---

## 16. 版本规划与 Sprint（内测）

| Sprint | 交付 |
|--------|------|
| S0 | 品牌 + `VibeBarStateComposer` 只读映射 |
| S1 | STT 实装替换 demo |
| S2 | VK → Agent / 前台注入策略 |
| S3 | 虚拟拨杆 UI |
| S4 | 菜单栏项补齐 |
| S5 | BLE 状态同步（内测硬件组） |

---

## 17. MVP 优先级

**P0**：岛、菜单栏、语音（含历史 UI）、Agent 状态、审批、组件库编辑、高度实时、设置、权限引导、状态机日志。  
**P1**：虚拟拨杆、多任务、自动审批规则、音效。  
**P2**：Focus、Buddy、皮肤、成就。

---

## 18. 内测交付标准（V1）

1. 不打开复杂配置也可完成：看状态、处理一次审批、使用组件库编辑保存。  
2. 虚拟键盘可回看语音历史并拷贝。  
3. 组件库调高度时岛保持展开且高度即时变化。  
4. 移出岛收拢符合设计规范；组件库编排/编辑例外。  
5. 无阻断性崩溃；Hook fail-open 仍成立。  
6. 深色顶栏场景走查通过（见设计规范）。

---

## 19. 开源与内测合规备忘

- 基线：**GPL v3**；修改版保留 LICENSE 与版权声明。  
- **内测**：向指定测试者分发时，准备源码 tarball 或私有 git 只读权限。  
- 专有 AhaKey 模块：建议独立目录 + 清晰边界，便于未来合规评审。  
- 上游：通用 Agent 修复可考虑 PR 回 `open-vibe-island`。

---

## 20. 修订记录

| 版本 | 日期 | 说明 |
|------|------|------|
| 1.0 | 2026-05-16 | 内测首版 PRD；对齐当前 fork 实现与双层状态机 |
