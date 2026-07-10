import SwiftUI

/// AhaKey settings window chrome (dark, card-based).
enum AhakeySettingsTheme {
    static let windowBackground = Color(red: 0.11, green: 0.11, blue: 0.12)
    static let sidebarBackground = Color(red: 0.09, green: 0.09, blue: 0.10)
    static let contentBackground = Color(red: 0.11, green: 0.11, blue: 0.12)
    static let cardBackground = Color(red: 0.16, green: 0.16, blue: 0.17)
    static let cardHover = Color(red: 0.19, green: 0.19, blue: 0.20)

    static let primaryText = Color.white.opacity(0.95)
    static let secondaryText = Color.white.opacity(0.45)
    static let tertiaryText = Color.white.opacity(0.32)

    static let accentBlue = Color(red: 0.04, green: 0.52, blue: 1.0)
    static let proGold = Color(red: 0.85, green: 0.72, blue: 0.38)
    static let dangerText = Color(red: 1.0, green: 0.42, blue: 0.38)

    static let sidebarSelection = Color.white.opacity(0.08)
    static let controlFill = Color.white.opacity(0.10)
    static let divider = Color.white.opacity(0.06)

    static let sidebarWidth: CGFloat = 220
    static let contentPadding: CGFloat = 28
    static let cardCornerRadius: CGFloat = 14
    static let rowPaddingH: CGFloat = 18
    static let rowPaddingV: CGFloat = 14

    static let pageTitleFont = Font.system(size: 26, weight: .bold)
    static let sectionTitleFont = Font.system(size: 13, weight: .semibold)
    static let rowTitleFont = Font.system(size: 14, weight: .medium)
    static let rowSubtitleFont = Font.system(size: 12, weight: .regular)
    static let sidebarItemFont = Font.system(size: 13, weight: .medium)
}
