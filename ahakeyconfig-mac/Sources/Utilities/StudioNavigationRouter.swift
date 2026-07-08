import Foundation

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
        NotificationCenter.default.post(
            name: .ahaKeyStudioNavigate,
            object: nil,
            userInfo: [StudioNavigationUserInfoKey.section: section.rawValue]
        )
    }
}

enum StudioNavigationUserInfoKey {
    static let section = "section"
}

extension Notification.Name {
    static let ahaKeyStudioNavigate = Notification.Name("lab.jawa.ahakeyconfig.studioNavigate")
}
