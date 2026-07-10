import SwiftUI
import VibeBar

/// 灵动岛「刘海配置」主页：静息/空间/运行/等待态 + 刘海预览 + 右槽 + 更多设置。
struct AhaKeyIslandStatusConfigPane: View {
    @ObservedObject var state: VibeBarState
    @Binding var route: AhaKeyDynamicIslandSettingsRoute
    let brandName: String

    @State private var stateKind: VibeBarRestingStateKind = VibeBarIslandAppearanceSettings.editingStateKind
    @State private var rightSlot: VibeBarRightSlotDisplay = VibeBarIslandAppearanceSettings.rightSlot(for: .auto)
    @AppStorage(VibeBarIslandAppearanceSettings.previewSessionCountKey) private var previewSessionCount = 3
    @State private var islandWidth = VibeBarIslandAppearanceSettings.islandWidth

    private var previewModel: VibeBarCompactNotchModel {
        VibeBarIslandAppearanceSettings.previewModel(
            for: stateKind,
            rightSlot: rightSlot,
            sessionCount: previewSessionCount,
            deviceState: state
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(stateKind.configPageTitle)
                .font(AhakeySettingsTheme.pageTitleFont)
                .foregroundStyle(AhakeySettingsTheme.primaryText)

            AhaKeyIslandStateKindPicker(selection: $stateKind)

            AhaKeyIslandNotchPreview(model: previewModel, islandWidth: islandWidth)

            islandWidthSection

            rightSlotSection

            moreSettingsSection
        }
        .onAppear(perform: reloadFromStorage)
        .onChange(of: stateKind) { kind in
            VibeBarIslandAppearanceSettings.editingStateKind = kind
            reloadFromStorage()
            applyToLiveIsland()
        }
        .onChange(of: rightSlot) { _ in
            applyToLiveIsland()
        }
        .onChange(of: previewSessionCount) { _ in
            applyToLiveIsland()
        }
        .onReceive(NotificationCenter.default.publisher(for: VibeBarIslandAppearanceSettings.appearanceDidChangeNotification)) { _ in
            reloadFromStorage()
        }
    }

    private var islandWidthSection: some View {
        AhakeySettingsCard(sectionTitle: "尺寸") {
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
                    state.islandWidth = width
                    applyToLiveIsland()
                }

                Text("静息刘海与展开面板使用相同宽度，拖动可实时预览。")
                    .font(AhakeySettingsTheme.rowSubtitleFont)
                    .foregroundStyle(AhakeySettingsTheme.tertiaryText)
            }
            .padding(.horizontal, AhakeySettingsTheme.rowPaddingH)
            .padding(.vertical, 12)
        }
    }

    private var rightSlotSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("01 · 右槽 收起状态下各右侧显示的内容")
                .font(AhakeySettingsTheme.sectionTitleFont)
                .foregroundStyle(AhakeySettingsTheme.secondaryText)
                .padding(.leading, 4)

            HStack(spacing: 10) {
                ForEach(VibeBarRightSlotDisplay.allCases) { option in
                    AhaKeyIslandRightSlotOptionCard(
                        display: option,
                        sessionCount: previewSessionCount,
                        isSelected: rightSlot == option
                    ) {
                        rightSlot = option
                        VibeBarIslandAppearanceSettings.setRightSlot(option, for: stateKind)
                        applyToLiveIsland()
                    }
                }
            }
        }
    }

    private var moreSettingsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("更多设置")
                .font(AhakeySettingsTheme.sectionTitleFont)
                .foregroundStyle(AhakeySettingsTheme.secondaryText)
                .padding(.leading, 4)

            AhakeySettingsCard(sectionTitle: nil) {
                ForEach(Array(AhaKeyDynamicIslandSettingsRoute.statusMoreSettingsRoutes.enumerated()), id: \.element.id) { index, item in
                    if index > 0 { AhakeySettingsCardDivider() }
                    Button { route = item } label: {
                        HStack(spacing: 12) {
                            Image(systemName: item.icon)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(AhakeySettingsTheme.secondaryText)
                                .frame(width: 22)
                            Text(item.title)
                                .font(AhakeySettingsTheme.rowTitleFont)
                                .foregroundStyle(AhakeySettingsTheme.primaryText)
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
            }
        }
    }

    private func reloadFromStorage() {
        stateKind = VibeBarIslandAppearanceSettings.editingStateKind
        rightSlot = VibeBarIslandAppearanceSettings.rightSlot(for: stateKind)
        previewSessionCount = VibeBarIslandAppearanceSettings.previewSessionCount
        islandWidth = VibeBarIslandAppearanceSettings.islandWidth
    }

    private func applyToLiveIsland() {
        NotificationCenter.default.post(name: .ahaKeyIslandAppearanceApplyRequested, object: nil)
    }
}

extension Notification.Name {
    static let ahaKeyIslandAppearanceApplyRequested = Notification.Name("ahaKey.island.appearanceApplyRequested")
}
