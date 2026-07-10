import SwiftUI

/// 插件市场占位页（顶栏购物入口）；完整市场能力后续接入。
struct AhakeyPluginMarketPlaceholderPane: View {
    var onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 12) {
                Button(action: onClose) {
                    Label("返回", systemImage: "chevron.left")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(AhakeySettingsTheme.secondaryText)
                }
                .buttonStyle(.plain)

                Spacer(minLength: 0)
            }
            .padding(.horizontal, AhakeySettingsTheme.contentPadding)
            .padding(.top, 20)
            .padding(.bottom, 12)

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 10) {
                        Image(systemName: "bag.fill")
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundStyle(AhakeySettingsTheme.accentBlue)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("插件市场")
                                .font(AhakeySettingsTheme.pageTitleFont)
                                .foregroundStyle(AhakeySettingsTheme.primaryText)
                            Text("浏览与安装扩展插件，功能开发中。")
                                .font(AhakeySettingsTheme.rowSubtitleFont)
                                .foregroundStyle(AhakeySettingsTheme.secondaryText)
                        }
                    }

                    HStack(spacing: 10) {
                        Image(systemName: "square.dashed")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundStyle(AhakeySettingsTheme.tertiaryText)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("市场货架即将上线")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(AhakeySettingsTheme.primaryText)
                            Text("入口已预留在右上角；后续可在此发现、安装与管理插件。")
                                .font(.system(size: 12))
                                .foregroundStyle(AhakeySettingsTheme.secondaryText)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, minHeight: 88, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .strokeBorder(
                                style: StrokeStyle(lineWidth: 1, dash: [5, 4])
                            )
                            .foregroundStyle(AhakeySettingsTheme.divider)
                    )
                }
                .padding(.horizontal, AhakeySettingsTheme.contentPadding)
                .padding(.bottom, 28)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(AhakeySettingsTheme.contentBackground)
    }
}
