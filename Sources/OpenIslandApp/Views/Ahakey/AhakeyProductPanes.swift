import SwiftUI

struct VoiceInputWorkspacePane: View {
    @Bindable var model: AppModel
    let brandName: String
    var onSettingsTap: (() -> Void)?
    @Binding var showsAdvanced: Bool

    private var lang: LanguageManager { model.lang }

    var body: some View {
        Group {
            if showsAdvanced {
                AhakeyWrappedSettingsPane(
                    title: lang.t("ahakey.settings.voice.advanced"),
                    brandName: brandName,
                    onSettingsTap: onSettingsTap
                ) {
                    VirtualKeyboardSettingsPane(model: model)
                }
                .overlay(alignment: .topLeading) {
                    Button { showsAdvanced = false } label: {
                        Label(lang.t("ahakey.settings.back"), systemImage: "chevron.left")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(AhakeySettingsTheme.secondaryText)
                    }
                    .buttonStyle(.plain)
                    .padding(.leading, AhakeySettingsTheme.contentPadding)
                    .padding(.top, 72)
                }
            } else {
                mainWorkspace
            }
        }
    }

    private var mainWorkspace: some View {
        AhakeySettingsDetailScaffold(
            title: lang.t("ahakey.settings.sidebar.voiceInput"),
            brandName: brandName,
            onSettingsTap: onSettingsTap
        ) {
            VoiceClientWorkspaceSection(
                labels: VoiceClientWorkspaceSection.labels { lang.t($0) },
                presentation: .settingsCards
            )

            AhakeySettingsCard(sectionTitle: lang.t("ahakey.settings.advanced.moreSection")) {
                Button { showsAdvanced = true } label: {
                    HStack {
                        Text(lang.t("ahakey.settings.voice.advanced"))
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

struct HardwareStudioHost: View {
    @ObservedObject var bleManager: AhaKeyBLEManager

    var body: some View {
        AhaKeyEmbeddedStudioHost(bleManager: bleManager)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
