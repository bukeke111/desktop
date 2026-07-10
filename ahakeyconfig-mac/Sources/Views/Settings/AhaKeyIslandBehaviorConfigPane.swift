import SwiftUI
import VibeBar

/// 灵动岛「灵动岛配置」：系统 / 语言 / 行为 / 尺寸 / 声音。
struct AhaKeyIslandBehaviorConfigPane: View {
    @Binding var route: AhaKeyDynamicIslandSettingsRoute
    let brandName: String

    @AppStorage(VibeBarIslandAppearanceSettings.hoverExpandKey) private var hoverExpandEnabled = true
    @AppStorage(VibeBarIslandAppearanceSettings.autoCollapseOnLeaveKey) private var autoCollapseOnLeave = true
    @AppStorage(VibeBarIslandAppearanceSettings.hapticFeedbackKey) private var hapticFeedbackEnabled = true
    @AppStorage(VibeBarIslandAppearanceSettings.suppressForegroundNotificationsKey) private var suppressForegroundNotifications = true
    @AppStorage(VibeBarIslandAppearanceSettings.replyInCompletionCardKey) private var replyInCompletionCard = true
    @AppStorage(VibeBarIslandSoundSettings.mutedDefaultsKey) private var isIslandSoundMuted = false
    @AppStorage(AhaKeyIslandAppSettings.showInDockKey) private var showInDock = true
    @AppStorage(AhaKeyIslandAppSettings.openAtLoginKey) private var openAtLogin = false

    @State private var preferredDisplay = VibeBarIslandAppearanceSettings.preferredDisplay
    @State private var languageMode = VibeBarIslandAppearanceSettings.languageMode
    @State private var islandWidth = VibeBarIslandAppearanceSettings.islandWidth
    @State private var hoverExpandDelayMs = Double(VibeBarIslandAppearanceSettings.hoverExpandDelayMs)

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("灵动岛配置")
                .font(AhakeySettingsTheme.pageTitleFont)
                .foregroundStyle(AhakeySettingsTheme.primaryText)

            systemSection
            languageSection
            behaviorSection
            sizeSection
            soundSection
            advancedSection
        }
        .onAppear(perform: reloadFromStorage)
        .onReceive(NotificationCenter.default.publisher(for: VibeBarIslandAppearanceSettings.appearanceDidChangeNotification)) { _ in
            reloadFromStorage()
        }
    }

    private var systemSection: some View {
        AhakeySettingsCard(sectionTitle: "系统") {
            AhakeySettingsToggleRow(
                title: "登录时打开",
                subtitle: nil,
                isOn: Binding(
                    get: { openAtLogin },
                    set: { enabled in
                        openAtLogin = enabled
                        AhaKeyIslandAppSettings.openAtLogin = enabled
                    }
                )
            )
            AhakeySettingsCardDivider()
            AhakeySettingsMenuRow(
                title: "显示器",
                selectionTitle: preferredDisplay.title
            ) {
                ForEach(VibeBarIslandAppearanceSettings.PreferredDisplay.allCases) { option in
                    Button(option.title) {
                        preferredDisplay = option
                        VibeBarIslandAppearanceSettings.preferredDisplay = option
                    }
                }
            }
        }
    }

    private var languageSection: some View {
        AhakeySettingsCard(sectionTitle: "语言") {
            AhakeySettingsMenuRow(
                title: "语言",
                selectionTitle: languageMode.title
            ) {
                ForEach(VibeBarIslandAppearanceSettings.LanguageMode.allCases) { option in
                    Button(option.title) {
                        languageMode = option
                        VibeBarIslandAppearanceSettings.languageMode = option
                    }
                }
            }
        }
    }

    private var behaviorSection: some View {
        AhakeySettingsCard(sectionTitle: "行为") {
            AhakeySettingsToggleRow(
                title: "悬停时展开",
                subtitle: nil,
                isOn: $hoverExpandEnabled
            )
            .onChange(of: hoverExpandEnabled) { _ in
                notifyAppearanceChanged()
            }

            AhakeySettingsCardDivider()
            AhakeySettingsToggleRow(
                title: "鼠标离开时自动收起",
                subtitle: nil,
                isOn: $autoCollapseOnLeave
            )
            .onChange(of: autoCollapseOnLeave) { _ in
                notifyAppearanceChanged()
            }

            AhakeySettingsCardDivider()
            AhakeySettingsToggleRow(
                title: "在 Dock 中显示图标",
                subtitle: nil,
                isOn: Binding(
                    get: { showInDock },
                    set: { enabled in
                        showInDock = enabled
                        AhaKeyIslandAppSettings.showInDock = enabled
                    }
                )
            )

            AhakeySettingsCardDivider()
            AhakeySettingsToggleRow(
                title: "悬停时震动反馈",
                subtitle: nil,
                isOn: $hapticFeedbackEnabled
            )
            .onChange(of: hapticFeedbackEnabled) { _ in
                notifyAppearanceChanged()
            }

            AhakeySettingsCardDivider()
            AhakeySettingsToggleRow(
                title: "在完成卡片中回复",
                subtitle: nil,
                isOn: $replyInCompletionCard
            )
            .onChange(of: replyInCompletionCard) { _ in
                notifyAppearanceChanged()
            }

            AhakeySettingsCardDivider()
            AhakeySettingsToggleRow(
                title: "前台会话不弹出通知",
                subtitle: nil,
                isOn: $suppressForegroundNotifications
            )
            .onChange(of: suppressForegroundNotifications) { _ in
                notifyAppearanceChanged()
            }
        }
    }

    private var sizeSection: some View {
        AhakeySettingsCard(sectionTitle: "尺寸与延迟") {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("灵动岛宽度")
                        .font(AhakeySettingsTheme.rowTitleFont)
                        .foregroundStyle(AhakeySettingsTheme.primaryText)
                    Spacer()
                    Text("\(Int(islandWidth)) pt")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(AhakeySettingsTheme.secondaryText)
                }
                Slider(
                    value: Binding(
                        get: { Double(islandWidth) },
                        set: { islandWidth = CGFloat($0) }
                    ),
                    in: 320...560,
                    step: 10
                )
                .onChange(of: islandWidth) { width in
                    VibeBarIslandAppearanceSettings.islandWidth = width
                }

                AhakeySettingsCardDivider()
                    .padding(.horizontal, -AhakeySettingsTheme.rowPaddingH)

                HStack {
                    Text("悬停展开延迟")
                        .font(AhakeySettingsTheme.rowTitleFont)
                        .foregroundStyle(AhakeySettingsTheme.primaryText)
                    Spacer()
                    Text(String(format: "%.1f s", hoverExpandDelayMs / 1000))
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(AhakeySettingsTheme.secondaryText)
                }
                Slider(value: $hoverExpandDelayMs, in: 200...2000, step: 100)
                    .onChange(of: hoverExpandDelayMs) { value in
                        VibeBarIslandAppearanceSettings.hoverExpandDelayMs = Int(value)
                    }
            }
            .padding(.horizontal, AhakeySettingsTheme.rowPaddingH)
            .padding(.vertical, 12)
        }
    }

    private var soundSection: some View {
        AhakeySettingsCard(sectionTitle: "声音") {
            AhakeySettingsToggleRow(
                title: "展开/收起音效",
                subtitle: nil,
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
            AhakeySettingsCardDivider()
            settingsLinkRow(route: .sound, title: "更多声音设置", subtitle: nil)
        }
    }

    private var advancedSection: some View {
        AhakeySettingsCard(sectionTitle: "高级") {
            settingsLinkRow(route: .display, title: "显示与布局", subtitle: "信息密度与展开面板细节")
            AhakeySettingsCardDivider()
            settingsLinkRow(route: .componentLibrary, title: "组件库", subtitle: "管理灵动岛可展示的组件模块")
            AhakeySettingsCardDivider()
            settingsLinkRow(route: .agentSessions, title: "Agent 会话", subtitle: "配置会话在胶囊中的展示规则")
        }
    }

    private func settingsLinkRow(
        route target: AhaKeyDynamicIslandSettingsRoute,
        title: String,
        subtitle: String?
    ) -> some View {
        Button { route = target } label: {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: subtitle == nil ? 0 : 3) {
                    Text(title)
                        .font(AhakeySettingsTheme.rowTitleFont)
                        .foregroundStyle(AhakeySettingsTheme.primaryText)
                    if let subtitle, !subtitle.isEmpty {
                        Text(subtitle)
                            .font(AhakeySettingsTheme.rowSubtitleFont)
                            .foregroundStyle(AhakeySettingsTheme.secondaryText)
                    }
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(AhakeySettingsTheme.tertiaryText)
            }
            .padding(.horizontal, AhakeySettingsTheme.rowPaddingH)
            .padding(.vertical, 12)
        }
        .buttonStyle(.plain)
    }

    private func reloadFromStorage() {
        preferredDisplay = VibeBarIslandAppearanceSettings.preferredDisplay
        languageMode = VibeBarIslandAppearanceSettings.languageMode
        islandWidth = VibeBarIslandAppearanceSettings.islandWidth
        hoverExpandDelayMs = Double(VibeBarIslandAppearanceSettings.hoverExpandDelayMs)
        openAtLogin = AhaKeyIslandAppSettings.openAtLogin
        showInDock = AhaKeyIslandAppSettings.showInDock
    }

    private func notifyAppearanceChanged() {
        NotificationCenter.default.post(
            name: VibeBarIslandAppearanceSettings.appearanceDidChangeNotification,
            object: nil
        )
    }
}
