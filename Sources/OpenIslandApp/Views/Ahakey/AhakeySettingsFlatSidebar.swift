import SwiftUI

struct AhakeySettingsFlatSidebar: View {
    @Binding var selection: SettingsTab
    let proTitle: String
    let lang: LanguageManager

    private static let items: [(tab: SettingsTab, icon: String, titleKey: String)] = [
        (.dynamicIsland, "sparkles.rectangle.stack", "ahakey.settings.module.dynamicIsland"),
        (.hardware, "keyboard", "ahakey.settings.sidebar.hardware"),
        (.voiceInput, "mic.fill", "ahakey.settings.sidebar.voiceInput"),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                ForEach(Self.items, id: \.tab.id) { item in
                    sidebarRow(tab: item.tab, icon: item.icon, titleKey: item.titleKey)
                }
            }
            .padding(.top, 52)
            .padding(.horizontal, 10)

            Spacer(minLength: 0)

            Button {} label: {
                HStack(spacing: 4) {
                    Text(proTitle)
                        .font(.system(size: 12, weight: .medium))
                    Text("👑")
                        .font(.system(size: 11))
                }
                .foregroundStyle(AhakeySettingsTheme.proGold)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 16)
            .padding(.bottom, 18)
        }
        .frame(maxHeight: .infinity)
    }

    private func sidebarRow(tab: SettingsTab, icon: String, titleKey: String) -> some View {
        let isSelected = selection == tab
        return Button {
            selection = tab
        } label: {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(isSelected ? AhakeySettingsTheme.primaryText : AhakeySettingsTheme.secondaryText)
                    .frame(width: 18)

                Text(lang.t(titleKey))
                    .font(AhakeySettingsTheme.sidebarItemFont)
                    .foregroundStyle(isSelected ? AhakeySettingsTheme.primaryText : AhakeySettingsTheme.secondaryText)

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(isSelected ? AhakeySettingsTheme.sidebarSelection : Color.clear)
            )
        }
        .buttonStyle(.plain)
    }
}
