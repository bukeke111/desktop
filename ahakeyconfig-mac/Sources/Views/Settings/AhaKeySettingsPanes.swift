import SwiftUI

struct VoiceInputWorkspacePane: View {
    @Binding var showsAdvanced: Bool
    let brandName: String

    var body: some View {
        Group {
            if showsAdvanced {
                AhakeyWrappedSettingsPane(title: "高级语音设置", brandName: brandName) {
                    Text("虚拟键盘高级路由设置将在硬件 Tab 中配置。")
                        .font(.callout)
                        .foregroundStyle(AhakeySettingsTheme.secondaryText)
                }
                .overlay(alignment: .topLeading) {
                    Button { showsAdvanced = false } label: {
                        Label("返回", systemImage: "chevron.left")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(AhakeySettingsTheme.secondaryText)
                    }
                    .buttonStyle(.plain)
                    .padding(.leading, AhakeySettingsTheme.contentPadding)
                    .padding(.top, 16)
                }
            } else {
                mainWorkspace
            }
        }
    }

    private var mainWorkspace: some View {
        AhakeySettingsDetailScaffold(title: "语音输入", brandName: brandName) {
            VoiceClientWorkspaceSection(
                labels: VoiceClientWorkspaceSection.studioDefault,
                presentation: .settingsCards
            )

            AhakeySettingsCard(sectionTitle: "更多") {
                Button {
                    showsAdvanced = true
                    StudioNavigationRouter.shared.navigate(to: .voice)
                } label: {
                    HStack {
                        Text("高级设置")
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
        AhaKeyStudioView(bleManager: bleManager, presentation: .embeddedClient)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct AgentWorkbenchHost: View {
    @ObservedObject var bleManager: AhaKeyBLEManager

    var body: some View {
        AhaKeyWorkbenchView(bleManager: bleManager, embeddedInSettings: true)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
