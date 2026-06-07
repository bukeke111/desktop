# AhaKey VibeBar 界面设计规范

**文档版本**：1.0（内测）  
**适用范围**：基于 `open-vibe-island` fork 的 **AhaKey VibeBar** — 闭岛（紧凑态）、展开岛（Sessions / Virtual Keyboard / Widget Board）、设置内预览。  
**产品需求**：[vibebar-prd.md](./vibebar-prd.md)  
**上游参考**：[AhaKeyNotchSmoke ExpandedIslandDesignSpec](../../AhaKeyNotchSmokeSPM/Docs/ExpandedIslandDesignSpec.md) v2.4（AhaKey 四模块展开布局）  
**实现对照**（本仓库）：

| 模块 | 路径 |
|------|------|
| 窗口尺寸 | `Sources/OpenIslandApp/OverlayPanelController.swift` |
| 开闭岛 / 悬停 | `Sources/OpenIslandApp/OverlayUICoordinator.swift`、`OverlayPanelController` |
| 岛 UI | `Sources/OpenIslandApp/Views/IslandPanelView.swift` |
| 设计 Token | `Sources/OpenIslandApp/MacOSVibeBarDesignSystem.swift` |
| 布局常量 | `Sources/OpenIslandApp/IslandChromeMetrics.swift` |
| 虚拟键盘 | `Sources/OpenIslandApp/Views/ExpandedIslandVirtualKeyboardView.swift` |
| 组件看板 | `Sources/OpenIslandApp/Views/ExpandedIslandWidgetBoardView.swift` |
| 设置 | `Sources/OpenIslandApp/Views/SettingsView.swift` |

**原则**：macOS 原生、半透明材质、克制动效、状态清晰；**验收以本仓库代码 + 同机截图走查为准**，不与 Web/CSS 机械等价。

---

## 0. 文档结构

| 章 | 内容 |
|----|------|
| §1 | 设计原则与 Token 体系 |
| §2 | 闭岛（紧凑态） |
| §3 | 展开岛 · 通用 chrome |
| §4 | 展开 · Sessions |
| §5 | 展开 · Virtual Keyboard |
| §6 | 展开 · Widget Board |
| §7 | 状态色与语义 |
| §8 | 字体与间距 |
| §9 | 动效与交互 |
| §10 | 设置界面 |
| §11 | 无障碍与系统设置 |
| §12 | 验收清单（内测） |

---

## 1. 设计原则与 Token 体系

### 1.1 关键词

macOS 原生 · 轻量悬浮 · 半透明 · 克制动效 · 状态清晰 · 深色顶栏优先。

V1 **不做**：厚重 3D、网页卡片感、满屏高饱和游戏 UI（游戏化留 V2）。

### 1.2 工程 Token（权威）

实现 **必须优先** 使用 `MacOSVibeBarDesignSystem` 与 `IslandChromeMetrics`，勿在视图内硬编码相近色值。

#### 1.2.1 表面与描边（`MacOSVibeBarDesignSystem`）

| Token | 用途 | 近似值 |
|-------|------|--------|
| `fillColor` | 岛体填充 | rgb(7,9,11) |
| `surfaceElevated` | 抬升区域 | rgb(12,16,20) |
| `surfaceCard` | 小组件卡片 | rgb(17,22,27) |
| `strokeColor` | 描边 | white 8% |
| `strongStrokeColor` | 强调描边 | white 14% |
| `dividerColor` | 分隔 | white 7% |
| `shadowColor` | 阴影 | black 42% |

#### 1.2.2 文字色

| Token | 用途 |
|-------|------|
| `primaryTextColor` | 主文案 |
| `secondaryTextColor` | 次要 |
| `tertiaryTextColor` | 辅助 / 占位 |
| `accentColor` | 强调、链接、环图 |
| `warningColor` | 审批、注意 |

#### 1.2.3 布局 chrome（`IslandChromeMetrics`）

| 常量 | 值 | 说明 |
|------|-----|------|
| `openedShadowHorizontalInset` | 18 | 窗口水平阴影内边距 |
| `openedShadowBottomInset` | 22 | 窗口底部 |
| `closedShadowHorizontalInset` | 12 | 闭岛 |
| `closedShadowBottomInset` | 14 | 闭岛 |
| `closedHoverScale` | **1.028** | 闭岛 hover 缩放 |
| `expandedIslandComponentSpacing` | **10** | 展开体块间距 / 组件网格缝 |
| `expandedIslandWidgetBoardChromeHeight` | **52** | 模式切换器等上方 chrome（面板计高） |

#### 1.2.4 产品语义色（PRD → 实现映射）

设计稿中的 `--vb-*` 仅作参考；实现映射建议：

| 语义 | 建议映射 |
|------|----------|
| Listening / Transcribing | `accentColor` |
| Running / Success | `accentColor` 或 green 系统色 |
| Waiting Approval | `warningColor` |
| Failed | `Color.red` opacity ~0.9 |
| Idle | `secondaryTextColor` |

### 1.3 面板宽度（`OverlayPanelController`）

| 变量 | 公式 |
|------|------|
| `openedPanelWidthFactor` | 0.46 × 屏宽 |
| `minimumOpenedPanelWidth` | 680 pt |
| `maximumOpenedPanelWidth` | 740 pt |
| 内容水平 padding | `openedContentWidthPadding` = 28 |

### 1.4 面板高度（按展开模式）

| 模式 | 计高逻辑 |
|------|----------|
| widgets | `expandedWidgetBoardMinHeightPoints` + 52 |
| virtualKeyboard | `measuredVirtualKeyboardContentHeight`（SwiftUI 测量）+ 52；首帧 fallback **288** + 52 |
| sessions | 按可见 session 行高累加，cap 560；通知模式用 `measuredNotificationContentHeight` + 28 |
| empty | `openedEmptyStateHeight` = 108 |

---

## 2. 闭岛（紧凑态）

### 2.1 结构

- `NotchShape` 顶圆角 / 底圆角：`closedTopRadius` / `closedBottomRadius`（见 `NotchShape`）。
- 左 / 右：session 指示；中：`ClosedIslandVoiceInputCapsuleView`（可选，外接屏等布局）。
- 静息：黑色岛体；`showsIdleEdgeWhenCollapsed` 时边缘细条。

### 2.2 尺寸（与 AhaKey DesignSpec §7 对齐）

| 属性 | 规范 |
|------|------|
| 外宽 | 以 `NSScreen.notchSize.width` 为锚，session 扩展时变宽 |
| 外高 | `islandClosedHeight`（屏扩展） |
| 语音胶囊 | 随 `ClosedIslandVoiceInputPhase` 扩展宽度 |
| 圆角 | 连续圆角 / 胶囊语义 |

### 2.3 语音胶囊

| Phase | 视觉 |
|-------|------|
| idle | 默认胶囊 |
| listening | `VoiceRippleRingsView` 涟漪 |
| awaitingResponse | 等待响应态（无涟漪） |

### 2.4 交互（与实现对齐）

| 行为 | 参数 | 代码 |
|------|------|------|
| 悬停命中扩展 | inset **dx: -20, dy: -10** | `OverlayPanelController` |
| 悬停展开延迟 | **0.15s** | `AppModel.hoverOpenDelay` |
| 移出撤销计时宽限 | **0.1s** | `hoverCancelGracePeriod` |
| 闭岛 hover 缩放 | **1.028**，anchor top | `IslandChromeMetrics` + `IslandPanelView` |
| 移出展开区收岛 | 是 | `handlePointerExitedIslandSurface` |
| 组件库编排 / 编辑 | **不收岛** | `settingsWidgetLibraryArrangeSessionActive` |

### 2.5 禁止（闭岛）

复杂卡片、分组按钮 chrome、外框分割线（保持极简）。

---

## 3. 展开岛 · 通用 Chrome

### 3.1 纵向结构

```text
┌─────────────────────────────────────┐
│ Header（固定 closedNotchHeight）      │  设备名 / 用量 / 控制钮
├─────────────────────────────────────┤
│ 可选：安装 Hook 提示                  │
│ 可选：模式 Segmented（sessions|VK|widgets）│
├─────────────────────────────────────┤
│ Body（三选一）                        │
└─────────────────────────────────────┘
```

- 水平 padding：展开内容约 **18pt**（`openedContent`）。
- 块间距：**10pt**（`expandedIslandComponentSpacing`）。

### 3.2 Header

| 元素 | 规范 |
|------|------|
| 主标题 | `expandedIslandDeviceDisplayName`；空则 **AhaKey** |
| 控制钮 | 静音、设置、退出；圆形底 white 8%，图标 10pt semibold |
| 高度 | 与 `closedNotchHeight` 一致 |

### 3.3 模式切换器

- 样式：`pickerStyle(.segmented)`。
- 三项：Sessions / Keyboard（虚拟键盘）/ Widgets。
- 通知 / 强制 session 时隐藏（`showsExpandedIslandBodyModeToggle`）。

### 3.4 窗口与 SwiftUI 动画

- 窗口尺寸：**AppKit 瞬时 setFrame**；视觉过渡靠 SwiftUI `notchStatus` 动画。
- 开岛 / 关岛曲线：与 `IslandPanelView` `openAnimation` / `closeAnimation` 一致（spring ~0.42/0.8，close smooth ~0.3s）。

---

## 4. 展开 · Sessions

### 4.1 列表

- 行组件：`IslandSessionRow`。
- 最大列表高度：**560pt**（与 `OverlayPanelController.maxSessionListHeight` 一致）。
- 通知模式：无 ScrollView，GeometryReader 测量高度。

### 4.2 审批 / 问答 / 完成

- 通知展开：单 session + 可选「显示全部 N 个会话」。
- 审批区：内联卡片（V1）；虚拟拨杆（P0.5，待 UI）。
- 完成卡：自动收起策略见 `IslandSurface.autoDismissesWhenPresentedAsNotification`。

### 4.3 Session 行视觉

- 相位色：`AppModel.statusColor(for:)`，默认 hex 见 `defaultStatusColors`。
- 行高：动态估算（`estimatedIslandRowHeight`）。

---

## 5. 展开 · Virtual Keyboard

### 5.1 布局（自上而下）

| 区块 | 规范 |
|------|------|
| 语音历史区 | `ScrollView` + `LazyVStack`，**maxHeight 168pt**，圆角 10，底 fill white 6%，描边 white 8% |
| 提示文案 | 11pt，white 38% opacity |
| Quick Pad | 4 列等分卡片，**高度 96pt**，圆角 **12** |
| 工具栏 | Copy（prominent）、Clear（bordered）、设置（borderless） |

### 5.2 语音历史

| 状态 | UI |
|------|-----|
| 空 | `virtualKeyboard.voiceHistoryEmpty` |
| 历史行 | 13pt 正文 + 时间（`.time` style）10pt |
| Live | 绿点 6pt + 斜体；空 live 显示 `voiceListeningPlaceholder` |
| 滚动 | 新内容滚到底（anchor `vk-voice-live-anchor`） |

### 5.3 Quick Pad（AhaKey 四模块对齐）

| 模块 | SF Symbol | 插入 |
|------|-----------|------|
| VoiceAgent | waveform | `\t` |
| Device | battery.75percent | `/` |
| Approve | checkmark.circle | `./` |
| OLED | rectangle.inset.filled | `\n` |

- 按键音：`virtualKeyboardSoundEnabled` → `NSSound.beep()`。

### 5.4 拷贝 / 清空

- 拷贝：历史文本 + live（`\n\n` 分隔）→ 剪贴板。
- **不**注入其他 App 按键（V1 声明）。

### 5.5 面板高度

- `VirtualKeyboardBodyHeightKey` → `measuredVirtualKeyboardContentHeight` → `refreshOverlayPlacementIfVisible`（Δ≥2pt）。

---

## 6. 展开 · Widget Board

### 6.1 画布

- 背景：圆角 **14**，black 35%。
- 网格：**7 × 4** 单元；`ExpandedIslandWidgetGrid`。
- 最小占位：1×1 格；拖拽吸附；碰撞解析 `ExpandedIslandWidgetLayoutResolver`。

### 6.2 编辑态

| 标志 | 效果 |
|------|------|
| `settingsWidgetLibraryBoardEditingActive` && 岛 opened | `expandedIslandWidgetArrangeMode` = true |
| arrange | 网格线 overlay、jiggle、`minus.circle.fill` 角标、可拖拽 |
| 非 arrange | 静态展示，无减号 |

### 6.3 Jiggle 参数（`WidgetArrangeShell`）

- `TimelineView` 60fps（仅 arrange）。
- 旋转 ±~2.6° + 位移 ~2pt 量级；相位由 widget `id` 派生。

### 6.4 组件卡片

- 内边距 10；圆角 14；`surfaceCard` 92% + `strokeColor`。
- 类型：系统环图、笔记本、二进制点阵、快捷方式、剪贴板、时间进度（stub）。

### 6.5 看板高度

- `frame(minHeight: expandedWidgetBoardMinHeightPoints)`。
- 设置滑块 **220–560**，步进 10，**实时** 写 `expandedWidgetBoardMinHeightPoints`。

---

## 7. 状态色与语义

| 状态 | 色 | 闭岛 / 展开 |
|------|-----|-------------|
| Idle | secondary | 静息 |
| Listening | accent + 涟漪 | 胶囊 / VK live |
| Running | running 相位色 | 列表 |
| Waiting Approval | warning / attention | 通知 |
| Waiting Answer | 同 attention | 问答 UI |
| Success | running 色系 / 完成卡 | 通知 |
| Failed | red 点缀 | 短文案 |

---

## 8. 字体与间距

### 8.1 字体族

**SF Pro Text**（系统 `.system`）；数字可用 `.rounded` / monospaced。

### 8.2 字号表（内测实现）

| 用途 | 字号 | 字重 |
|------|------|------|
| VK 正文 / 历史 | 13 | regular |
| VK 提示 | 11 | regular |
| Quick Pad 标题 | 11 | semibold |
| Quick Pad 图标 | 22 | semibold |
| Header 控制图标 | 10 | semibold |
| 设置 Form 标签 | 系统默认 | — |
| Session 行 | 见 `IslandSessionRow` | — |

### 8.3 AhaKey 展开基准（长期对齐 smoke）

当合并 AhaKey 三栏展开布局时，参考 smoke spec：

| Token | 基准（宽 740） |
|-------|----------------|
| Title | 32pt Bold |
| Module | 17pt Semibold |
| Section Gap | 28pt |
| 外圆角 | 40pt（scale 后 clamp） |

当前 fork 以 **Open Island 会话 + VK + Widget** 为准；smoke 三栏为品牌目标态。

### 8.4 间距

| Token | 值 |
|-------|-----|
| 展开块间距 | 10 |
| VK 内 VStack | 10 |
| Quick Pad 列间距 | 10 |
| 历史区内行间距 | 10 |
| 历史 padding | 10 |

---

## 9. 动效与交互

### 9.1 时长建议

| 动效 | 时长 |
|------|------|
| Idle ↔ Opened | 180–260ms spring |
| 状态 crossfade | 120–180ms |
| 语音滚底 | 200ms easeOut |
| Jiggle | 连续；编辑结束即停 |

### 9.2 打扰策略

| 场景 | 策略 |
|------|------|
| 普通 session 更新 | 不弹窗，只更新 |
| 审批 / 问答 | 通知展开 |
| 成功 | 轻反馈，可自动收起 |
| 组件库设置页 | 保持展开；pointer exit 不收岛 |

### 9.3 Reduce Motion

- `accessibilityReduceMotion` 为 true 时：**关闭** jiggle 旋转/位移（待实现时必验）。
- 保留必要状态色变化。

---

## 10. 设置界面

### 10.1 结构

- `NavigationSplitView`：侧栏 180–240pt；详情 Form grouped。
- 深色：`.preferredColorScheme(.dark)`。

### 10.2 通用 · 设备名

```text
[ 设备名称 label ]  —— Spacer —— [ TextField 右对齐 · 自适应宽度 ]
```

- 占位：`expandedIsland.brandName`（AhaKey）。
- 校验：最长 32 字符（`AppModel` normalize）。

### 10.3 高级 · 组件库

- **编辑** `bordered`；编辑中 disabled。
- **保存** `borderedProminent`；非编辑 disabled。
- 滑块实时高度 + footer 说明。

### 10.4 高级 · 虚拟键盘

- 侧栏项显示名：**虚拟键盘**（`settings.sidebar.advancedVirtualKeyboard`）。
- 子导航：Hotkeys 占位 | Virtual Keyboard 设置（按键音）。

---

## 11. 无障碍与系统设置

| 系统设置 | 要求 |
|----------|------|
| Reduce Transparency | 材质降级仍可读 |
| Reduce Motion | 见 §9.3 |
| Increase Contrast | 描边不低于 `strokeColor` |
| VoiceOver | Quick Pad、编辑/保存、Copy 需 accessibilityLabel |

---

## 12. 内测验收清单

### 12.1 闭岛

- [ ] 刘海屏 / 外接屏顶栏位置正确  
- [ ] hover 0.15s 展开，移出收岛  
- [ ] hover scale 1.028  
- [ ] 语音 demo / STT 阶段胶囊正确  

### 12.2 展开 · 通用

- [ ] 宽 680–740 随屏缩放  
- [ ] 三模式切换持久化  
- [ ] 设备名显示与设置一致  

### 12.3 Virtual Keyboard

- [ ] 历史滚动、live 绿点、滚底  
- [ ] Copy / Clear  
- [ ] 高度随内容收缩，无大块留白  
- [ ] Quick Pad 四键与音效开关  

### 12.4 Widget Board

- [ ] 仅编辑态 jiggle + 减号 + 拖拽  
- [ ] 保存后停止摇晃、减号消失  
- [ ] 高度滑块实时、岛保持展开  
- [ ] 布局持久化，无重叠  

### 12.5 设置

- [ ] 设备名右对齐自适应  
- [ ] 高级侧栏「虚拟键盘」命名  
- [ ] 离开组件库 Tab 退出编辑态  

### 12.6 性能

- [ ] 编辑态外 CPU 可接受；关闭编辑停止 TimelineView  

---

## 13. 修订记录

| 版本 | 日期 | 说明 |
|------|------|------|
| 1.0 | 2026-05-16 | 内测首版；对齐 open-vibe-island 当前实现与 AhaKey smoke v2.4 |
