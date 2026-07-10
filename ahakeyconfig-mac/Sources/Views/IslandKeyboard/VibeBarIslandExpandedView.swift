import AppKit
import SwiftUI
import VibeBar

/// Open Island Dev 同款：灵动岛展开后展示 1:1 虚拟键盘画布（含 Gen2 磁吸底座）。
struct VibeBarIslandExpandedView: View {
    @ObservedObject var bleManager: AhaKeyBLEManager
    @ObservedObject var state: VibeBarState

    @StateObject private var voiceRelay = VoiceRelayService.shared
    @StateObject private var nativeSpeech = NativeSpeechTranscriptionService.shared
    @State private var studioDraft: AhaKeyStudioDraft = AhaKeyStudioStore.load() ?? .default
    @State private var magneticModuleState: MagneticModuleState = MagneticModuleStateStore.load()
    @AppStorage(VibeBarIslandSoundSettings.mutedDefaultsKey) private var isIslandSoundMuted = false
    @State private var showingQuitConfirmation = false

    private var activeMode: AhaKeyModeSlot {
        AhaKeyModeSlot(rawValue: bleManager.workMode) ?? .mode0
    }

    private var modeDraft: AhaKeyModeDraft {
        studioDraft.draft(for: activeMode)
    }

    private var highlightedPart: AhaKeyStudioPart {
        if nativeSpeech.isRecording || state.voiceRecording {
            return AhaKeyKeyRole.voice.part
        }
        return .key1
    }

    /// DynamicNotchKit 会把展开内容整体下推一个刘海高度；整行顶栏需上移到刘海区域。
    private let notchLaneHeaderOffset: CGFloat = -34

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            headerRow
                .offset(y: notchLaneHeaderOffset)

            AhaKeyIslandKeyboardCanvasView(
                modeDraft: modeDraft,
                selectedPart: highlightedPart,
                lightBarPreview: .aiRunning,
                switchTitle: bleManager.switchState == 0 ? "Auto" : "Manual",
                dirtyParts: [],
                deviceGeneration: .gen2,
                magneticModuleState: magneticModuleState,
                workMode: bleManager.workMode,
                onSelect: handleCanvasPartSelect,
                onModeSwitch: openMainWindow,
                onKeySimulate: handleVirtualKeyPress,
                liveLightMode: liveCanvasLightMode,
                liveIDEStateValue: bleManager.liveIDEStateValue,
                switchState: bleManager.switchState,
                appearance: .vibeBarEmbedded
            )
            .aspectRatio(KeyboardCanvasAppearance.vibeBarEmbedded.layout.aspectRatio, contentMode: .fit)
            .frame(maxWidth: .infinity)

            capabilityRow
        }
        .frame(width: state.islandWidth)
        .foregroundStyle(.white)
        .padding(.top, max(0, -notchLaneHeaderOffset))
        .background {
            Color.clear
                .padding(.top, notchLaneHeaderOffset)
                .contentShape(Rectangle())
        }
        .contentShape(Rectangle())
        .onHover { state.onIslandHoverChanged?($0) }
        .alert("退出 AhaKey Studio？", isPresented: $showingQuitConfirmation) {
            Button("退出", role: .destructive) {
                NSApplication.shared.terminate(nil)
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("将关闭主窗口与灵动岛。")
        }
        .onAppear {
            state.onIslandAppear?()
            studioDraft = AhaKeyStudioStore.load() ?? .default
            magneticModuleState = MagneticModuleStateStore.load()
            bleManager.magneticModuleState = magneticModuleState
            voiceRelay.updateRoutes(from: studioDraft)
        }
        .onChange(of: magneticModuleState) { newValue in
            MagneticModuleStateStore.save(newValue)
            bleManager.magneticModuleState = newValue
        }
    }

    private var headerRow: some View {
        HStack(alignment: .center, spacing: 10) {
            Image(systemName: "sparkles.rectangle.stack")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Color(red: 0.337, green: 0.761, blue: 1.0))
                .frame(width: 22, height: 22)

            Text("VibeBar")
                .font(.system(size: 14, weight: .semibold))
                .lineLimit(1)

            VibeBarIslandDeviceStatusIcons(state: state)

            Spacer(minLength: 8)

            VibeBarIslandMenuBar(
                isSoundMuted: $isIslandSoundMuted,
                onOpenMainWindow: openMainWindow,
                onQuit: { showingQuitConfirmation = true }
            )
        }
        .padding(.horizontal, 18)
        .frame(height: 32, alignment: .center)
    }

    private var capabilityRow: some View {
        HStack(spacing: 8) {
            islandAction("VoiceAgent", systemName: "waveform") { state.onOpenVoiceAgent?() }
            islandAction("Device", systemName: "battery.75percent") { state.onOpenDevice?() }
            islandAction("Approve", systemName: "checkmark.circle") { state.onOpenApprove?() }
            islandAction("OLED", systemName: "rectangle.inset.filled") { state.onOpenOLED?() }
        }
    }

    private func islandAction(_ title: String, systemName: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: systemName)
                    .font(.system(size: 14, weight: .semibold))
                Text(title)
                    .font(.system(size: 10, weight: .semibold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var liveCanvasLightMode: Int? {
        guard bleManager.isConnected, activeMode.rawValue == bleManager.workMode else { return nil }
        return bleManager.lightMode
    }

    private func handleCanvasPartSelect(_ part: AhaKeyStudioPart) {
        switch part {
        case .key1, .key2, .key3, .key4:
            break
        case .magneticPort:
            openMainWindow()
            StudioNavigationRouter.shared.navigate(to: .device, part: .magneticPort)
        case .oledDisplay:
            openMainWindow()
            StudioNavigationRouter.shared.navigate(to: .oled)
        case .lightBar:
            openMainWindow()
            StudioNavigationRouter.shared.navigate(to: .voiceAgent)
        case .toggleSwitch:
            openMainWindow()
            StudioNavigationRouter.shared.navigate(to: .approve)
        }
    }

    private func openMainWindow() {
        state.onOpenMainWindow?()
        state.onIslandCompact?()
        StudioNavigationRouter.shared.selectSettingsTab(.hardware)
    }

    private func handleVirtualKeyPress(_ role: AhaKeyKeyRole) {
        let keyDraft = modeDraft.key(for: role)
        switch role {
        case .voice:
            nativeSpeech.toggleRecordingFromVoiceKey()
        case .approve, .reject, .submit:
            if keyDraft.shortcut.isConfigured {
                ShortcutInjection.postKeyDraft(keyDraft)
            }
        }
    }
}
