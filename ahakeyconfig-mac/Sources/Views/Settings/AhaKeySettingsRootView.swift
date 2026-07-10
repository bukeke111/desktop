import SwiftUI
import VibeBar

struct AhaKeySettingsRootView: View {
    @ObservedObject var bleManager: AhaKeyBLEManager
    @ObservedObject var islandState: VibeBarState

    @State private var selectedTab: AhaKeySettingsTab = .hardware
    @State private var dynamicIslandRoute: AhaKeyDynamicIslandSettingsRoute = .root
    @State private var voiceShowsAdvanced = false
    @State private var showsGeneralSettings = false

    private let brandName = "AhaKey"

    var body: some View {
        AhakeySettingsRootChrome {
            AhakeySettingsFlatSidebar(bleManager: bleManager, selection: $selectedTab)
                .onChange(of: selectedTab) { _ in
                    showsGeneralSettings = false
                }
        } detail: {
            VStack(spacing: 0) {
                AhakeySettingsGlobalTopBar(
                    brandName: brandName,
                    onSettingsTap: { showsGeneralSettings = true }
                )
                detailView
            }
        }
        .frame(minWidth: 900, idealWidth: 1180, minHeight: 560, idealHeight: 680)
        .preferredColorScheme(.dark)
        .onReceive(NotificationCenter.default.publisher(for: .ahaKeyStudioNavigate)) { notification in
            handleStudioNavigation(notification)
        }
        .onReceive(NotificationCenter.default.publisher(for: .ahaKeySettingsSelectTab)) { notification in
            if let raw = notification.userInfo?[StudioNavigationUserInfoKey.tab] as? String,
               let tab = AhaKeySettingsTab(rawValue: raw) {
                selectedTab = tab
            }
        }
    }

    @ViewBuilder
    private var detailView: some View {
        if showsGeneralSettings {
            AhakeyGeneralSettingsPane(bleManager: bleManager) {
                showsGeneralSettings = false
            }
        } else {
            switch selectedTab {
            case .dynamicIsland:
                AhaKeyDynamicIslandSettingsPane(
                    state: islandState,
                    route: $dynamicIslandRoute,
                    brandName: brandName
                )
            case .hardware:
                HardwareStudioHost(bleManager: bleManager)
            case .voiceInput:
                VoiceInputWorkspacePane(showsAdvanced: $voiceShowsAdvanced, brandName: brandName)
            case .agent:
                AgentWorkbenchHost(bleManager: bleManager)
            }
        }
    }

    private func handleStudioNavigation(_ notification: Notification) {
        guard let raw = notification.userInfo?[StudioNavigationUserInfoKey.section] as? String,
              let section = StudioNavigationSection(rawValue: raw) else { return }

        switch section {
        case .voiceAgent, .approve, .voice:
            selectedTab = .agent
        case .device, .oled:
            selectedTab = .hardware
        }

        if let partRaw = notification.userInfo?[StudioNavigationUserInfoKey.part] as? String,
           let part = AhaKeyStudioPart(rawValue: partRaw) {
            NotificationCenter.default.post(
                name: .ahaKeyStudioSelectPart,
                object: nil,
                userInfo: [StudioNavigationUserInfoKey.part: part.rawValue]
            )
        }

        if selectedTab == .hardware, section == .device {
            NotificationCenter.default.post(name: .ahaKeyStudioShowDeviceInfo, object: nil)
        }
    }
}
