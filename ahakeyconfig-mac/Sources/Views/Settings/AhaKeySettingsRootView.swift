import SwiftUI
import VibeBar

struct AhaKeySettingsRootView: View {
    @ObservedObject var bleManager: AhaKeyBLEManager
    @ObservedObject var islandState: VibeBarState

    @State private var selectedTab: AhaKeySettingsTab = .hardware
    @State private var dynamicIslandRoute: AhaKeyDynamicIslandSettingsRoute = .root
    @State private var voiceShowsAdvanced = false
    @State private var showsGeneralSettings = false
    @State private var showsPluginMarket = false
    @State private var showsUserCenter = false
    @State private var showsMyDevices = false
    @State private var showsDeviceDetail = false

    private let brandName = "AhaKey"

    var body: some View {
        AhakeySettingsRootChrome {
            AhakeySettingsFlatSidebar(
                bleManager: bleManager,
                selection: $selectedTab,
                onUserTap: openUserCenter,
                onDeviceTap: { openMyDevices() }
            )
            .onChange(of: selectedTab) { _ in
                showsGeneralSettings = false
                showsPluginMarket = false
                showsUserCenter = false
                showsMyDevices = false
                showsDeviceDetail = false
            }
        } detail: {
            VStack(spacing: 0) {
                AhakeySettingsGlobalTopBar(
                    onPluginMarketTap: openPluginMarket,
                    onSettingsTap: openGeneralSettings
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
                showsGeneralSettings = false
                showsPluginMarket = false
                showsUserCenter = false
                showsMyDevices = false
                showsDeviceDetail = false
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .ahaKeyOpenUserCenter)) { _ in
            openUserCenter()
        }
        .onReceive(NotificationCenter.default.publisher(for: .ahaKeyOpenMyDevices)) { notification in
            let openDetail = (notification.userInfo?[StudioNavigationUserInfoKey.openDeviceDetail] as? Bool) ?? true
            openMyDevices(showDetail: openDetail)
        }
    }

    @ViewBuilder
    private var detailView: some View {
        if showsUserCenter {
            AhaKeyUserCenterPane(onClose: { showsUserCenter = false })
        } else if showsPluginMarket {
            AhakeyPluginMarketPlaceholderPane(onClose: { showsPluginMarket = false })
        } else if showsGeneralSettings {
            AhakeyGeneralSettingsPane(
                bleManager: bleManager,
                onClose: { showsGeneralSettings = false },
                onOpenUserCenter: openUserCenter
            )
        } else if showsMyDevices {
            AhaKeyDeviceManagementPane(
                bleManager: bleManager,
                showsDetail: $showsDeviceDetail,
                onClose: closeMyDevices
            )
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

    private func openUserCenter() {
        showsGeneralSettings = false
        showsPluginMarket = false
        showsMyDevices = false
        showsDeviceDetail = false
        showsUserCenter = true
    }

    private func openGeneralSettings() {
        showsUserCenter = false
        showsPluginMarket = false
        showsMyDevices = false
        showsDeviceDetail = false
        showsGeneralSettings = true
    }

    private func openPluginMarket() {
        showsUserCenter = false
        showsGeneralSettings = false
        showsMyDevices = false
        showsDeviceDetail = false
        showsPluginMarket = true
    }

    private func openMyDevices(showDetail: Bool = true) {
        showsGeneralSettings = false
        showsPluginMarket = false
        showsUserCenter = false
        showsMyDevices = true
        showsDeviceDetail = showDetail
    }

    private func closeMyDevices() {
        showsMyDevices = false
        showsDeviceDetail = false
    }

    private func handleStudioNavigation(_ notification: Notification) {
        guard let raw = notification.userInfo?[StudioNavigationUserInfoKey.section] as? String,
              let section = StudioNavigationSection(rawValue: raw) else { return }

        showsGeneralSettings = false
        showsPluginMarket = false
        showsUserCenter = false

        switch section {
        case .voiceAgent, .approve, .voice:
            showsMyDevices = false
            showsDeviceDetail = false
            selectedTab = .agent
        case .oled:
            showsMyDevices = false
            showsDeviceDetail = false
            selectedTab = .hardware
        case .device:
            openMyDevices(showDetail: true)
        }

        if let partRaw = notification.userInfo?[StudioNavigationUserInfoKey.part] as? String,
           let part = AhaKeyStudioPart(rawValue: partRaw) {
            NotificationCenter.default.post(
                name: .ahaKeyStudioSelectPart,
                object: nil,
                userInfo: [StudioNavigationUserInfoKey.part: part.rawValue]
            )
        }
    }
}
