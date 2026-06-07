import SwiftUI

/// Inline diagnostics and folded configuration blocks for embedded Studio.
struct AhaKeyStudioDiagnosticsSection: View {
    @ObservedObject var bleManager: AhaKeyBLEManager
    @ObservedObject var voiceRelay: VoiceRelayService
    @ObservedObject var nativeSpeech: NativeSpeechTranscriptionService
    @ObservedObject var ahaType: AhaTypeTextOptimizer
    @ObservedObject var cloudAccount: CloudAccountManager

    var selectedMode: AhaKeyModeSlot
    var voiceKeyPreset: VoicePreset?
    var showsAhaTypeBlock: Bool = true
    var onSimulateVoiceKey: () -> Void
    var onShowCloudAccount: () -> Void

    private var nativeSpeechPermissionsReady: Bool {
        nativeSpeech.microphoneGranted &&
            nativeSpeech.speechRecognitionGranted &&
            nativeSpeech.siriEnabled &&
            nativeSpeech.dictationEnabled
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VoiceClientWorkspaceSection(labels: VoiceClientWorkspaceSection.studioDefault, presentation: .studioGroupBox)

            GroupBox("后台语音桥（详细）") {
                VStack(alignment: .leading, spacing: 10) {
                    Text(voiceRelay.lastPermissionCheckSummary)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    HStack(spacing: 10) {
                        Button("再次申请权限") {
                            requestPermissionsThenOpenPrivacySettingsIfNeeded(
                                bleManager: bleManager,
                                voiceRelay: voiceRelay,
                                nativeSpeech: nativeSpeech
                            )
                        }
                        .buttonStyle(.borderedProminent)
                        RestartToApplyPermissionsButton()
                    }
                }
                .padding(.top, 4)
            }

            GroupBox("苹果原生转写（详细）") {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 10) {
                        permissionBadge(title: "Siri", granted: nativeSpeech.siriEnabled)
                        permissionBadge(title: "听写", granted: nativeSpeech.dictationEnabled)
                    }
                    Text(nativeSpeech.lastPermissionCheckSummary)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    HStack(spacing: 8) {
                        RestartToApplyPermissionsButton()
                        if !nativeSpeechPermissionsReady {
                            Button("打开系统设置") { openNativeSpeechPrivacySettingsURL() }
                                .buttonStyle(.bordered)
                        }
                    }
                }
                .padding(.top, 4)
            }

            if let preset = voiceKeyPreset, preset == .typeless || preset == .wechat || preset == .doubao {
                GroupBox("Fn 语音输入法") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Typeless / 微信会注入 Fn 按住/松开；豆包会切到豆包输入源并放行真实 F18。")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Button("模拟按一次语音键") {
                            onSimulateVoiceKey()
                        }
                        .buttonStyle(.borderedProminent)
                        if let hint = voiceRelay.lastInspectorSimulateHint {
                            Text(hint)
                                .font(.caption)
                                .foregroundStyle(.orange)
                        }
                    }
                    .padding(.top, 4)
                }
            }

            if showsAhaTypeBlock {
                GroupBox("AhaType 状态") {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Toggle(isOn: Binding(
                                get: { ahaType.isEnabled },
                                set: { enabled in
                                    if enabled, !cloudAccount.isLoggedIn {
                                        onShowCloudAccount()
                                    } else {
                                        ahaType.setEnabled(enabled)
                                    }
                                }
                            )) {
                                Text("AhaType 云端整理")
                                    .font(.callout.weight(.semibold))
                            }
                            .toggleStyle(.switch)
                            Spacer()
                            Button("刷新") { ahaType.refreshFromDisk() }
                                .buttonStyle(.borderless)
                                .font(.caption)
                        }
                        Text(ahaType.statusMessage)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(ahaType.lastQuotaSummary)
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                    .padding(.top, 4)
                }
            }
        }
    }

    private func permissionBadge(title: String, granted: Bool) -> some View {
        HStack(spacing: 6) {
            Circle()
                .fill(granted ? Color.green : Color.orange)
                .frame(width: 8, height: 8)
            Text(title)
                .font(.caption.weight(.semibold))
            Text(granted ? "已开启" : "未开启")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 999)
                .fill(Color(nsColor: .controlBackgroundColor))
        )
    }
}

struct AhaKeyStudioEmbeddedConfigPanel: View {
    @ObservedObject var bleManager: AhaKeyBLEManager
    @ObservedObject var agentManager: AgentManager
    @ObservedObject var voiceRelay: VoiceRelayService
    @ObservedObject var nativeSpeech: NativeSpeechTranscriptionService
    @ObservedObject var ahaType: AhaTypeTextOptimizer
    @ObservedObject var cloudAccount: CloudAccountManager

    @Binding var previewGenerationRaw: String
    @Binding var showsDeviceInfo: Bool
    @Binding var showsCloudAccount: Bool

    var selectedMode: AhaKeyModeSlot
    var voiceKeyPreset: VoicePreset?
    var isEditingConfiguration: Bool
    var configurationModeDetail: String
    var isEffectivelyConnected: Bool

    var onRestoreModeDefaults: () -> Void
    var onReconnect: () -> Void
    var onInstallStartAgent: () -> Void
    var onSimulateVoiceKey: () -> Void
    var onShowAhaTypeLoginRequired: () -> Void

    private var previewGeneration: DeviceGeneration {
        DeviceGeneration(rawValue: previewGenerationRaw) ?? .x1
    }

    private var shouldShowInstallStart: Bool {
        !agentManager.isInstalled || !agentManager.hooksInstalled
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            embeddedSectionTitle(String(localized: "ahakey.settings.studio.deviceBluetooth"))

            GroupBox(String(localized: "ahakey.settings.studio.deviceBluetooth")) {
                VStack(alignment: .leading, spacing: 12) {
                    Picker(String(localized: "ahakey.settings.studio.devicePreview"), selection: $previewGenerationRaw) {
                        ForEach(DeviceGeneration.allCases) { gen in
                            Text(gen.displayName).tag(gen.rawValue)
                        }
                    }
                    .pickerStyle(.segmented)

                    if previewGeneration == .gen2 {
                        Text("Gen2 预览")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.purple)
                    }

                    HStack(spacing: 10) {
                        Button(String(localized: "ahakey.settings.studio.restoreModeDefaults")) {
                            onRestoreModeDefaults()
                        }
                        .buttonStyle(.bordered)

                        Button(String(localized: "ahakey.settings.studio.reconnectDevice")) {
                            onReconnect()
                        }
                        .buttonStyle(.bordered)
                    }

                    Button(String(localized: "ahakey.settings.studio.deviceInfoAgent")) {
                        showsDeviceInfo = true
                    }
                    .buttonStyle(.bordered)
                }
                .padding(.top, 4)
            }

            embeddedSectionTitle(String(localized: "ahakey.settings.studio.agentSection"))

            GroupBox(String(localized: "ahakey.settings.studio.agentSection")) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 8) {
                        Circle()
                            .fill(isEditingConfiguration ? Color.blue : Color.green)
                            .frame(width: 8, height: 8)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(isEditingConfiguration
                                 ? String(localized: "ahakey.settings.studio.editingConfig")
                                 : String(localized: "ahakey.settings.studio.keyboardControl"))
                                .font(.callout.weight(.semibold))
                            Text(configurationModeDetail)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                        }
                    }

                    agentReadinessBlock

                    if shouldShowInstallStart {
                        Button(String(localized: "ahakey.settings.studio.installStartAgent")) {
                            onInstallStartAgent()
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(agentManager.isAgentOperationInProgress)
                    }
                }
                .padding(.top, 4)
            }

            embeddedSectionTitle(String(localized: "ahakey.settings.studio.voiceDiagnostics"))

            AhaKeyStudioDiagnosticsSection(
                bleManager: bleManager,
                voiceRelay: voiceRelay,
                nativeSpeech: nativeSpeech,
                ahaType: ahaType,
                cloudAccount: cloudAccount,
                selectedMode: selectedMode,
                voiceKeyPreset: voiceKeyPreset,
                showsAhaTypeBlock: false,
                onSimulateVoiceKey: onSimulateVoiceKey,
                onShowCloudAccount: onShowAhaTypeLoginRequired
            )

            embeddedSectionTitle(String(localized: "ahakey.settings.studio.cloudSection"))

            GroupBox(String(localized: "ahakey.settings.studio.cloudSection")) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 7) {
                        Circle()
                            .fill(ahaType.isEnabled ? Color.green : Color.gray.opacity(0.55))
                            .frame(width: 8, height: 8)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(ahaType.isEnabled
                                 ? String(localized: "ahakey.settings.studio.ahatypeOn")
                                 : String(localized: "ahakey.settings.studio.ahatypeOff"))
                                .font(.callout.weight(.semibold))
                            Text(ahaType.isEnabled
                                 ? String(localized: "ahakey.settings.studio.ahatypeOnDetail")
                                 : String(localized: "ahakey.settings.studio.ahatypeOffDetail"))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Toggle("", isOn: Binding(
                            get: { ahaType.isEnabled },
                            set: { enabled in
                                if enabled, !cloudAccount.isLoggedIn {
                                    onShowAhaTypeLoginRequired()
                                } else {
                                    ahaType.setEnabled(enabled)
                                }
                            }
                        ))
                        .labelsHidden()
                        .toggleStyle(.switch)
                        .controlSize(.small)
                    }

                    HStack(spacing: 10) {
                        Button(String(localized: "ahakey.settings.studio.cloudAccount")) {
                            showsCloudAccount = true
                        }
                        .buttonStyle(.bordered)

                        Button(String(localized: "ahakey.settings.studio.refreshAhaType")) {
                            ahaType.refreshFromDisk()
                        }
                        .buttonStyle(.bordered)
                    }

                    if cloudAccount.isLoggedIn {
                        Text(cloudAccount.statusMessage)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.top, 4)
            }
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private var agentReadinessBlock: some View {
        let agentReady = agentManager.isInstalled && agentManager.isRunning && agentManager.hooksInstalled
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: agentReady ? "checkmark.seal.fill" : "exclamationmark.circle.fill")
                    .foregroundStyle(agentReady ? .green : .orange)
                Text(agentReady
                     ? String(localized: "ahakey.settings.studio.agentReady")
                     : String(localized: "ahakey.settings.studio.agentNotReady"))
                    .font(.callout)
            }
            if !agentReady {
                VStack(alignment: .leading, spacing: 4) {
                    agentChecklistRow(label: "LaunchAgent 已安装", ok: agentManager.isInstalled)
                    agentChecklistRow(label: "Agent 已连接蓝牙", ok: agentManager.isRunning)
                    agentChecklistRow(label: "Claude / Cursor / Codex / Kimi Hook 已配置", ok: agentManager.hooksInstalled)
                }
            }
        }
    }

    private func agentChecklistRow(label: String, ok: Bool) -> some View {
        HStack(spacing: 6) {
            Image(systemName: ok ? "checkmark.circle.fill" : "xmark.circle")
                .foregroundStyle(ok ? .green : .secondary)
                .font(.caption)
            Text(label)
                .font(.caption)
                .foregroundStyle(ok ? .primary : .secondary)
        }
    }

    private func embeddedSectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(AhaKeyStudioEmbeddedTheme.secondaryText)
    }
}
