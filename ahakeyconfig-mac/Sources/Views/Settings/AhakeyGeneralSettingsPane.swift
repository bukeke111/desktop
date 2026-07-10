import SwiftUI

struct AhakeyGeneralSettingsPane: View {
    @ObservedObject var bleManager: AhaKeyBLEManager
    var onClose: () -> Void
    var onOpenUserCenter: (() -> Void)? = nil

    @StateObject private var cloudAccount = CloudAccountManager.shared
    @StateObject private var optimizer = AhaTypeTextOptimizer.shared
    @ObservedObject private var agentManager = AgentManager.shared

    @State private var apiKeyDraft = AhakeyGeneralSettingsStore.agentAPIKey
    @State private var apiKeyRevealed = false
    @State private var apiKeySavedMessage: String?
    @FocusState private var apiKeyFocused: Bool

    var body: some View {
        ScrollView(.vertical, showsIndicators: true) {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 10) {
                    Button(action: onClose) {
                        Label("返回", systemImage: "chevron.left")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(AhakeySettingsTheme.secondaryText)
                    }
                    .buttonStyle(.plain)

                    Text("偏好配置")
                        .font(AhakeySettingsTheme.pageTitleFont)
                        .foregroundStyle(AhakeySettingsTheme.primaryText)

                    Text("应用偏好与接入配置。账号登录请到侧栏左下「用户中心」。")
                        .font(AhakeySettingsTheme.rowSubtitleFont)
                        .foregroundStyle(AhakeySettingsTheme.secondaryText)
                }

                agentAPISection
                ahaTypeSection
                bluetoothOwnerSection
            }
            .padding(.horizontal, AhakeySettingsTheme.contentPadding)
            .padding(.top, 20)
            .padding(.bottom, 28)
        }
        .onAppear {
            apiKeyDraft = AhakeyGeneralSettingsStore.agentAPIKey
            optimizer.refreshFromDisk()
        }
    }

    private var agentAPISection: some View {
        AhakeySettingsCard(sectionTitle: "Agent 接入") {
            VStack(alignment: .leading, spacing: 12) {
                Text("API Key")
                    .font(AhakeySettingsTheme.rowTitleFont)
                    .foregroundStyle(AhakeySettingsTheme.primaryText)

                HStack(spacing: 8) {
                    Group {
                        if apiKeyRevealed {
                            TextField("sk-...", text: $apiKeyDraft)
                                .textFieldStyle(.plain)
                        } else {
                            SecureField("sk-...", text: $apiKeyDraft)
                                .textFieldStyle(.plain)
                        }
                    }
                    .font(.system(size: 13, design: .monospaced))
                    .focused($apiKeyFocused)

                    Button {
                        apiKeyRevealed.toggle()
                    } label: {
                        Image(systemName: apiKeyRevealed ? "eye.slash" : "eye")
                            .foregroundStyle(AhakeySettingsTheme.secondaryText)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(AhakeySettingsTheme.controlFill)
                )

                HStack(spacing: 10) {
                    Button("保存") {
                        AhakeyGeneralSettingsStore.setAgentAPIKey(apiKeyDraft)
                        apiKeySavedMessage = "已保存"
                    }
                    .buttonStyle(.borderedProminent)

                    if !AhakeyGeneralSettingsStore.agentAPIKey.isEmpty {
                        Text("当前：\(AhakeyGeneralSettingsStore.maskedAgentAPIKey)")
                            .font(AhakeySettingsTheme.rowSubtitleFont)
                            .foregroundStyle(AhakeySettingsTheme.secondaryText)
                    }
                }

                if let apiKeySavedMessage {
                    Text(apiKeySavedMessage)
                        .font(AhakeySettingsTheme.rowSubtitleFont)
                        .foregroundStyle(Color.green.opacity(0.85))
                }
            }
            .padding(.horizontal, AhakeySettingsTheme.rowPaddingH)
            .padding(.vertical, AhakeySettingsTheme.rowPaddingV)
        }
    }

    private var ahaTypeSection: some View {
        AhakeySettingsCard(sectionTitle: "AhaType") {
            AhakeySettingsToggleRow(
                title: "启用 AhaType 云端整理",
                subtitle: "语音转写完成后先经云端整理再粘贴；失败时回退原始转写。",
                isOn: Binding(
                    get: { optimizer.isEnabled },
                    set: { enabled in
                        if enabled, !cloudAccount.isLoggedIn {
                            onOpenUserCenter?()
                            return
                        }
                        optimizer.setEnabled(enabled)
                    }
                )
            )
            AhakeySettingsCardDivider()
            VStack(alignment: .leading, spacing: 8) {
                Text(optimizer.statusMessage)
                    .font(AhakeySettingsTheme.rowSubtitleFont)
                    .foregroundStyle(AhakeySettingsTheme.secondaryText)
                Text(optimizer.lastQuotaSummary)
                    .font(.system(size: 11))
                    .foregroundStyle(AhakeySettingsTheme.tertiaryText)

                if !cloudAccount.isLoggedIn {
                    Button {
                        onOpenUserCenter?()
                    } label: {
                        HStack(spacing: 6) {
                            Text("去用户中心登录")
                                .font(AhakeySettingsTheme.rowTitleFont)
                            Image(systemName: "arrow.right")
                                .font(.system(size: 11, weight: .semibold))
                        }
                        .foregroundStyle(AhakeySettingsTheme.accentBlue)
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 4)
                }
            }
            .padding(.horizontal, AhakeySettingsTheme.rowPaddingH)
            .padding(.vertical, 12)
        }
    }

    private var bluetoothOwnerSection: some View {
        AhakeySettingsCard(sectionTitle: "蓝牙占用方") {
            VStack(alignment: .leading, spacing: 10) {
                Picker("连接方", selection: bluetoothOwnerSelection) {
                    ForEach(BluetoothConnectionOwner.allCases) { owner in
                        Text(owner.title).tag(owner)
                    }
                }
                .pickerStyle(.segmented)

                Text(agentManager.bluetoothConnectionOwner.shortDetail)
                    .font(AhakeySettingsTheme.rowSubtitleFont)
                    .foregroundStyle(AhakeySettingsTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, AhakeySettingsTheme.rowPaddingH)
            .padding(.vertical, 12)
        }
    }

    private var bluetoothOwnerSelection: Binding<BluetoothConnectionOwner> {
        Binding(
            get: { agentManager.bluetoothConnectionOwner },
            set: { agentManager.setBluetoothConnectionOwner($0, bleManager: bleManager) }
        )
    }
}
