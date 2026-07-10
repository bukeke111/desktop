import Foundation
import SwiftUI

enum StudioNavigationSection: String {
    case voiceAgent
    case device
    case approve
    case oled
    case voice
}

@MainActor
final class StudioNavigationRouter {
    static let shared = StudioNavigationRouter()

    private init() {}

    func navigate(to section: StudioNavigationSection) {
        navigate(to: section, part: nil)
    }

    func navigate(to section: StudioNavigationSection, part: AhaKeyStudioPart?) {
        var userInfo: [String: Any] = [StudioNavigationUserInfoKey.section: section.rawValue]
        if let part {
            userInfo[StudioNavigationUserInfoKey.part] = part.rawValue
        }
        NotificationCenter.default.post(
            name: .ahaKeyStudioNavigate,
            object: nil,
            userInfo: userInfo
        )
    }

    func selectSettingsTab(_ tab: AhaKeySettingsTab) {
        NotificationCenter.default.post(
            name: .ahaKeySettingsSelectTab,
            object: nil,
            userInfo: [StudioNavigationUserInfoKey.tab: tab.rawValue]
        )
    }
}

enum StudioNavigationUserInfoKey {
    static let section = "section"
    static let tab = "tab"
    static let part = "part"
    static let workbenchTab = "workbenchTab"
    static let keyRole = "keyRole"
}

extension Notification.Name {
    static let ahaKeyStudioNavigate = Notification.Name("lab.jawa.ahakeyconfig.studioNavigate")
    static let ahaKeySettingsSelectTab = Notification.Name("lab.jawa.ahakeyconfig.settingsSelectTab")
    static let ahaKeyStudioSelectPart = Notification.Name("lab.jawa.ahakeyconfig.studioSelectPart")
    static let ahaKeyStudioShowDeviceInfo = Notification.Name("lab.jawa.ahakeyconfig.studioShowDeviceInfo")
    static let ahaKeyReopenMainWindow = Notification.Name("lab.jawa.ahakeyconfig.reopenMainWindow")
}

/// 监听重新打开主窗口请求（主窗口已关闭时由 AppDelegate 触发）。
struct MainWindowReopenHelper: View {
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Color.clear
            .frame(width: 0, height: 0)
            .accessibilityHidden(true)
            .onReceive(NotificationCenter.default.publisher(for: .ahaKeyReopenMainWindow)) { _ in
                openWindow(id: "main")
            }
    }
}
