import SwiftUI
import VibeBar

/// 设置页「刘海预览」：与实际灵动岛共用渲染组件。
struct AhaKeyIslandNotchPreview: View {
    let model: VibeBarCompactNotchModel
    var islandWidth: CGFloat = VibeBarIslandAppearanceSettings.islandWidth

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("刘海预览")
                .font(AhakeySettingsTheme.sectionTitleFont)
                .foregroundStyle(AhakeySettingsTheme.secondaryText)
                .padding(.leading, 4)

            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color(red: 0.13, green: 0.13, blue: 0.14))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(Color.white.opacity(0.04), lineWidth: 1)
                    )

                VibeBarCompactNotchPreviewCapsule(model: model, width: islandWidth)
                    .padding(.horizontal, 24)
            }
            .frame(height: 120)
        }
    }
}

/// 右槽选项卡片（三选一）。
struct AhaKeyIslandRightSlotOptionCard: View {
    let display: VibeBarRightSlotDisplay
    let sessionCount: Int
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                optionGlyph
                    .frame(height: 28)
                Text(display.title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(AhakeySettingsTheme.secondaryText)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(AhakeySettingsTheme.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(isSelected ? Color.white.opacity(0.55) : Color.white.opacity(0.06), lineWidth: isSelected ? 1.2 : 1)
            )
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var optionGlyph: some View {
        switch display {
        case .sessionCount:
            Text("x\(sessionCount)")
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundStyle(AhakeySettingsTheme.primaryText)
        case .agent:
            HStack(spacing: 3) {
                ForEach(0..<3, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: 2, style: .continuous)
                        .fill(Color(red: 1.0, green: 0.55, blue: 0.18))
                        .frame(width: 10, height: 10)
                }
            }
        case .hidden:
            Text("—")
                .font(.system(size: 22, weight: .medium))
                .foregroundStyle(AhakeySettingsTheme.tertiaryText)
        }
    }
}

/// 状态种类分段选择器。
struct AhaKeyIslandStateKindPicker: View {
    @Binding var selection: VibeBarRestingStateKind

    var body: some View {
        HStack(spacing: 8) {
            ForEach(VibeBarRestingStateKind.allCases) { kind in
                Button {
                    selection = kind
                } label: {
                    Text(kind.title)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(selection == kind ? AhakeySettingsTheme.primaryText : AhakeySettingsTheme.secondaryText)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(
                            Capsule(style: .continuous)
                                .fill(selection == kind ? AhakeySettingsTheme.controlFill : Color.clear)
                        )
                }
                .buttonStyle(.plain)
            }
            Spacer(minLength: 0)
        }
    }
}

/// 刘海配置 / 灵动岛配置 顶部分段。
struct AhaKeyDynamicIslandSectionPicker: View {
    @Binding var selection: AhaKeyDynamicIslandConfigSection

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AhaKeyDynamicIslandConfigSection.allCases) { section in
                Button {
                    selection = section
                } label: {
                    Text(section.title)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(selection == section ? AhakeySettingsTheme.primaryText : AhakeySettingsTheme.secondaryText)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(selection == section ? AhakeySettingsTheme.controlFill : Color.clear)
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(AhakeySettingsTheme.cardBackground)
        )
    }
}
