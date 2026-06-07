import SwiftUI

/// Dark settings chrome for `AhaKeyStudioView` when embedded in VibeBar Settings.
/// Color values mirror `AhakeySettingsTheme` in OpenIslandApp (AhaKeyCore cannot import it).
enum AhaKeyStudioEmbeddedTheme {
    static let windowBackground = Color(red: 0.11, green: 0.11, blue: 0.12)
    static let contentBackground = Color(red: 0.11, green: 0.11, blue: 0.12)
    static let cardBackground = Color(red: 0.16, green: 0.16, blue: 0.17)
    static let cardHover = Color(red: 0.19, green: 0.19, blue: 0.20)

    static let primaryText = Color.white.opacity(0.95)
    static let secondaryText = Color.white.opacity(0.45)
    static let tertiaryText = Color.white.opacity(0.32)

    static let accentBlue = Color(red: 0.04, green: 0.52, blue: 1.0)
    static let divider = Color.white.opacity(0.06)
    static let controlFill = Color.white.opacity(0.10)
}

enum AhaKeyStudioPresentation {
    case standalone
    case embeddedClient
}
