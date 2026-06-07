import SwiftUI

struct AhakeyDynamicIslandSettingsPane: View {
    @Bindable var model: AppModel
    let brandName: String
    var onSettingsTap: (() -> Void)?
    @Binding var route: DynamicIslandSettingsRoute

    private var lang: LanguageManager { model.lang }

    var body: some View {
        Group {
            switch route {
            case .resting:
                restingMain
            case .widgetLibrary:
                AhakeyWrappedSettingsPane(
                    title: lang.t("ahakey.settings.island.widgetLibrary"),
                    brandName: brandName,
                    onSettingsTap: onSettingsTap
                ) {
                    WidgetLibrarySettingsPane(model: model)
                }
            case .sessionPreview:
                AhakeyWrappedSettingsPane(
                    title: lang.t("ahakey.settings.island.sessionPreview"),
                    brandName: brandName,
                    onSettingsTap: onSettingsTap
                ) {
                    ExpandedIslandSettingsPane(model: model)
                }
            case .display:
                AhakeyWrappedSettingsPane(
                    title: lang.t("settings.tab.display"),
                    brandName: brandName,
                    onSettingsTap: onSettingsTap
                ) {
                    DisplaySettingsPane(model: model)
                }
            case .sound:
                AhakeyWrappedSettingsPane(
                    title: lang.t("settings.tab.sound"),
                    brandName: brandName,
                    onSettingsTap: onSettingsTap
                ) {
                    SoundSettingsPane(model: model)
                }
            }
        }
        .overlay(alignment: .topLeading) {
            if route != .resting {
                Button { route = .resting } label: {
                    Label(lang.t("ahakey.settings.back"), systemImage: "chevron.left")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(AhakeySettingsTheme.secondaryText)
                }
                .buttonStyle(.plain)
                .padding(.leading, AhakeySettingsTheme.contentPadding)
                .padding(.top, 72)
            }
        }
    }

    private var restingMain: some View {
        AhakeySettingsDetailScaffold(
            title: lang.t("ahakey.settings.island.restingConfig"),
            brandName: brandName,
            onSettingsTap: onSettingsTap
        ) {
            moodSegment

            AhakeySettingsCard(sectionTitle: lang.t("ahakey.settings.island.notchPreview")) {
                notchPreview
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 28)
            }

            AhakeySettingsCard(sectionTitle: lang.t("ahakey.settings.island.rightSlotSection")) {
                rightSlotPicker
            }

            AhakeySettingsCard(sectionTitle: lang.t("ahakey.settings.island.moreSection")) {
                ForEach(Array(moreRoutes.enumerated()), id: \.element.id) { index, item in
                    if index > 0 { AhakeySettingsCardDivider() }
                    Button { route = item } label: {
                        HStack {
                            Image(systemName: item.icon)
                                .foregroundStyle(AhakeySettingsTheme.secondaryText)
                                .frame(width: 22)
                            Text(lang.t(item.titleKey))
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

    private var moreRoutes: [DynamicIslandSettingsRoute] {
        [.widgetLibrary, .sessionPreview, .display, .sound]
    }

    @State private var previewMoodIndex = 0
    private let moodKeys = [
        "ahakey.settings.island.mood.auto",
        "ahakey.settings.island.mood.space",
        "ahakey.settings.island.mood.run",
        "ahakey.settings.island.mood.wait",
    ]

    private var moodSegment: some View {
        HStack(spacing: 8) {
            ForEach(Array(moodKeys.enumerated()), id: \.offset) { index, key in
                Button {
                    previewMoodIndex = index
                } label: {
                    Text(lang.t(key))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(previewMoodIndex == index ? AhakeySettingsTheme.primaryText : AhakeySettingsTheme.secondaryText)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 7)
                        .background(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(previewMoodIndex == index ? AhakeySettingsTheme.controlFill : Color.clear)
                        )
                }
                .buttonStyle(.plain)
            }
            Spacer(minLength: 0)
        }
    }

    private var notchPreview: some View {
        Capsule()
            .fill(Color.black)
            .frame(width: 280, height: 36)
            .overlay {
                HStack(spacing: 8) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(AhakeySettingsTheme.accentBlue)
                        .frame(width: 10, height: 10)
                    Image(systemName: "pause.fill")
                        .font(.system(size: 9))
                        .foregroundStyle(.white.opacity(0.9))
                    Text("Claude · editing")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.white.opacity(0.92))
                    Spacer(minLength: 0)
                    rightSlotPreviewLabel
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.9))
                }
                .padding(.horizontal, 14)
            }
    }

    @ViewBuilder
    private var rightSlotPreviewLabel: some View {
        switch model.closedIslandRightSlotDisplay {
        case .sessionCount:
            Text("×3")
        case .proxy:
            HStack(spacing: 3) {
                ForEach(0..<3, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.orange)
                        .frame(width: 6, height: 6)
                }
            }
        case .hidden:
            Text("—")
        }
    }

    private var rightSlotPicker: some View {
        HStack(spacing: 12) {
            ForEach(ClosedIslandRightSlotDisplay.allCases) { slot in
                rightSlotCard(slot)
            }
        }
        .padding(.horizontal, AhakeySettingsTheme.rowPaddingH)
        .padding(.vertical, 14)
    }

    private func rightSlotCard(_ slot: ClosedIslandRightSlotDisplay) -> some View {
        let isSelected = model.closedIslandRightSlotDisplay == slot
        return Button {
            model.closedIslandRightSlotDisplay = slot
        } label: {
            VStack(spacing: 8) {
                slotCardTop(slot)
                Text(slotLabel(slot))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(AhakeySettingsTheme.primaryText)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(AhakeySettingsTheme.cardHover.opacity(0.6))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(
                        isSelected ? AhakeySettingsTheme.secondaryText.opacity(0.5) : Color.clear,
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func slotCardTop(_ slot: ClosedIslandRightSlotDisplay) -> some View {
        switch slot {
        case .sessionCount:
            Text("×3")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(AhakeySettingsTheme.primaryText)
        case .proxy:
            HStack(spacing: 4) {
                ForEach(0..<3, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.orange)
                        .frame(width: 8, height: 8)
                }
            }
        case .hidden:
            Text("—")
                .font(.system(size: 22, weight: .medium))
                .foregroundStyle(AhakeySettingsTheme.secondaryText)
        }
    }

    private func slotLabel(_ slot: ClosedIslandRightSlotDisplay) -> String {
        switch slot {
        case .sessionCount: lang.t("ahakey.settings.island.slot.sessionCount")
        case .proxy: lang.t("ahakey.settings.island.slot.proxy")
        case .hidden: lang.t("ahakey.settings.island.slot.hidden")
        }
    }
}
