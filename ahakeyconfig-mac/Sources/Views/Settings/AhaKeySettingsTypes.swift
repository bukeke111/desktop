import Foundation

enum AhaKeySettingsTab: String, CaseIterable, Identifiable, Hashable {
    case hardware
    case voiceInput
    case agent
    case dynamicIsland

    var id: String { rawValue }

    var title: String {
        switch self {
        case .dynamicIsland: "灵动岛"
        case .hardware: "硬件设备"
        case .voiceInput: "语音输入"
        case .agent: "Agent"
        }
    }

    var icon: String {
        switch self {
        case .dynamicIsland: "sparkles.rectangle.stack"
        case .hardware: "keyboard"
        case .voiceInput: "mic.fill"
        case .agent: "brain.head.profile"
        }
    }
}

enum AhaKeyDynamicIslandConfigSection: String, CaseIterable, Identifiable, Hashable {
    case notchConfig
    case islandConfig

    var id: String { rawValue }

    var title: String {
        switch self {
        case .notchConfig: "刘海配置"
        case .islandConfig: "灵动岛配置"
        }
    }
}

enum AhaKeyDynamicIslandSettingsRoute: String, Hashable, Identifiable, CaseIterable {
    case root
    case componentLibrary
    case agentSessions
    case display
    case sound

    var id: String { rawValue }

    var title: String {
        switch self {
        case .root: "灵动岛"
        case .componentLibrary: "组件库"
        case .agentSessions: "Agent 会话"
        case .display: "显示"
        case .sound: "声音"
        }
    }

    var icon: String {
        switch self {
        case .root: "sparkles.rectangle.stack"
        case .componentLibrary: "square.stack.3d.up"
        case .agentSessions: "list.bullet.rectangle"
        case .display: "textformat.size"
        case .sound: "speaker.wave.2.fill"
        }
    }

    /// 「更多设置」列表项（不含 root / display / sound 在 islandConfig 内联时仍可深链）。
    static let statusMoreSettingsRoutes: [AhaKeyDynamicIslandSettingsRoute] = [
        .componentLibrary,
        .agentSessions,
        .display,
        .sound,
    ]
}
