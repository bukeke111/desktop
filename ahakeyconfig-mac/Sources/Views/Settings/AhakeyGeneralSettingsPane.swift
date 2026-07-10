import SwiftUI

struct AhakeyGeneralSettingsPane: View {
    @ObservedObject var bleManager: AhaKeyBLEManager
    var onClose: () -> Void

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
                HStack {
                    Button(action: onClose) {
                        Label("返回", systemImage: "chevron.left")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(AhakeySettingsTheme.secondaryText)
                    }
                    .buttonStyle(.plain)

                    Spacer(minLength: 0)
                }

                Text("通用设置")
                    .font(AhakeySettingsTheme.pageTitleFont)
                    .foregroundStyle(AhakeySettingsTheme.primaryText)

                agentAPISection
                ahaTypeSection
                cloudAccountSection
                bluetoothOwnerSection
            }
            .padding(.horizontal, AhakeySettingsTheme.contentPadding)
            .padding(.top, 20)
            .padding(.bottom, 28)
        }
        .onAppear {
            apiKeyDraft = AhakeyGeneralSettingsStore.agentAPIKey
            optimizer.refreshFromDisk()
            if cloudAccount.isLoggedIn {
                cloudAccount.refreshProfile()
            }
        }
        .alert("云端账号", isPresented: Binding(
            get: { cloudAccount.alertMessage != nil },
            set: { if !$0 { cloudAccount.alertMessage = nil } }
        )) {
            Button("好", role: .cancel) { cloudAccount.alertMessage = nil }
        } message: {
            Text(cloudAccount.alertMessage ?? "")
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
                    set: { optimizer.setEnabled($0) }
                )
            )
            AhakeySettingsCardDivider()
            VStack(alignment: .leading, spacing: 4) {
                Text(optimizer.statusMessage)
                    .font(AhakeySettingsTheme.rowSubtitleFont)
                    .foregroundStyle(AhakeySettingsTheme.secondaryText)
                Text(optimizer.lastQuotaSummary)
                    .font(.system(size: 11))
                    .foregroundStyle(AhakeySettingsTheme.tertiaryText)
            }
            .padding(.horizontal, AhakeySettingsTheme.rowPaddingH)
            .padding(.vertical, 12)
        }
    }

    private var cloudAccountSection: some View {
        AhakeySettingsCard(sectionTitle: "云端账号") {
            if cloudAccount.isLoggedIn {
                VStack(alignment: .leading, spacing: 10) {
                    Text(cloudAccount.profileSummary)
                        .font(AhakeySettingsTheme.rowSubtitleFont)
                        .foregroundStyle(AhakeySettingsTheme.secondaryText)
                        .textSelection(.enabled)

                    HStack(spacing: 10) {
                        Button("刷新额度") { cloudAccount.refreshProfile() }
                            .buttonStyle(.bordered)
                        Button("退出登录") { cloudAccount.logout() }
                            .buttonStyle(.bordered)
                    }
                    .disabled(cloudAccount.isBusy)
                }
                .padding(.horizontal, AhakeySettingsTheme.rowPaddingH)
                .padding(.vertical, 12)
            } else {
                VStack(alignment: .leading, spacing: 10) {
                    TextField("手机号", text: $cloudAccount.phone)
                        .textFieldStyle(.roundedBorder)
                    SecureField("密码", text: $cloudAccount.password)
                        .textFieldStyle(.roundedBorder)
                    Toggle("记住密码", isOn: $cloudAccount.rememberPassword)
                        .toggleStyle(.switch)

                    HStack(spacing: 10) {
                        Button("登录") { cloudAccount.login() }
                            .buttonStyle(.borderedProminent)
                        Button("注册") { cloudAccount.register() }
                            .buttonStyle(.bordered)
                    }
                    .disabled(cloudAccount.isBusy)

                    Text(cloudAccount.statusMessage)
                        .font(AhakeySettingsTheme.rowSubtitleFont)
                        .foregroundStyle(AhakeySettingsTheme.secondaryText)
                }
                .padding(.horizontal, AhakeySettingsTheme.rowPaddingH)
                .padding(.vertical, 12)
            }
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
