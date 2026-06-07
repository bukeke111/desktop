import AppKit
import SwiftUI

private struct VirtualKeyboardBodyHeightKey: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

/// VibeBar expanded body: 1:1 AhaKey hardware canvas used as a live virtual keyboard mapping surface.
struct ExpandedIslandVirtualKeyboardView: View {
    @Bindable var model: AppModel
    @ObservedObject private var bleManager = AhaKeyServices.shared.bleManager
    @ObservedObject private var voiceRelay = VoiceRelayService.shared
    @ObservedObject private var nativeSpeech = NativeSpeechTranscriptionService.shared

    @State private var studioDraft: AhaKeyStudioDraft = AhaKeyStudioStore.load() ?? .default

    private var lang: LanguageManager { model.lang }

    private var activeMode: AhaKeyModeSlot {
        AhaKeyModeSlot(rawValue: bleManager.workMode) ?? .mode0
    }

    private var modeDraft: AhaKeyModeDraft {
        studioDraft.draft(for: activeMode)
    }

    private var highlightedPart: AhaKeyStudioPart {
        if isListening {
            return AhaKeyKeyRole.voice.part
        }
        return .key1
    }

    private var isListening: Bool {
        nativeSpeech.isRecording
            || voiceRelay.isListening
            || model.closedIslandVoiceInputPhase == .listening
    }

    var body: some View {
        VStack(alignment: .leading, spacing: IslandChromeMetrics.expandedIslandComponentSpacing) {
            AhaKeyKeyboardCanvasView(
                modeDraft: modeDraft,
                selectedPart: highlightedPart,
                lightBarPreview: .aiRunning,
                switchTitle: bleManager.switchState == 0 ? "Auto" : "Manual",
                dirtyParts: [],
                deviceGeneration: .gen2,
                magneticModuleState: bleManager.magneticModuleState,
                oceanLightConfig: bleManager.oceanLightConfig,
                workMode: bleManager.workMode,
                onSelect: handleCanvasPartSelect,
                onModeSwitch: openHardwareSettings,
                onKeySimulate: handleVirtualKeyPress,
                liveLightMode: liveCanvasLightMode,
                liveIDEStateValue: bleManager.liveIDEStateValue,
                switchState: bleManager.switchState,
                appearance: .vibeBarEmbedded
            )
            .aspectRatio(KeyboardCanvasAppearance.vibeBarEmbedded.layout.aspectRatio, contentMode: .fit)
            .frame(maxWidth: .infinity)

            if !combinedTranscriptForCopy.isEmpty {
                transcriptFooter
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .background(
            GeometryReader { geo in
                Color.clear.preference(key: VirtualKeyboardBodyHeightKey.self, value: geo.size.height)
            }
        )
        .onPreferenceChange(VirtualKeyboardBodyHeightKey.self) { height in
            Task { @MainActor in
                if height > 0 {
                    model.measuredVirtualKeyboardContentHeight = height
                }
            }
        }
        .onAppear {
            studioDraft = AhaKeyStudioStore.load() ?? .default
            voiceRelay.updateRoutes(from: studioDraft)
        }
    }

    private var liveCanvasLightMode: Int? {
        guard bleManager.isConnected, activeMode.rawValue == bleManager.workMode else { return nil }
        return bleManager.lightMode
    }

    private var combinedTranscriptForCopy: String {
        var parts = model.voiceInputHistory.map(\.text)
        let live = model.voiceInputLiveTranscript.trimmingCharacters(in: .whitespacesAndNewlines)
        if !live.isEmpty {
            parts.append(live)
        }
        return parts.joined(separator: "\n\n")
    }

    private var transcriptFooter: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(combinedTranscriptForCopy)
                .font(.system(size: 12))
                .foregroundStyle(.white.opacity(0.82))
                .lineLimit(3)
                .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 10) {
                Button(lang.t("virtualKeyboard.copy")) {
                    let pb = NSPasteboard.general
                    pb.clearContents()
                    pb.setString(combinedTranscriptForCopy, forType: .string)
                    model.lastActionMessage = lang.t("virtualKeyboard.copied")
                }
                .buttonStyle(VibeBarIslandButtonStyle(isProminent: true))
                .disabled(combinedTranscriptForCopy.isEmpty)

                Button(lang.t("virtualKeyboard.clear")) {
                    model.clearVirtualKeyboardVoiceTranscripts()
                }
                .buttonStyle(VibeBarIslandButtonStyle(isProminent: false))
                .disabled(model.voiceInputHistory.isEmpty && model.voiceInputLiveTranscript.isEmpty)

                Spacer(minLength: 0)

                Button {
                    model.showSettings()
                    NotificationCenter.default.post(name: .openIslandSelectVoiceInputTab, object: nil)
                } label: {
                    Label(lang.t("virtualKeyboard.openSettings"), systemImage: "gearshape")
                        .font(.system(size: 11, weight: .medium))
                }
                .buttonStyle(.borderless)
                .foregroundStyle(.white.opacity(0.45))
            }
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(MacOSVibeBarDesignSystem.surfaceCard.opacity(0.92))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(MacOSVibeBarDesignSystem.strokeColor, lineWidth: 1)
                )
        )
    }

    private func handleCanvasPartSelect(_ part: AhaKeyStudioPart) {
        switch part {
        case .key1, .key2, .key3, .key4:
            break
        case .lightBar, .oledDisplay, .magneticPort, .toggleSwitch:
            openHardwareSettings()
        }
    }

    private func openHardwareSettings() {
        model.showSettings()
        NotificationCenter.default.post(name: .openIslandSelectHardwareTab, object: nil)
    }

    private func handleVirtualKeyPress(_ role: AhaKeyKeyRole) {
        if model.virtualKeyboardSoundEnabled {
            NSSound.beep()
        }

        let keyDraft = modeDraft.key(for: role)
        switch role {
        case .voice:
            if keyDraft.voicePreset != nil || role == .voice {
                nativeSpeech.toggleRecordingFromVoiceKey()
            } else {
                ShortcutInjection.postKeyDraft(keyDraft)
            }
        case .approve, .reject, .submit:
            ShortcutInjection.postKeyDraft(keyDraft)
        }
    }
}

private struct VibeBarIslandButtonStyle: ButtonStyle {
    var isProminent: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(
                isProminent
                    ? MacOSVibeBarDesignSystem.primaryTextColor
                    : MacOSVibeBarDesignSystem.secondaryTextColor
            )
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(
                        configuration.isPressed
                            ? MacOSVibeBarDesignSystem.pressedFillColor
                            : (isProminent
                                ? MacOSVibeBarDesignSystem.surfaceElevated
                                : MacOSVibeBarDesignSystem.hoverFillColor)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .strokeBorder(
                                isProminent
                                    ? MacOSVibeBarDesignSystem.strongStrokeColor
                                    : MacOSVibeBarDesignSystem.strokeColor,
                                lineWidth: 1
                            )
                    )
            )
    }
}
