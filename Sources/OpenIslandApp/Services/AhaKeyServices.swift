import Combine
import Foundation

/// Shared AhaKey hardware + voice services for VibeBar settings and expanded island.
@MainActor
final class AhaKeyServices: ObservableObject {
    static let shared = AhaKeyServices()

    let bleManager = AhaKeyBLEManager()
    let voiceRelay = VoiceRelayService.shared
    let nativeSpeech = NativeSpeechTranscriptionService.shared
    let agentManager = AgentManager.shared

    private var speechObservers: [AnyCancellable] = []
    private weak var appModel: AppModel?
    private var isStarted = false

    private init() {}

    func attach(appModel: AppModel) {
        self.appModel = appModel
        wireSpeechToAppModel()
    }

    func startIfNeeded() {
        guard !isStarted else { return }
        isStarted = true

        voiceRelay.start()
        nativeSpeech.start()
        bleManager.refreshBluetoothAuthorization()
        agentManager.applyStoredBluetoothPreferenceOnLaunch(bleManager: bleManager)
    }

    private func wireSpeechToAppModel() {
        speechObservers.removeAll()

        nativeSpeech.$transcriptPreview
            .receive(on: DispatchQueue.main)
            .sink { [weak self] preview in
                guard let self, let model = self.appModel else { return }
                if nativeSpeech.isRecording {
                    model.closedIslandVoiceInputPhase = .listening
                    model.setVoiceInputLiveTranscriptForSTT(preview)
                    if model.notchStatus == .closed {
                        model.notchOpen(reason: .click, surface: .sessionList())
                    }
                    model.expandedIslandContentMode = .virtualKeyboard
                }
            }
            .store(in: &speechObservers)

        nativeSpeech.$isRecording
            .receive(on: DispatchQueue.main)
            .sink { [weak self] recording in
                guard let self, let model = self.appModel else { return }
                if recording {
                    model.closedIslandVoiceInputPhase = .listening
                    model.expandedIslandContentMode = .virtualKeyboard
                } else if model.closedIslandVoiceInputPhase == .listening {
                    model.closedIslandVoiceInputPhase = .awaitingResponse
                    Task { @MainActor in
                        try? await Task.sleep(for: .milliseconds(400))
                        if model.closedIslandVoiceInputPhase == .awaitingResponse {
                            model.closedIslandVoiceInputPhase = .idle
                        }
                    }
                }
            }
            .store(in: &speechObservers)

        nativeSpeech.$lastCommittedText
            .receive(on: DispatchQueue.main)
            .sink { [weak self] text in
                guard let self, let model = self.appModel, !text.isEmpty else { return }
                model.voiceInputHistory.append(
                    VoiceInputHistoryEntry(id: UUID(), createdAt: Date(), text: text)
                )
                model.voiceInputLiveTranscript = ""
            }
            .store(in: &speechObservers)

        voiceRelay.$isListening
            .removeDuplicates()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] listening in
                guard let self, let model = self.appModel, listening else { return }
                model.closedIslandVoiceInputPhase = .listening
                model.expandedIslandContentMode = .virtualKeyboard
                if model.notchStatus == .closed {
                    model.notchOpen(reason: .click, surface: .sessionList())
                }
            }
            .store(in: &speechObservers)
    }
}
