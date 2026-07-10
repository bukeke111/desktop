# Changelog

## v0.2.0 — 2026-07-11

VibeBar 灵动岛 Settings 与用户中心一轮产品化更新：信息架构分层、低频选项折叠、账户页视觉升级，以及组件库二级设置。

### 用户中心

- 侧栏用户卡进入整页用户中心（登录 / 资料 / 额度 / 充值 / 兑换），与通用设置解耦。
- Profile Hero：头像、欢迎/脱敏手机号、已登录状态点。
- 登录卡：深色输入框、主次按钮层级；账户卡：资料分行、日/周/月三列额度、退出弱化危险样式。
- 订阅套餐卡片化、支付二维码区统一容器；AhaType 收成附属卡。
- 文档：`docs/user-center.md`。

### 灵动岛 Settings IA

- 三分段：**常驻岛 | 展开岛 | 通用**；系统级选项迁入通用。
- 常驻岛：预览内状态切换、布局（左/右槽）、灯条与尺寸。
- 展开岛：组件库入口、交互、个性化（焕肤入口常开）。
- **低频选项默认折叠**：常驻岛「更多外观」、展开岛「交互与更多」、通用「更多通用」；焕肤不折叠。
- 侧栏品牌头去掉 logo，仅保留「AhaKey Studio」文案。

### 组件库与模块设置

- 组件库管理展开岛模块显隐与顺序。
- 四键键帽 / OLED Pet 二级设置页（外观、映射、皮肤、动画、状态覆盖等）。
- 展开岛命令中心按启用模块渲染。

### 稳定性

- 修复主窗口关闭后 VibeBar「设置」无法再打开主窗：`openWindow` 注册到 `AppDelegate`。

### 仓库

- 界面开发分支：`ui/develop`（由原 `integrate/keke-vibebar-ui` 改名）。
- 版本说明：`docs/versioning.md`。

## v0.1.1-alpha — 2026-05-03

macOS 客户端从 baseline 迁入阶段进入活跃功能开发期。本版本主要新增 Voice Agent 体系、飞书集成与 Agent 工作台。

### macOS — Voice Agent 体系

- 新增 `VoiceAgent` Swift 模块，分 `Core` / `Agents` / `Networking` / `Runner` / `Integrations` 五个子模块。
- Supervisor + sub-agent 编排：`VoiceAgentOrchestrator`、`VoiceSubAgent`、`VoiceAgentRunner`、`VoiceAgentRunState`。
- 结构化工具调用与独立记忆：`VoiceAgentTool`、`VoiceAgentMemory`、`VoiceAgentMessage`、`JSONValue`。
- 并发与生命周期：`ConcurrencyLimiter`、`VoiceAgentLiveSession` 可执行目标。
- OpenAI 协议兼容客户端：`LLMClient` + `OpenAIProtocol`，新增 `LLMConfigView`（模型 / endpoint / key 配置）。
- 跨次启动会话保留：`VoiceAgentSessionStore`、`VoiceAssistantModel`。

### macOS — 飞书 / Lark 集成

- 新增 `FeishuClient`、`FeishuTools`、`FeishuSubAgentFactory`：通过 `lark-cli` 以用户自己的身份发消息和查联系人，App 不存储飞书凭证。
- 联系人本地别名解析（`FeishuContactBook`）：sub-agent 可把"智能助手"等名字解析成 `open_id` / `user_id` / `chat_id` / `email`。
- 新增配置入口 `FeishuSetupView` 与 `FeishuContactsConfigView`。
- 修复飞书登录错误。

### macOS — 工作台与 UI

- 双工作台：`AhaKeyRootWorkspaceView` 在 **IDE 工作台**（经典键位配置）与 **Agent 工作台**之间切换。
- 重写 `AhaKeyStudioView`；新增 `AhaKeyWorkbenchView`、`AhaKeyKeyConfigPageView`、`VoiceAgentWorkspaceView`。
- 新增浮动语音输入 `VoiceInputFloatingHUD`；`NativeSpeechTranscriptionService` 增强 push-to-talk 中继路由（修复 View 重建时按住状态丢失）。
- 统一引导 `UnifiedTypelessOnboardingView` + Onboarding 资源图。
- 设计系统：新增 `AhaKeyConfigUI` target 与 `AhaKeyDesignSystem`。
- 移除独立 `DeviceInfoView`（合并入工作台）。

### macOS — 构建与发布

- `Package.swift` 新增 `AhaKeyConfigUI`、`VoiceAgent`、`VoiceAgentLiveSession` target。
- 调整 `scripts/build.sh` / `scripts/build-debug.sh`，新增 `build.local.env.example`、`ensure-dev-signing.sh`、`open-xcode-preview.sh`、`package_dmg.sh`、`release_dmg.sh`。
- 新增设计原型与 UX review 文档（`docs/prototypes/ahakey-design-spec.md` 等）。

### 仓库

- 根 README 重写为产品 + 仓库混合型，新增 macOS Highlights 段。
- `platforms/macos/README.md` 同步更新当前状态。
- 新增 `.github/workflows/release.yml` 发布流程。

## v0.1.0 — 初始化 baseline

- 初始化 `AhakeyAI/desktop` 仓库结构。
- 导入 Windows 主客户端、BLE bridge、hook installer、speech 源码。
- 导入 macOS baseline 客户端到 `platforms/macos/client/`。
- 补充仓库级与平台级说明文档。
- 排除安装包、构建产物、预编译 DLL、本地配置与私钥文件。
