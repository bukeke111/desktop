# AhaKey VibeBar macOS 客户端开发说明

> 用途：给 Cursor / Claude Code / 前端开发者直接作为 React + Tailwind 高保真原型与首版实现说明。本文承接 `mac-vibebar-design-system.md`，将设计规范落到页面结构、组件清单、交互状态、数据模型和验收标准。

## 0. 项目基准

| 项目 | 说明 |
| --- | --- |
| 技术栈 | React + Tailwind |
| 目标平台 | macOS Desktop |
| 设计基准 | macOS 原生感 + iOS 16 Dynamic Island / Live Activities 体验 |
| 产品对象 | vibecoding 用户、多 Agent 编程工作流用户 |
| 设计配比 | 70% iOS 16 状态化设计语言 + 30% iOS 15 克制视觉语言 |

参考依据：AhaKey 当前定位是“配置台 + 监控站”，核心要解决 Agent 状态不可见、反馈缺失、配置复杂、交互弱的问题。AhaKey 面向 Claude / Cursor / Codex 等 AI coding workflow，并支持实体按键、BLE / USB、OLED、RGB 与自定义工作流。Apple Dynamic Island / Live Activities 的关键原则是黑色不透明背景、前景信息为主、展示实时任务状态，并强调 glanceable updates。

## 1. 产品设计目标

### 1.1 核心目标

把 AhaKey mac 端做成 vibecoding 的「桌面 AI 状态中枢」。用户不需要频繁切回 Cursor / Claude / Terminal，也能在 Mac 顶部看到：

- 当前有哪些 Agent 正在工作。
- 每个 Agent 处于什么状态。
- 是否需要用户审批。
- 是否正在语音输入。
- 是否可以用虚拟拨杆完成确认。
- 是否连接 AhaKey 硬件。

### 1.2 设计原则

1. **状态中心化**：所有正在发生的 Agent 状态优先展示在 VibeBar 和 Home，不把核心状态藏进设置页。
2. **配置边缘化**：设备配置、模型配置、快捷键配置放到二级页面，不干扰主工作流。
3. **低打扰、高可见**：VibeBar 默认只占用顶部极小空间，只有语音、审批、异常、完成时展开。
4. **软件模拟硬件**：无硬件用户也可以通过虚拟拨杆、虚拟按键、状态反馈体验 AhaKey 的核心价值。
5. **iOS 16 原生感**：使用黑色胶囊、柔和圆角、轻量模糊、平滑展开、紧凑信息密度，避免重工业风、复杂发光和 Web 感。

## 2. 视觉风格定义

### 2.1 风格关键词

```text
macOS Native / iOS 16 / Dynamic Island / Soft Minimal / Ambient AI / Status-first / Compact HUD
```

### 2.2 视觉方向

- 整体界面采用浅色 macOS 桌面应用风格。
- VibeBar 采用黑色 Dynamic Island 风格。
- 主界面负责管理，VibeBar 负责感知和即时交互。
- Home 是「AI 当前工作台」，不是普通 SaaS 仪表盘。

### 2.3 视觉禁区

不要做成：

- 游戏控制台重 UI。
- 强赛博霓虹风。
- 大面积玻璃拟态。
- 复杂金属质感。
- 过多渐变和投影。
- Web SaaS 仪表盘感。

## 3. Design Tokens

### 3.1 Colors

```ts
export const colors = {
  // Background
  bgApp: "#F5F5F7",
  bgSurface: "#FFFFFF",
  bgElevated: "#FBFBFD",
  bgSidebar: "#F2F2F5",

  // Dynamic Island / VibeBar
  islandBg: "#050505",
  islandBgHover: "#111111",
  islandBorder: "rgba(255,255,255,0.08)",

  // Text
  textPrimary: "#1D1D1F",
  textSecondary: "#6E6E73",
  textTertiary: "#A1A1A6",
  textInverse: "#FFFFFF",
  textInverseSecondary: "rgba(255,255,255,0.64)",

  // Brand / Accent
  accent: "#0A84FF",
  accentHover: "#0071E3",
  accentSoft: "rgba(10,132,255,0.12)",

  // Status
  success: "#30D158",
  warning: "#FFD60A",
  danger: "#FF453A",
  processing: "#64D2FF",
  idle: "#8E8E93",

  // Border
  borderDefault: "rgba(0,0,0,0.08)",
  borderStrong: "rgba(0,0,0,0.14)",

  // Overlay
  overlayDim: "rgba(0,0,0,0.24)"
};
```

### 3.2 Typography

使用 Apple 系字体优先。

```css
font-family: -apple-system, BlinkMacSystemFont, "SF Pro Display", "SF Pro Text", "Inter", sans-serif;
```

```ts
export const typography = {
  pageTitle: "text-[28px] leading-[36px] font-semibold tracking-[-0.02em]",
  sectionTitle: "text-[17px] leading-[24px] font-semibold",
  cardTitle: "text-[15px] leading-[22px] font-medium",
  body: "text-[14px] leading-[21px] font-normal",
  caption: "text-[12px] leading-[16px] font-normal",
  mini: "text-[11px] leading-[14px] font-medium",
  islandMain: "text-[13px] leading-[18px] font-medium",
  islandCaption: "text-[11px] leading-[14px] font-normal"
};
```

### 3.3 Radius

```ts
export const radius = {
  xs: "6px",
  sm: "8px",
  md: "12px",
  lg: "16px",
  xl: "20px",
  xxl: "28px",
  pill: "999px",
  island: "999px"
};
```

### 3.4 Shadow

```ts
export const shadows = {
  card: "0 1px 2px rgba(0,0,0,0.04), 0 8px 24px rgba(0,0,0,0.04)",
  elevated: "0 12px 40px rgba(0,0,0,0.10)",
  island: "0 8px 32px rgba(0,0,0,0.28)",
  popover: "0 16px 48px rgba(0,0,0,0.18)"
};
```

### 3.5 Spacing

使用 4px 基准。

```ts
export const spacing = {
  1: "4px",
  2: "8px",
  3: "12px",
  4: "16px",
  5: "20px",
  6: "24px",
  8: "32px",
  10: "40px",
  12: "48px"
};
```

### 3.6 Motion

```ts
export const motion = {
  fast: "150ms ease-out",
  normal: "220ms cubic-bezier(0.2, 0.8, 0.2, 1)",
  slow: "360ms cubic-bezier(0.2, 0.8, 0.2, 1)",
  spring: "cubic-bezier(0.34, 1.56, 0.64, 1)"
};
```

## 4. 页面结构树

```text
AhaKey Desktop App
├── AppShell
│   ├── TitleBar
│   │   ├── BrandLogo
│   │   ├── Greeting
│   │   └── DeviceStatusPill
│   │
│   ├── Sidebar
│   │   ├── Home
│   │   ├── VibeBar
│   │   ├── AI Skills
│   │   ├── Voice Input
│   │   ├── Device
│   │   └── Settings
│   │
│   ├── MainContent
│   │   ├── HomePage
│   │   ├── VibeBarPage
│   │   ├── AISkillsPage
│   │   ├── VoiceInputPage
│   │   ├── DevicePage
│   │   └── SettingsPage
│   │
│   └── GlobalFloatingLayer
│       ├── VibeBarIsland
│       ├── VoiceHUD
│       ├── ApprovalPopover
│       ├── Toast
│       └── VibeBuddy
```

## 5. 核心组件清单

### 5.1 Global

```text
AppShell
Sidebar
TitleBar
StatusPill
IconButton
PrimaryButton
SecondaryButton
SegmentedControl
Card
MiniCard
Popover
Toast
ProgressBar
EmptyState
```

### 5.2 VibeBar

```text
VibeBarIsland
VibeBarIdle
VibeBarActiveVoice
VibeBarProcessing
VibeBarDecision
VibeBarComplete
VibeBarError
Waveform
TranscriptPreview
AgentStatusTicker
VirtualToggleLever
ParticleBurst
VibeBuddyPixel
```

### 5.3 Agent

```text
AgentCard
AgentList
AgentProgressCard
AgentTimeline
AgentApprovalCard
AgentLogPreview
AgentDetailDrawer
```

### 5.4 Voice

```text
VoiceInputPanel
VoiceRecordButton
VoiceTranscriptCard
VoiceHistoryList
AIRewriteActionBar
```

### 5.5 Device

```text
DeviceOverviewCard
KeyboardCanvas
KeyMappingCard
LayerSwitch
KeyDetailPanel
BasicSettingsPanel
AdvancedSettingsAccordion
HardwareUpsellCard
```

### 5.6 AI Skills

```text
SkillCard
SkillGrid
CreateSkillCard
SkillHistoryList
QuickActionCard
FloatingAIWindowSettings
SkillStorePreview
```

## 6. 首页布局

### 6.1 Home 页面目标

Home 是「AI 当前工作台」，不是普通仪表盘。优先展示 Agent 当前状态、审批请求、语音入口、最近 Skill。

### 6.2 Home Layout

```text
HomePage
├── Header
│   ├── PageTitle: "Today’s Vibe"
│   ├── Subtitle: "3 agents running · 1 approval needed"
│   └── QuickAction: "Start Voice"
│
├── MainGrid
│   ├── LeftColumn 2/3
│   │   ├── CurrentAgentPanel
│   │   │   ├── ActiveAgentCard
│   │   │   ├── ProgressTimeline
│   │   │   └── ViewDetails
│   │   ├── ApprovalCenter
│   │   │   ├── PendingApprovalCard
│   │   │   ├── ApproveButton
│   │   │   └── RejectButton
│   │   └── RecentVoicePanel
│   │       ├── TranscriptPreview
│   │       └── RewriteActions
│   └── RightColumn 1/3
│       ├── VibeBarPreview
│       ├── DeviceStatusCard
│       ├── RecentSkills
│       └── FocusModeCard
```

### 6.3 Home 页面尺寸

```text
窗口推荐尺寸：1280 × 800
Sidebar 宽度：220px
TitleBar 高度：56px
Main Padding：24px
Grid Gap：20px
Card Radius：20px
```

## 7. VibeBar 核心布局

### 7.1 静息态 Idle

用途：常驻顶部，低打扰展示。

```text
VibeBarIdle
├── BuddyIcon
├── StatusText: "Ready"
└── TinyDeviceDot
```

```text
width: 180px
height: 36px
border-radius: 999px
position: fixed
top: 12px
left: 50%
transform: translateX(-50%)
background: #050505
```

### 7.2 激活态 Voice

用途：语音输入入口。

```text
VibeBarActiveVoice
├── BuddyIcon / MicIcon
├── Waveform
├── TranscriptPreview
└── StopButton
```

```text
width: 520px
height: 56px
```

### 7.3 处理态 Processing

用途：展示 Agent 正在工作。

```text
VibeBarProcessing
├── AgentAvatar
├── StatusText: "Cursor Agent is refactoring..."
├── ProgressBar
└── TimeEstimate
```

```text
width: 420px
height: 48px
```

### 7.4 决策态 Decision

用途：需要用户审批。

```text
VibeBarDecision
├── TopIsland
│   ├── WarningDot
│   ├── Text: "Approval needed"
│   └── AgentName
│
└── ApprovalPopover
    ├── TaskSummary
    ├── VirtualToggleLever
    └── SecondaryActions
```

ApprovalPopover：

```text
width: 360px
padding: 16px
border-radius: 24px
background: rgba(20,20,22,0.96)
```

### 7.5 完成态 Complete

```text
VibeBarComplete
├── SuccessIcon
├── Text: "Task completed"
└── ParticleBurst
```

2 秒后自动回到 Idle。

## 8. AI Skills 页面布局

```text
AISkillsPage
├── Header
│   ├── PageTitle: "AI Skills"
│   ├── Subtitle: "Reusable workflows for vibe coding"
│   └── CreateSkillButton
│
├── ContentGrid
│   ├── MySkillsSection
│   │   ├── SkillCard: Daily Report
│   │   ├── SkillCard: PR Summary
│   │   ├── SkillCard: Bug Analysis
│   │   └── SkillCard: Refactor Assistant
│   ├── CreateSkillSection
│   │   ├── SemanticCreateCard
│   │   ├── RecordWorkflowCard
│   │   └── PromptOrchestrationCard
│   └── SkillHistorySection
│       ├── RecentRunItem
│       ├── SuccessRate
│       └── UsageCount
```

## 9. Device 页面布局

```text
DevicePage
├── DeviceOverview
│   ├── DeviceName
│   ├── ConnectionType: BLE / USB
│   ├── Battery
│   └── FirmwareVersion
│
├── KeyboardMappingWorkspace
│   ├── KeyboardCanvas
│   │   ├── Key1
│   │   ├── Key2
│   │   ├── Key3
│   │   └── Key4
│   ├── LayerSwitch
│   │   ├── Mode A
│   │   ├── Mode B
│   │   └── Mode C
│   └── KeyDetailPanel
│       ├── CurrentAction
│       ├── AssignedSkill
│       └── TestButton
│
└── Configuration
    ├── BasicSettings
    └── AdvancedSettingsAccordion
```

## 10. 交互状态

### 10.1 Button

```text
default:
  bg: accent
  text: white
  shadow: none

hover:
  bg: accentHover
  transform: translateY(-1px)

active:
  transform: scale(0.98)

disabled:
  opacity: 0.4
  cursor: not-allowed

loading:
  show spinner
  disable click
```

### 10.2 Card

```text
default:
  bg: white
  border: rgba(0,0,0,0.08)

hover:
  bg: #FBFBFD
  border: rgba(0,0,0,0.12)

active:
  scale: 0.995

selected:
  border: #0A84FF
  bg: rgba(10,132,255,0.06)
```

### 10.3 VibeBar

```text
idle:
  compact black pill

hover:
  width +12px
  bg: #111111

active:
  expand width
  show waveform

processing:
  show progress bar
  subtle animated shimmer

decision:
  popover drops down
  warning dot pulses

complete:
  success color flash
  particle burst
  return idle

error:
  danger dot
  error text
  click to view detail
```

### 10.4 Virtual Lever

```text
default:
  knob on left
  label: "Slide to approve"

hover:
  track brightness +10%

dragging:
  knob follows pointer
  progress fill follows x

success:
  knob reaches right
  trigger approve callback
  show haptic-like animation

disabled:
  opacity 0.4
```

## 11. 数据模型建议

```ts
export type AgentStatus =
  | "idle"
  | "running"
  | "waiting_approval"
  | "completed"
  | "failed";

export interface AgentTask {
  id: string;
  agentName: string;
  appName: "Cursor" | "Claude" | "Codex" | "Terminal" | "Other";
  title: string;
  status: AgentStatus;
  progress: number;
  currentStep: string;
  model?: string;
  startedAt: string;
  requiresApproval?: boolean;
}

export type VibeBarMode =
  | "idle"
  | "voice"
  | "processing"
  | "decision"
  | "complete"
  | "error";

export interface VibeBarState {
  mode: VibeBarMode;
  activeTask?: AgentTask;
  transcript?: string;
  isHardwareConnected: boolean;
  deviceName?: string;
}
```

## 12. React + Tailwind 实现要求

### 12.1 推荐目录结构

```text
src/
├── app/
│   ├── App.tsx
│   └── routes.tsx
│
├── components/
│   ├── shell/
│   ├── vibe-bar/
│   ├── agent/
│   ├── voice/
│   ├── device/
│   ├── skills/
│   └── ui/
│
├── pages/
│   ├── HomePage.tsx
│   ├── VibeBarPage.tsx
│   ├── AISkillsPage.tsx
│   ├── VoiceInputPage.tsx
│   ├── DevicePage.tsx
│   └── SettingsPage.tsx
│
├── store/
│   ├── vibeBarStore.ts
│   ├── agentStore.ts
│   └── deviceStore.ts
│
├── tokens/
│   ├── colors.ts
│   ├── typography.ts
│   └── motion.ts
│
└── types/
    ├── agent.ts
    ├── device.ts
    └── vibeBar.ts
```

### 12.2 Tailwind 配置要求

在 `tailwind.config.js` 中扩展：

```js
theme: {
  extend: {
    colors: {
      app: "#F5F5F7",
      surface: "#FFFFFF",
      island: "#050505",
      accent: "#0A84FF",
      success: "#30D158",
      warning: "#FFD60A",
      danger: "#FF453A"
    },
    borderRadius: {
      card: "20px",
      island: "999px"
    },
    boxShadow: {
      card: "0 1px 2px rgba(0,0,0,0.04), 0 8px 24px rgba(0,0,0,0.04)",
      island: "0 8px 32px rgba(0,0,0,0.28)",
      popover: "0 16px 48px rgba(0,0,0,0.18)"
    },
    fontFamily: {
      sans: [
        "-apple-system",
        "BlinkMacSystemFont",
        "SF Pro Display",
        "SF Pro Text",
        "Inter",
        "sans-serif"
      ]
    }
  }
}
```

## 13. Cursor / Claude Code 开发任务 Prompt

可以直接粘贴：

```text
请基于 React + Tailwind 实现一个 macOS 桌面客户端高保真前端原型，产品名 AhaKey VibeBar。

目标：
这是一个面向 vibecoding 用户的 mac 端 AI 状态中心。核心功能是顶部 VibeBar 灵动岛，用于展示多 Agent 工作状态、语音输入、处理进度、审批请求和虚拟硬件拨杆。

请实现：
1. AppShell：左侧 Sidebar、顶部 TitleBar、主内容区、全局浮动 VibeBar。
2. HomePage：展示当前 Agent、审批中心、语音输入、最近 AI Skills、设备状态。
3. VibeBarIsland：支持 idle / voice / processing / decision / complete / error 六种状态。
4. VoiceHUD：展开态显示实时波形、转写预览、停止按钮。
5. ApprovalPopover：决策态向下弹出审批卡片，包含任务摘要和虚拟拨杆。
6. VirtualToggleLever：鼠标拖动从左到右完成 approve。
7. AISkillsPage：展示 My Skills、Create Skill、Skill History。
8. DevicePage：展示设备概览、4 键 × 3 模式键盘映射、基础设置、高级设置折叠区。
9. 使用 mock 数据，不接真实后端。
10. 所有组件必须可复用，代码结构清晰。

视觉要求：
- macOS / iOS 16 原生风格。
- 主界面浅色：#F5F5F7 背景，白色卡片。
- VibeBar 使用黑色胶囊：#050505。
- 字体使用 -apple-system / SF Pro。
- 卡片圆角 20px，VibeBar 圆角 999px。
- 动效柔和，使用 transition-all duration-200。
- 不要赛博霓虹，不要复杂渐变，不要重投影。

输出：
请直接生成完整 React + Tailwind 代码。
```

## 14. 第一版验收标准

V1 完成后必须达到：

```text
[ ] 顶部 VibeBar 能在 6 种状态间切换
[ ] Home 能看见当前 Agent 工作状态
[ ] Decision 状态能弹出虚拟拨杆
[ ] 虚拟拨杆拖动到右侧能触发 approve
[ ] Voice 状态有动态波形和转写区域
[ ] Device 页面能展示 4 个按键映射
[ ] AI Skills 页面能展示技能卡片和历史记录
[ ] 整体视觉接近 macOS / iOS 16 原生风格
[ ] 代码结构清晰，可继续接入真实数据
```
