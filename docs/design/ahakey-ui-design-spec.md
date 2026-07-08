# AhaKey Studio · 统一 UI 设计规范

> **版本：** 1.0（合并基准版）  
> **适用范围：** AhaKey macOS 客户端全部 UI，含主 App 与 VibeBar 灵动岛  
> **权威来源：**
> - 主 App：`bukeke111/desktop` `my-branch` → `ahakey-design-spec.md` + `AhaKeyDesignSystem.swift`
> - VibeBar：`bukeke111/vibebar1.0` + `mac-vibebar-design-system.md`

---

## 1. 产品界面架构

AhaKey macOS 由两个独立视觉层组成，不得混用 token：

| 层级 | 角色 | 设计关键词 | 用户心智 |
|------|------|-----------|----------|
| **VibeBar** | 能力导航岛 | 黑色胶囊、低打扰、一键跳转 | 「我能从这里进 Voice / 审批 / OLED」 |
| **Studio** | 配置工作台 | 浅色卡片、侧栏导航、Inspector | 「我在这里深度配置和管理」 |

**混合合并规则：**
- VibeBar：以 `vibebar1.0` 设计为准（能力入口命名与布局）
- Studio：保留协作者已有功能，视觉与布局以 `my-branch` 为准
- 状态数据：`VibeBarBridge` 实时绑定保留，以角标/副标题呈现，不取代能力入口主文案

---

## 2. 全局设计原则

| 原则 | 说明 |
|------|------|
| 单一事实来源 | 产品名、试用状态 → 顶栏左侧；设备状态 → 顶栏中部；侧栏只做导航 |
| 层级用色不用阴影 | Studio 主壳用 `bg-card` + 1px `border` 分区 |
| 语义优先于实现 | 文案面向「场景 / 软件 / 批准方式」 |
| 深浅色一等公民 | 所有色来自 token；支持 `light / dark` |
| 能力入口优先于状态监控 | VibeBar 主文案是能力名，状态作次级角标 |
| 低打扰高可见 | 默认收起；悬停、热区、异常、录音时展开 |

---

## 3. VibeBar 灵动岛规范

### 3.1 设计定位

```
Capability Navigation Island（能力导航岛）
≠ Status Monitor HUD（纯状态监控）
```

### 3.2 收起态（Compact）

| 位置 | 内容 | 图标 | 颜色 |
|------|------|------|------|
| 左侧 | `AhaKey`（未连接 `—`） | `keyboard` / `keyboard.fill` | cyan / secondary |
| 右侧 | `Voice` | `mic.fill` / `mic.slash` | green / red / secondary |

- 字号 12pt Semibold，内边距水平 8pt / 垂直 3pt
- 热区：顶部居中 440×58pt

### 3.3 展开态（Expanded）

- 面板宽度 420pt
- 标题：`AhaKey Island`；副标题：动态设备名或 Connected/Disconnected
- 四格：**VoiceAgent / Device / Approve / OLED**（必须可点击跳转）

| Tile | 图标 | 跳转 | 状态角标 |
|------|------|------|----------|
| VoiceAgent | waveform | Studio Voice Agent | Ready |
| Device | battery.75percent | 设备信息 | 电量 % / Off |
| Approve | checkmark.circle | 拨杆设置 | Auto / Ask |
| OLED | rectangle.inset.filled | OLED 管理 | Ready |

### 3.4 VibeBar 颜色 Token

| Token | 色值 |
|-------|------|
| island.black | #000000 |
| island.blackElevated | #050505 |
| text.primary | #FFFFFF |
| text.secondary | rgba(255,255,255,0.64) |
| fill.soft | rgba(255,255,255,0.08) |
| accent.voice | #BF5AF2 |
| accent.success | #30D158 |
| accent.warning | #FFD60A |
| accent.error | #FF453A |

### 3.5 交互状态机

- 悬停紧凑条 → 展开
- 鼠标离开展开区 → 450ms 后收起
- 点击 chevron.up → 立即收起

---

## 4. AhaKey Studio 主 App 规范

详见 `my-branch` 的 `ahakey-design-spec.md` 与 `AhaKeyDesignSystem.swift`。

### 4.1 页面骨架

顶栏（品牌 | 状态 | 操作）+ 侧栏 + 画布/Inspector + 底栏状态条

### 4.2 双工作台模式

| 模式 | 标识 | 用途 |
|------|------|------|
| IDE 工作台 | classic | 协作者完整 AhaKeyStudioView |
| Agent 工作台 | newWorkbench | AhaKeyWorkbenchView 新布局 |

### 4.3 核心 Token（SwiftUI）

- 圆角：sm 8 / md 10 / lg 12 / pill 999
- 间距：shell 5 / page 24 / panel 14
- 主色：`#0a84ff`；成功：`#34c759`

---

## 5. VibeBar ↔ Studio 导航映射

| VibeBar 入口 | Studio 目标 |
|-------------|-------------|
| VoiceAgent | Cloud Account / Voice Agent 面板 |
| Device | 设备信息 Sheet |
| Approve | Inspector 拨杆（toggleSwitch） |
| OLED | Inspector LCD 屏幕（oledDisplay） |
| Voice（紧凑右） | Inspector 语音键（key1） |

---

## 6. 代码映射

| 概念 | 文件 |
|------|------|
| VibeBar 视图 | `vibebar/Sources/VibeBar/VibeBarViews.swift` |
| VibeBar Token | `vibebar/Sources/VibeBar/VibeBarDesignTokens.swift` |
| VibeBar 状态 | `vibebar/Sources/VibeBar/VibeBarState.swift` |
| BLE 绑定 | `ahakeyconfig-mac/Sources/Utilities/VibeBarBridge.swift` |
| Studio 导航 | `ahakeyconfig-mac/Sources/Utilities/StudioNavigationRouter.swift` |
| 设计系统 | `ahakeyconfig-mac/Sources/AhaKeyConfigUI/AhaKeyDesignSystem.swift` |

---

## 7. 合并验收清单

**VibeBar：**
- [ ] 收起左：AhaKey（非电量）
- [ ] 收起右：Voice（非 Auto/Ask）
- [ ] 展开四格：VoiceAgent / Device / Approve / OLED
- [ ] 每格可点击并跳转 Studio
- [ ] Device/Approve 角标显示实时状态

**Studio：**
- [ ] 顶栏三列布局
- [ ] 可切换 IDE / Agent 双工作台（阶段二）
- [ ] 深浅色切换可用（阶段二）

---

## 8. 相关文档

- `mac-vibebar-design-system.md` — VibeBar 细节补充
- `ahakey-design-spec.md` — Studio 组件与 HTML 原型对照
