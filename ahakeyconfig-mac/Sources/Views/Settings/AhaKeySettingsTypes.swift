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

/// 灵动岛 Tab 三分段：常驻 / 展开 / 通用。
enum AhaKeyDynamicIslandConfigSection: String, CaseIterable, Identifiable, Hashable {
    case notchConfig
    case islandConfig
    case general

    var id: String { rawValue }

    var title: String {
        switch self {
        case .notchConfig: "常驻岛"
        case .islandConfig: "展开岛"
        case .general: "通用"
        }
    }

    var subtitle: String {
        switch self {
        case .notchConfig: "静息态胶囊"
        case .islandConfig: "悬停展开面板"
        case .general: "系统与声音"
        }
    }
}

enum AhaKeyDynamicIslandSettingsRoute: String, Hashable, Identifiable, CaseIterable {
    case root
    case componentLibrary
    case keyPadSettings
    case oledPetSettings
    case agentSessions
    case display
    case sound

    var id: String { rawValue }

    var title: String {
        switch self {
        case .root: "灵动岛"
        case .componentLibrary: "组件库"
        case .keyPadSettings: "四键键帽"
        case .oledPetSettings: "OLED Pet"
        case .agentSessions: "Agent 会话"
        case .display: "显示"
        case .sound: "声音详情"
        }
    }

    var detail: String? {
        switch self {
        case .componentLibrary: "管理展开岛模块显隐与顺序"
        case .keyPadSettings: "外观、显隐与动作映射"
        case .oledPetSettings: "皮肤、动画与信息层"
        case .agentSessions: "会话列表规则（占位）"
        case .display: "信息密度等（占位）"
        case .sound: "更多声音选项（占位）"
        case .root: nil
        }
    }

    var icon: String {
        switch self {
        case .root: "sparkles.rectangle.stack"
        case .componentLibrary: "square.stack.3d.up"
        case .keyPadSettings: "keyboard"
        case .oledPetSettings: "rectangle.inset.filled"
        case .agentSessions: "list.bullet.rectangle"
        case .display: "textformat.size"
        case .sound: "speaker.wave.2.fill"
        }
    }

    var hasDetailSettings: Bool {
        self == .keyPadSettings || self == .oledPetSettings
    }
}
