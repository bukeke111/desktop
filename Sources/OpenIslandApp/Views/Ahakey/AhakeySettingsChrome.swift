import SwiftUI

// MARK: - Root chrome

struct AhakeySettingsSidebarItem: Identifiable, Hashable {
    let tab: SettingsTab
    let icon: String

    var id: String { tab.id }
}

struct AhakeySettingsRootChrome<Sidebar: View, Detail: View>: View {
    @ViewBuilder var sidebar: () -> Sidebar
    @ViewBuilder var detail: () -> Detail

    var body: some View {
        HStack(spacing: 0) {
            sidebar()
                .frame(width: AhakeySettingsTheme.sidebarWidth)
                .background(AhakeySettingsTheme.sidebarBackground)

            detail()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(AhakeySettingsTheme.contentBackground)
        }
        .background(AhakeySettingsTheme.windowBackground)
    }
}

struct AhakeySettingsTopBar: View {
    var brandName: String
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
                topBarIcon("person.crop.circle")
            }
        }
        .padding(.horizontal, AhakeySettingsTheme.contentPadding)
        .padding(.top, 16)
        .padding(.bottom, 8)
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

// MARK: - Sidebar

struct AhakeySettingsSidebar: View {
  let items: [AhakeySettingsSidebarItem]
  @Binding var selection: SettingsTab
  let proTitle: String
  let lang: LanguageManager

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      VStack(alignment: .leading, spacing: 4) {
        ForEach(items) { item in
          sidebarRow(item)
        }
      }
      .padding(.top, 52)
      .padding(.horizontal, 10)

      Spacer(minLength: 0)

      Button {
        // Pro+ placeholder — no-op for internal beta
      } label: {
        HStack(spacing: 4) {
          Text(proTitle)
            .font(.system(size: 12, weight: .medium))
          Text("👑")
            .font(.system(size: 11))
        }
        .foregroundStyle(AhakeySettingsTheme.proGold)
        .frame(maxWidth: .infinity, alignment: .leading)
      }
      .buttonStyle(.plain)
      .padding(.horizontal, 16)
      .padding(.bottom, 18)
    }
    .frame(maxHeight: .infinity)
  }

  private func sidebarRow(_ item: AhakeySettingsSidebarItem) -> some View {
    let isSelected = selection == item.tab
    return Button {
      selection = item.tab
    } label: {
      HStack(spacing: 10) {
        Image(systemName: item.icon)
          .font(.system(size: 14, weight: .medium))
          .foregroundStyle(isSelected ? AhakeySettingsTheme.primaryText : AhakeySettingsTheme.secondaryText)
          .frame(width: 18)

        Text(item.tab.sidebarLabel(lang))
          .font(AhakeySettingsTheme.sidebarItemFont)
          .foregroundStyle(isSelected ? AhakeySettingsTheme.primaryText : AhakeySettingsTheme.secondaryText)

        Spacer(minLength: 0)
      }
      .padding(.horizontal, 12)
      .padding(.vertical, 9)
      .background(
        RoundedRectangle(cornerRadius: 10, style: .continuous)
          .fill(isSelected ? AhakeySettingsTheme.sidebarSelection : Color.clear)
      )
    }
    .buttonStyle(.plain)
  }
}

// MARK: - Detail scaffold

struct AhakeySettingsDetailScaffold<Content: View>: View {
  let title: String
  let brandName: String
  var onSettingsTap: (() -> Void)? = nil
  @ViewBuilder var content: () -> Content

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      AhakeySettingsTopBar(brandName: brandName, onSettingsTap: onSettingsTap)

      ScrollView(.vertical, showsIndicators: true) {
        VStack(alignment: .leading, spacing: 20) {
          Text(title)
            .font(AhakeySettingsTheme.pageTitleFont)
            .foregroundStyle(AhakeySettingsTheme.primaryText)
            .padding(.bottom, 4)

          content()
        }
        .padding(.horizontal, AhakeySettingsTheme.contentPadding)
        .padding(.bottom, 28)
      }
    }
  }
}

// MARK: - Cards & rows

struct AhakeySettingsCard<Content: View>: View {
  let sectionTitle: String?
  @ViewBuilder var content: () -> Content

  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      if let sectionTitle {
        Text(sectionTitle)
          .font(AhakeySettingsTheme.sectionTitleFont)
          .foregroundStyle(AhakeySettingsTheme.secondaryText)
          .padding(.leading, 4)
      }

      VStack(spacing: 0) {
        content()
      }
      .background(
        RoundedRectangle(cornerRadius: AhakeySettingsTheme.cardCornerRadius, style: .continuous)
          .fill(AhakeySettingsTheme.cardBackground)
      )
    }
  }
}

struct AhakeySettingsToggleRow: View {
  let title: String
  let subtitle: String?
  @Binding var isOn: Bool

  var body: some View {
    HStack(alignment: .center, spacing: 12) {
      VStack(alignment: .leading, spacing: 3) {
        Text(title)
          .font(AhakeySettingsTheme.rowTitleFont)
          .foregroundStyle(AhakeySettingsTheme.primaryText)
        if let subtitle, !subtitle.isEmpty {
          Text(subtitle)
            .font(AhakeySettingsTheme.rowSubtitleFont)
            .foregroundStyle(AhakeySettingsTheme.secondaryText)
            .fixedSize(horizontal: false, vertical: true)
        }
      }

      Spacer(minLength: 8)

      Toggle("", isOn: $isOn)
        .labelsHidden()
        .toggleStyle(.switch)
        .tint(AhakeySettingsTheme.accentBlue)
    }
    .padding(.horizontal, AhakeySettingsTheme.rowPaddingH)
    .padding(.vertical, AhakeySettingsTheme.rowPaddingV)
  }
}

struct AhakeySettingsMenuPickerRow<Label: View>: View {
  let title: String
  let subtitle: String?
  @ViewBuilder var label: () -> Label

  var body: some View {
    HStack(alignment: .center, spacing: 12) {
      VStack(alignment: .leading, spacing: 3) {
        Text(title)
          .font(AhakeySettingsTheme.rowTitleFont)
          .foregroundStyle(AhakeySettingsTheme.primaryText)
        if let subtitle, !subtitle.isEmpty {
          Text(subtitle)
            .font(AhakeySettingsTheme.rowSubtitleFont)
            .foregroundStyle(AhakeySettingsTheme.secondaryText)
            .fixedSize(horizontal: false, vertical: true)
        }
      }

      Spacer(minLength: 8)

      label()
    }
    .padding(.horizontal, AhakeySettingsTheme.rowPaddingH)
    .padding(.vertical, AhakeySettingsTheme.rowPaddingV)
  }
}

struct AhakeySettingsCardDivider: View {
  var body: some View {
    Rectangle()
      .fill(AhakeySettingsTheme.divider)
      .frame(height: 1)
      .padding(.leading, AhakeySettingsTheme.rowPaddingH)
  }
}

struct AhakeySettingsPickerButton: View {
  let title: String

  var body: some View {
    HStack(spacing: 6) {
      Text(title)
        .font(.system(size: 13, weight: .medium))
        .foregroundStyle(AhakeySettingsTheme.primaryText)
      Image(systemName: "chevron.up.chevron.down")
        .font(.system(size: 9, weight: .semibold))
        .foregroundStyle(AhakeySettingsTheme.tertiaryText)
    }
    .padding(.horizontal, 12)
    .padding(.vertical, 7)
    .background(
      RoundedRectangle(cornerRadius: 8, style: .continuous)
        .fill(AhakeySettingsTheme.controlFill)
    )
  }
}

extension SettingsTab {
  func label(_ lang: LanguageManager) -> String {
    sidebarLabel(lang)
  }

  func sidebarLabel(_ lang: LanguageManager) -> String {
    switch self {
    case .dynamicIsland: lang.t("ahakey.settings.module.dynamicIsland")
    case .hardware: lang.t("ahakey.settings.sidebar.hardware")
    case .voiceInput: lang.t("ahakey.settings.sidebar.voiceInput")
    case .general: lang.t("ahakey.settings.sidebar.general")
    case .appearance: lang.t("ahakey.settings.sidebar.appearance")
    case .advanced: lang.t("ahakey.settings.sidebar.advanced")
    case .widgetLibrary: lang.t("ahakey.settings.island.widgetLibrary")
    case .setup: lang.t("settings.tab.setup")
    case .display: lang.t("settings.tab.display")
    case .expandedIsland: lang.t("settings.tab.expandedIsland")
    case .sound: lang.t("settings.tab.sound")
    case .watch: "Watch"
    case .shortcuts: lang.t("settings.sidebar.advancedVirtualKeyboard")
    case .lab: lang.t("settings.tab.lab")
    case .about: lang.t("settings.tab.about")
    }
  }
}
