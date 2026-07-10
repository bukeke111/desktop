import SwiftUI
import VibeBar

/// 灵动岛 Settings 根容器：刘海配置 / 灵动岛配置 + 子路由。
struct AhaKeyDynamicIslandSettingsPane: View {
    @ObservedObject var state: VibeBarState
    @Binding var route: AhaKeyDynamicIslandSettingsRoute
    let brandName: String

    @State private var configSection: AhaKeyDynamicIslandConfigSection = .notchConfig
    @AppStorage(VibeBarIslandSoundSettings.mutedDefaultsKey) private var isIslandSoundMuted = false
    @AppStorage(VibeBarIslandAppearanceSettings.hoverExpandKey) private var hoverExpandEnabled = true

    var body: some View {
        ZStack(alignment: .topLeading) {
            Group {
                switch route {
                case .root:
                    rootContent
                case .componentLibrary:
                    componentLibraryPane
                case .agentSessions:
                    agentSessionsPane
                case .display:
                    displayPane
                case .sound:
                    soundPane
                }
            }

            if route != .root {
                backButton
            }
        }
    }

    private var rootContent: some View {
        ScrollView(.vertical, showsIndicators: true) {
            VStack(alignment: .leading, spacing: 20) {
                AhaKeyDynamicIslandSectionPicker(selection: $configSection)

                switch configSection {
                case .notchConfig:
                    AhaKeyIslandStatusConfigPane(state: state, route: $route, brandName: brandName)
                case .islandConfig:
                    AhaKeyIslandBehaviorConfigPane(route: $route, brandName: brandName)
                }
            }
            .padding(.horizontal, AhakeySettingsTheme.contentPadding)
            .padding(.top, 20)
            .padding(.bottom, 28)
        }
    }

    private var displayPane: some View {
        AhakeyWrappedSettingsPane(title: "显示", brandName: brandName) {
            AhakeySettingsCard(sectionTitle: "灵动岛显示") {
                AhakeySettingsToggleRow(
                    title: "悬停时展开",
                    subtitle: "鼠标移到顶部胶囊时自动展开面板",
                    isOn: $hoverExpandEnabled
                )
            }

            AhakeySettingsCard(sectionTitle: "信息密度") {
                placeholderRow(
                    title: "紧凑模式",
                    detail: "收起态仅保留核心状态与右槽内容，后续版本可配置。"
                )
            }
        }
    }

    private var soundPane: some View {
        AhakeyWrappedSettingsPane(title: "声音", brandName: brandName) {
            AhakeySettingsCard(sectionTitle: "提示音") {
                AhakeySettingsToggleRow(
                    title: "展开/收起音效",
                    subtitle: "灵动岛展开或收起时播放系统提示音",
                    isOn: Binding(
                        get: { !isIslandSoundMuted },
                        set: { enabled in
                            isIslandSoundMuted = !enabled
                            if enabled {
                                VibeBarIslandSoundSettings.playInteractionIfEnabled()
                            }
                        }
                    )
                )
            }
        }
    }

    private var componentLibraryPane: some View {
        AhakeyWrappedSettingsPane(title: "组件库", brandName: brandName) {
            AhakeySettingsCard(sectionTitle: "可用组件") {
                componentLibraryRow(icon: "keyboard", title: "设备状态", detail: "连接、电量与模式")
                AhakeySettingsCardDivider()
                componentLibraryRow(icon: "mic.fill", title: "语音", detail: "录音与听写状态")
                AhakeySettingsCardDivider()
                componentLibraryRow(icon: "brain.head.profile", title: "Agent", detail: "运行中 IDE 与会话摘要")
                AhakeySettingsCardDivider()
                componentLibraryRow(icon: "hand.raised", title: "批准", detail: "拨杆 Auto / Ask 状态")
            }

            Text("拖拽排序与自定义组件将在后续版本开放。")
                .font(.caption)
                .foregroundStyle(AhakeySettingsTheme.tertiaryText)
        }
    }

    private var agentSessionsPane: some View {
        AhakeyWrappedSettingsPane(title: "Agent 会话", brandName: brandName) {
            AhakeySettingsCard(sectionTitle: "活跃会话") {
                sessionPreviewRow(title: "Claude · editing", badge: "运行中", tint: .orange)
                AhakeySettingsCardDivider()
                sessionPreviewRow(title: "Cursor · composer", badge: "等待", tint: AhakeySettingsTheme.accentBlue)
                AhakeySettingsCardDivider()
                sessionPreviewRow(title: "Codex · terminal", badge: "空闲", tint: AhakeySettingsTheme.secondaryText)
            }

            AhakeySettingsCard(sectionTitle: "右槽计数") {
                Stepper(value: Binding(
                    get: { VibeBarIslandAppearanceSettings.previewSessionCount },
                    set: { VibeBarIslandAppearanceSettings.previewSessionCount = $0 }
                ), in: 1...9) {
                    HStack {
                        Text("预览会话数")
                            .font(AhakeySettingsTheme.rowTitleFont)
                            .foregroundStyle(AhakeySettingsTheme.primaryText)
                        Spacer()
                        Text("x\(VibeBarIslandAppearanceSettings.previewSessionCount)")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundStyle(AhakeySettingsTheme.secondaryText)
                    }
                }
                .padding(.horizontal, AhakeySettingsTheme.rowPaddingH)
                .padding(.vertical, 12)
            }
        }
    }

    private var backButton: some View {
        Button { route = .root } label: {
            Label("返回", systemImage: "chevron.left")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(AhakeySettingsTheme.secondaryText)
        }
        .buttonStyle(.plain)
        .padding(.leading, AhakeySettingsTheme.contentPadding)
        .padding(.top, 16)
    }

    private func placeholderRow(title: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(AhakeySettingsTheme.rowTitleFont)
                .foregroundStyle(AhakeySettingsTheme.primaryText)
            Text(detail)
                .font(AhakeySettingsTheme.rowSubtitleFont)
                .foregroundStyle(AhakeySettingsTheme.secondaryText)
        }
        .padding(.horizontal, AhakeySettingsTheme.rowPaddingH)
        .padding(.vertical, 12)
    }

    private func componentLibraryRow(icon: String, title: String, detail: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(AhakeySettingsTheme.secondaryText)
                .frame(width: 22)
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(AhakeySettingsTheme.rowTitleFont)
                    .foregroundStyle(AhakeySettingsTheme.primaryText)
                Text(detail)
                    .font(AhakeySettingsTheme.rowSubtitleFont)
                    .foregroundStyle(AhakeySettingsTheme.secondaryText)
            }
            Spacer()
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(Color.green.opacity(0.85))
        }
        .padding(.horizontal, AhakeySettingsTheme.rowPaddingH)
        .padding(.vertical, 12)
    }

    private func sessionPreviewRow(title: String, badge: String, tint: Color) -> some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(tint)
                .frame(width: 10, height: 10)
            Text(title)
                .font(AhakeySettingsTheme.rowTitleFont)
                .foregroundStyle(AhakeySettingsTheme.primaryText)
            Spacer()
            Text(badge)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(AhakeySettingsTheme.secondaryText)
        }
        .padding(.horizontal, AhakeySettingsTheme.rowPaddingH)
        .padding(.vertical, 12)
    }
}
