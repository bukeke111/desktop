import SwiftUI

// MARK: - Sidebar chrome

struct AhakeySettingsBrandHeader: View {
    var body: some View {
        Text("AhaKey Studio")
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(AhakeySettingsTheme.primaryText)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct AhakeySettingsSidebarDeviceCard: View {
    @ObservedObject var bleManager: AhaKeyBLEManager

    private var isConnected: Bool { bleManager.isConnected }

    var body: some View {
        HStack(spacing: 10) {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(AhakeySettingsTheme.controlFill)
                .frame(width: 44, height: 44)
                .overlay(
                    Image(systemName: "keyboard")
                        .font(.system(size: 18))
                        .foregroundStyle(AhakeySettingsTheme.secondaryText)
                )

            VStack(alignment: .leading, spacing: 3) {
                Text(bleManager.deviceName ?? "AhaKey Mini")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(AhakeySettingsTheme.primaryText)
                    .lineLimit(1)
                HStack(spacing: 6) {
                    Circle()
                        .fill(isConnected ? Color.green : Color.orange)
                        .frame(width: 7, height: 7)
                    Text(isConnected ? "已连接" : "未连接")
                        .font(.system(size: 11))
                        .foregroundStyle(AhakeySettingsTheme.secondaryText)
                    Image(systemName: "battery.75percent")
                        .font(.system(size: 11))
                        .foregroundStyle(AhakeySettingsTheme.secondaryText)
                    Text(isConnected ? "\(bleManager.batteryLevel)%" : "—")
                        .font(.system(size: 11))
                        .foregroundStyle(AhakeySettingsTheme.secondaryText)
                }
            }

            Spacer(minLength: 0)

            Image(systemName: "chevron.right")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(AhakeySettingsTheme.tertiaryText)
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(AhakeySettingsTheme.controlFill)
        )
    }
}

struct AhakeySettingsSidebarUserCard: View {
    @ObservedObject private var account = CloudAccountManager.shared
    var onTap: (() -> Void)? = nil

    var body: some View {
        Button {
            onTap?()
        } label: {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.purple.opacity(0.85), AhakeySettingsTheme.accentBlue],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 32, height: 32)
                    Text(account.avatarInitial)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(account.sidebarTitle)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(AhakeySettingsTheme.primaryText)
                        .lineLimit(1)
                    Text(account.sidebarSubtitle)
                        .font(.system(size: 11))
                        .foregroundStyle(AhakeySettingsTheme.secondaryText)
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(AhakeySettingsTheme.tertiaryText)
            }
            .padding(8)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(AhakeySettingsTheme.controlFill)
            )
        }
        .buttonStyle(.plain)
        .disabled(onTap == nil)
    }
}

// MARK: - Global top chrome (AhaKey + 快捷图标，取代原设备状态栏)

struct AhakeySettingsGlobalTopBar: View {
    var brandName: String = "AhaKey"
    var onSettingsTap: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: 14) {
            Spacer(minLength: 0)
            Text(brandName)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(AhakeySettingsTheme.primaryText)

            HStack(spacing: 16) {
                topBarButton("gearshape", action: onSettingsTap)
                topBarIcon("bag")
            }
        }
        .padding(.horizontal, AhakeySettingsTheme.contentPadding)
        .padding(.vertical, 14)
        .background(AhakeySettingsTheme.sidebarBackground)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(AhakeySettingsTheme.divider)
                .frame(height: 1)
        }
    }

    private func topBarIcon(_ name: String) -> some View {
        Image(systemName: name)
            .font(.system(size: 15, weight: .medium))
            .foregroundStyle(AhakeySettingsTheme.secondaryText)
            .frame(width: 22, height: 22)
    }

    @ViewBuilder
    private func topBarButton(_ name: String, action: (() -> Void)?) -> some View {
        if let action {
            Button(action: action) {
                topBarIcon(name)
            }
            .buttonStyle(.plain)
        } else {
            topBarIcon(name)
        }
    }
}
