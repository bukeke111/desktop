import Foundation

/// 灵动岛收起态右槽显示内容。
public enum VibeBarRightSlotDisplay: String, CaseIterable, Identifiable, Codable, Sendable {
    case sessionCount
    case agent
    case hidden

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .sessionCount: "会话数"
        case .agent: "代理"
        case .hidden: "不显示"
        }
    }
}

/// 刘海 / 静息态配置种类。
public enum VibeBarRestingStateKind: String, CaseIterable, Identifiable, Codable, Sendable {
    case auto
    case space
    case running
    case waiting

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .auto: "自动"
        case .space: "空间"
        case .running: "运行"
        case .waiting: "等待"
        }
    }

    public var configPageTitle: String {
        switch self {
        case .auto: "静息态配置"
        case .space: "空间态配置"
        case .running: "运行态配置"
        case .waiting: "等待态配置"
        }
    }
}

/// 灵动岛刘海外观持久化与运行时同步。
public enum VibeBarIslandAppearanceSettings {
    public static let previewSessionCountKey = "vibebar.island.previewSessionCount"
    public static let hoverExpandKey = "vibebar.island.hoverExpandEnabled"
    public static let hoverExpandDelayMsKey = "vibebar.island.hoverExpandDelayMs"
    public static let islandWidthKey = "vibebar.island.islandWidth"
    public static let autoCollapseOnLeaveKey = "vibebar.island.autoCollapseOnLeave"
    public static let hapticFeedbackKey = "vibebar.island.hapticFeedbackEnabled"
    public static let preferredDisplayKey = "vibebar.island.preferredDisplay"
    public static let languageModeKey = "vibebar.island.languageMode"
    public static let suppressForegroundNotificationsKey = "vibebar.island.suppressForegroundNotifications"
    public static let replyInCompletionCardKey = "vibebar.island.replyInCompletionCard"

    public enum PreferredDisplay: String, CaseIterable, Identifiable, Sendable {
        case auto
        case main
        case mouse

        public var id: String { rawValue }

        public var title: String {
            switch self {
            case .auto: "自动"
            case .main: "主显示器"
            case .mouse: "鼠标所在屏"
            }
        }
    }

    public enum LanguageMode: String, CaseIterable, Identifiable, Sendable {
        case system
        case simplifiedChinese
        case english

        public var id: String { rawValue }

        public var title: String {
            switch self {
            case .system: "跟随系统"
            case .simplifiedChinese: "简体中文"
            case .english: "English"
            }
        }
    }

    /// 灵动岛静息/展开统一宽度（pt），默认 460。
    public static var islandWidth: CGFloat {
        get {
            let stored = UserDefaults.standard.double(forKey: islandWidthKey)
            return stored > 0 ? CGFloat(stored) : 460
        }
        set {
            let clamped = min(560, max(320, newValue))
            UserDefaults.standard.set(Double(clamped), forKey: islandWidthKey)
            notifyAppearanceDidChange()
        }
    }

    public static var hoverExpandEnabled: Bool {
        get {
            if UserDefaults.standard.object(forKey: hoverExpandKey) == nil {
                return true
            }
            return UserDefaults.standard.bool(forKey: hoverExpandKey)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: hoverExpandKey)
            notifyAppearanceDidChange()
        }
    }

    /// 悬停多久后展开（毫秒），默认 1000。
    public static var hoverExpandDelayMs: Int {
        get {
            let stored = UserDefaults.standard.integer(forKey: hoverExpandDelayMsKey)
            return stored > 0 ? stored : 1000
        }
        set {
            UserDefaults.standard.set(max(100, newValue), forKey: hoverExpandDelayMsKey)
            notifyAppearanceDidChange()
        }
    }

    /// 鼠标离开展开岛后自动收起，默认开启。
    public static var autoCollapseOnLeave: Bool {
        get {
            if UserDefaults.standard.object(forKey: autoCollapseOnLeaveKey) == nil {
                return true
            }
            return UserDefaults.standard.bool(forKey: autoCollapseOnLeaveKey)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: autoCollapseOnLeaveKey)
            notifyAppearanceDidChange()
        }
    }

    /// 悬停展开时震动反馈，默认开启。
    public static var hapticFeedbackEnabled: Bool {
        get {
            if UserDefaults.standard.object(forKey: hapticFeedbackKey) == nil {
                return true
            }
            return UserDefaults.standard.bool(forKey: hapticFeedbackKey)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: hapticFeedbackKey)
            notifyAppearanceDidChange()
        }
    }

    public static var preferredDisplay: PreferredDisplay {
        get {
            guard let raw = UserDefaults.standard.string(forKey: preferredDisplayKey),
                  let value = PreferredDisplay(rawValue: raw) else {
                return .auto
            }
            return value
        }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: preferredDisplayKey)
            notifyAppearanceDidChange()
        }
    }

    public static var languageMode: LanguageMode {
        get {
            guard let raw = UserDefaults.standard.string(forKey: languageModeKey),
                  let value = LanguageMode(rawValue: raw) else {
                return .system
            }
            return value
        }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: languageModeKey)
            notifyAppearanceDidChange()
        }
    }

    public static var suppressForegroundNotifications: Bool {
        get {
            if UserDefaults.standard.object(forKey: suppressForegroundNotificationsKey) == nil {
                return true
            }
            return UserDefaults.standard.bool(forKey: suppressForegroundNotificationsKey)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: suppressForegroundNotificationsKey)
            notifyAppearanceDidChange()
        }
    }

    public static var replyInCompletionCard: Bool {
        get {
            if UserDefaults.standard.object(forKey: replyInCompletionCardKey) == nil {
                return true
            }
            return UserDefaults.standard.bool(forKey: replyInCompletionCardKey)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: replyInCompletionCardKey)
            notifyAppearanceDidChange()
        }
    }
    public static let editingStateKindKey = "vibebar.island.editingStateKind"
    private static let rightSlotKeyPrefix = "vibebar.island.rightSlot."

    public static var editingStateKind: VibeBarRestingStateKind {
        get {
            guard let raw = UserDefaults.standard.string(forKey: editingStateKindKey),
                  let kind = VibeBarRestingStateKind(rawValue: raw) else {
                return .auto
            }
            return kind
        }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: editingStateKindKey)
            notifyAppearanceDidChange()
        }
    }

    public static func rightSlot(for state: VibeBarRestingStateKind) -> VibeBarRightSlotDisplay {
        let key = rightSlotKeyPrefix + state.rawValue
        guard let raw = UserDefaults.standard.string(forKey: key),
              let value = VibeBarRightSlotDisplay(rawValue: raw) else {
            return state == .running ? .sessionCount : .hidden
        }
        return value
    }

    public static func setRightSlot(_ display: VibeBarRightSlotDisplay, for state: VibeBarRestingStateKind) {
        UserDefaults.standard.set(display.rawValue, forKey: rightSlotKeyPrefix + state.rawValue)
        notifyAppearanceDidChange()
    }

    public static var previewSessionCount: Int {
        get {
            let value = UserDefaults.standard.integer(forKey: previewSessionCountKey)
            return value > 0 ? value : 3
        }
        set {
            UserDefaults.standard.set(max(1, newValue), forKey: previewSessionCountKey)
            notifyAppearanceDidChange()
        }
    }

    /// 根据运行时信号决定当前应使用哪套刘海配置。
    public static func liveRestingStateKind(agentRunning: Bool, voiceRecording: Bool) -> VibeBarRestingStateKind {
        if voiceRecording { return .running }
        if agentRunning { return .running }
        return .auto
    }

    @MainActor
    public static func sync(
        to state: VibeBarState,
        agentRunning: Bool,
        modePrimary: String,
        connected: Bool
    ) {
        let liveKind = liveRestingStateKind(agentRunning: agentRunning, voiceRecording: state.voiceRecording)
        let rightSlot = rightSlot(for: liveKind)
        let sessionCount = previewSessionCount

        state.compactRestingStateKind = liveKind
        state.compactRightSlot = rightSlot
        state.compactSessionCount = sessionCount
        state.islandWidth = islandWidth

        switch liveKind {
        case .auto:
            if agentRunning {
                state.compactStatusPrimary = modePrimary
                state.compactStatusSecondary = "editing"
                state.compactShowsPauseIndicator = true
            } else if connected {
                state.compactStatusPrimary = "VibeBar"
                state.compactStatusSecondary = modePrimary.lowercased()
                state.compactShowsPauseIndicator = false
            } else {
                state.compactStatusPrimary = "VibeBar"
                state.compactStatusSecondary = "idle"
                state.compactShowsPauseIndicator = false
            }
        case .space:
            state.compactStatusPrimary = "Space"
            state.compactStatusSecondary = "idle"
            state.compactShowsPauseIndicator = false
        case .running:
            state.compactStatusPrimary = modePrimary
            state.compactStatusSecondary = "editing"
            state.compactShowsPauseIndicator = true
        case .waiting:
            state.compactStatusPrimary = "VibeBar"
            state.compactStatusSecondary = "waiting"
            state.compactShowsPauseIndicator = false
        }
    }

    @MainActor
    public static func previewModel(
        for kind: VibeBarRestingStateKind,
        rightSlot: VibeBarRightSlotDisplay,
        sessionCount: Int,
        deviceState: VibeBarState
    ) -> VibeBarCompactNotchModel {
        let (primary, secondary, pause): (String, String, Bool) = {
            switch kind {
            case .auto:
                if deviceState.compactRestingStateKind == .auto || deviceState.compactRestingStateKind == .running {
                    return (deviceState.compactStatusPrimary, deviceState.compactStatusSecondary, deviceState.compactShowsPauseIndicator)
                }
                return ("VibeBar", deviceState.keyboardConnected ? "idle" : "idle", false)
            case .space:
                return ("Space", "idle", false)
            case .running:
                return (deviceState.compactStatusPrimary.isEmpty ? "Claude" : deviceState.compactStatusPrimary, "editing", true)
            case .waiting:
                return ("VibeBar", "waiting", false)
            }
        }()

        return VibeBarCompactNotchModel(
            restingStateKind: kind,
            rightSlot: rightSlot,
            sessionCount: sessionCount,
            statusPrimary: primary,
            statusSecondary: secondary,
            showsPauseIndicator: pause,
            voiceRecording: deviceState.voiceRecording,
            voiceListening: deviceState.voiceListening,
            keyboardConnected: deviceState.keyboardConnected
        )
    }

    public static let appearanceDidChangeNotification = Notification.Name("vibebar.island.appearanceDidChange")

    private static func notifyAppearanceDidChange() {
        NotificationCenter.default.post(name: appearanceDidChangeNotification, object: nil)
    }
}
