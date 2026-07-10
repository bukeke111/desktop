import SwiftUI

/// 预览与实际灵动岛共用的刘海紧凑内容模型。
public struct VibeBarCompactNotchModel: Equatable {
    public var restingStateKind: VibeBarRestingStateKind
    public var rightSlot: VibeBarRightSlotDisplay
    public var sessionCount: Int
    public var statusPrimary: String
    public var statusSecondary: String
    public var showsPauseIndicator: Bool
    public var voiceRecording: Bool
    public var voiceListening: Bool
    public var keyboardConnected: Bool

    public init(
        restingStateKind: VibeBarRestingStateKind,
        rightSlot: VibeBarRightSlotDisplay,
        sessionCount: Int,
        statusPrimary: String,
        statusSecondary: String,
        showsPauseIndicator: Bool,
        voiceRecording: Bool,
        voiceListening: Bool,
        keyboardConnected: Bool
    ) {
        self.restingStateKind = restingStateKind
        self.rightSlot = rightSlot
        self.sessionCount = sessionCount
        self.statusPrimary = statusPrimary
        self.statusSecondary = statusSecondary
        self.showsPauseIndicator = showsPauseIndicator
        self.voiceRecording = voiceRecording
        self.voiceListening = voiceListening
        self.keyboardConnected = keyboardConnected
    }

    @MainActor
    public init(state: VibeBarState) {
        self.init(
            restingStateKind: state.compactRestingStateKind,
            rightSlot: state.compactRightSlot,
            sessionCount: state.compactSessionCount,
            statusPrimary: state.compactStatusPrimary,
            statusSecondary: state.compactStatusSecondary,
            showsPauseIndicator: state.compactShowsPauseIndicator,
            voiceRecording: state.voiceRecording,
            voiceListening: state.voiceListening,
            keyboardConnected: state.keyboardConnected
        )
    }

    public var statusLine: String {
        "\(statusPrimary) · \(statusSecondary)"
    }
}

/// 刘海左侧：色块 + 暂停 + 状态文案。
public struct VibeBarCompactLeadingNotchContent: View {
    let model: VibeBarCompactNotchModel

    public init(model: VibeBarCompactNotchModel) {
        self.model = model
    }

    public var body: some View {
        HStack(spacing: VibeBarDesignTokens.Layout.compactSpacing) {
            leadingCluster
            statusLine
        }
    }

    private var statusLine: some View {
        HStack(spacing: 0) {
            Text(model.statusPrimary)
                .fontWeight(.semibold)
            Text(" · \(model.statusSecondary)")
                .fontWeight(.medium)
                .foregroundStyle(VibeBarDesignTokens.Color.textPrimary.opacity(0.92))
        }
        .font(VibeBarDesignTokens.Typography.compact)
        .foregroundStyle(VibeBarDesignTokens.Color.textPrimary)
        .lineLimit(1)
    }

    @ViewBuilder
    private var leadingCluster: some View {
        switch model.restingStateKind {
        case .auto:
            HStack(spacing: 5) {
                appIconSquare
                if model.showsPauseIndicator {
                    pauseIcon
                }
            }
        case .space:
            Image(systemName: "square.dashed")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(VibeBarDesignTokens.Color.textPrimary.opacity(0.55))
        case .running:
            HStack(spacing: 5) {
                appIconSquare
                pauseIcon
            }
        case .waiting:
            ProgressView()
                .controlSize(.mini)
                .scaleEffect(0.65)
        }
    }

    private var appIconSquare: some View {
        RoundedRectangle(cornerRadius: 3, style: .continuous)
            .fill(VibeBarDesignTokens.Color.accentIslandBlue)
            .frame(
                width: VibeBarDesignTokens.Layout.compactAppIconSize,
                height: VibeBarDesignTokens.Layout.compactAppIconSize
            )
    }

    private var pauseIcon: some View {
        Image(systemName: "pause.fill")
            .font(.system(size: 7, weight: .bold))
            .foregroundStyle(VibeBarDesignTokens.Color.textPrimary.opacity(0.95))
    }
}

/// 刘海右侧：右槽内容 + 话筒（话筒始终保留）。
public struct VibeBarCompactTrailingNotchContent: View {
    let model: VibeBarCompactNotchModel

    public init(model: VibeBarCompactNotchModel) {
        self.model = model
    }

    public var body: some View {
        HStack(spacing: 6) {
            rightSlotContent
            micIcon
        }
    }

    @ViewBuilder
    private var rightSlotContent: some View {
        switch model.rightSlot {
        case .sessionCount:
            Text("x\(model.sessionCount)")
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundStyle(VibeBarDesignTokens.Color.textPrimary.opacity(0.9))
        case .agent:
            HStack(spacing: 2) {
                ForEach(0..<3, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                        .fill(Color(red: 1.0, green: 0.55, blue: 0.18))
                        .frame(width: 7, height: 7)
                }
            }
        case .hidden:
            EmptyView()
        }
    }

    private var micIcon: some View {
        Image(systemName: micSymbolName)
            .font(VibeBarDesignTokens.Typography.compactMic)
            .foregroundStyle(micColor)
            .frame(width: 14, height: 14)
    }

    private var micSymbolName: String {
        if model.voiceRecording || model.voiceListening { return "mic.fill" }
        return "mic"
    }

    private var micColor: Color {
        if model.voiceRecording { return VibeBarDesignTokens.Color.accentError }
        if model.voiceListening { return VibeBarDesignTokens.Color.accentSuccess }
        return VibeBarDesignTokens.Color.textPrimary.opacity(0.88)
    }
}

/// 设置页「刘海预览」胶囊（与实际灵动岛同一套渲染）。
public struct VibeBarCompactNotchPreviewCapsule: View {
    let model: VibeBarCompactNotchModel
    var width: CGFloat = VibeBarIslandAppearanceSettings.islandWidth

    public init(model: VibeBarCompactNotchModel, width: CGFloat = VibeBarIslandAppearanceSettings.islandWidth) {
        self.model = model
        self.width = width
    }

    public var body: some View {
        HStack(spacing: 0) {
            VibeBarCompactLeadingNotchContent(model: model)
            Spacer(minLength: 0)
            VibeBarCompactTrailingNotchContent(model: model)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .frame(width: width)
        .background(
            Capsule(style: .continuous)
                .fill(Color.black)
        )
    }
}
