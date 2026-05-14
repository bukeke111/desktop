import AppKit
import SwiftUI

private struct VirtualKeyboardBodyHeightKey: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

/// Soft keyboard in the expanded island: **Copy** sends text to the pasteboard (does not inject keys into other apps).
/// The transcript area shows finalized voice lines plus the live partial while `closedIslandVoiceInputPhase == .listening`.
struct ExpandedIslandVirtualKeyboardView: View {
    @Bindable var model: AppModel

    private var lang: LanguageManager { model.lang }

    private static let liveScrollBottomID = "vk-voice-live-anchor"
    private static let voiceScrollMaxHeight: CGFloat = 168

    var body: some View {
        VStack(alignment: .leading, spacing: IslandChromeMetrics.expandedIslandComponentSpacing) {
            voiceTranscriptScroll

            Text(lang.t("virtualKeyboard.bufferHint"))
                .font(.system(size: 11))
                .foregroundStyle(.white.opacity(0.38))

            quickPadRow

            HStack(spacing: 10) {
                Button(lang.t("virtualKeyboard.copy")) {
                    let pb = NSPasteboard.general
                    pb.clearContents()
                    pb.setString(combinedTranscriptForCopy, forType: .string)
                    model.lastActionMessage = lang.t("virtualKeyboard.copied")
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
                .disabled(combinedTranscriptForCopy.isEmpty)

                Button(lang.t("virtualKeyboard.clear")) {
                    model.clearVirtualKeyboardVoiceTranscripts()
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .disabled(model.voiceInputHistory.isEmpty && model.voiceInputLiveTranscript.isEmpty)

                Spacer(minLength: 0)

                Button {
                    model.showSettings()
                    NotificationCenter.default.post(name: .openIslandSelectVirtualKeyboardTab, object: nil)
                } label: {
                    Label(lang.t("virtualKeyboard.openSettings"), systemImage: "gearshape")
                        .font(.system(size: 11, weight: .medium))
                }
                .buttonStyle(.borderless)
                .foregroundStyle(.white.opacity(0.45))
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .background(
            GeometryReader { geo in
                Color.clear.preference(key: VirtualKeyboardBodyHeightKey.self, value: geo.size.height)
            }
        )
        .onPreferenceChange(VirtualKeyboardBodyHeightKey.self) { height in
            Task { @MainActor in
                if height > 0 {
                    model.measuredVirtualKeyboardContentHeight = height
                }
            }
        }
    }

    private var combinedTranscriptForCopy: String {
        var parts = model.voiceInputHistory.map(\.text)
        let live = model.voiceInputLiveTranscript.trimmingCharacters(in: .whitespacesAndNewlines)
        if !live.isEmpty {
            parts.append(live)
        }
        return parts.joined(separator: "\n\n")
    }

    private var voiceTranscriptScroll: some View {
        ScrollViewReader { proxy in
            ScrollView(.vertical) {
                LazyVStack(alignment: .leading, spacing: 10) {
                    if model.voiceInputHistory.isEmpty,
                       model.voiceInputLiveTranscript.isEmpty,
                       model.closedIslandVoiceInputPhase != .listening {
                        Text(lang.t("virtualKeyboard.voiceHistoryEmpty"))
                            .font(.system(size: 12))
                            .foregroundStyle(.white.opacity(0.32))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.vertical, 6)
                    }

                    ForEach(model.voiceInputHistory) { entry in
                        voiceHistoryRow(entry)
                    }

                    if model.closedIslandVoiceInputPhase == .listening || !model.voiceInputLiveTranscript.isEmpty {
                        liveTranscriptBlock
                    }

                    Color.clear
                        .frame(height: 1)
                        .id(Self.liveScrollBottomID)
                }
                .padding(10)
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)
            .frame(minHeight: 56, maxHeight: Self.voiceScrollMaxHeight)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color.white.opacity(0.06))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
                    )
            )
            .onChange(of: model.voiceInputHistory.count) { _, _ in
                scrollVoiceListToBottom(proxy: proxy)
            }
            .onChange(of: model.voiceInputLiveTranscript) { _, _ in
                scrollVoiceListToBottom(proxy: proxy)
            }
            .onChange(of: model.closedIslandVoiceInputPhase) { _, _ in
                scrollVoiceListToBottom(proxy: proxy)
            }
        }
    }

    private func scrollVoiceListToBottom(proxy: ScrollViewProxy) {
        withAnimation(.easeOut(duration: 0.2)) {
            proxy.scrollTo(Self.liveScrollBottomID, anchor: .bottom)
        }
    }

    private func voiceHistoryRow(_ entry: VoiceInputHistoryEntry) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(entry.text)
                .font(.system(size: 13, weight: .regular, design: .default))
                .foregroundStyle(.white.opacity(0.9))
                .frame(maxWidth: .infinity, alignment: .leading)
                .textSelection(.enabled)
            Text(entry.createdAt, style: .time)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.white.opacity(0.28))
        }
        .accessibilityElement(children: .combine)
    }

    private var liveTranscriptBlock: some View {
        HStack(alignment: .top, spacing: 8) {
            if model.closedIslandVoiceInputPhase == .listening {
                Circle()
                    .fill(Color.green.opacity(0.75))
                    .frame(width: 6, height: 6)
                    .padding(.top, 5)
                    .accessibilityHidden(true)
            }
            Text(model.voiceInputLiveTranscript.isEmpty && model.closedIslandVoiceInputPhase == .listening
                ? lang.t("virtualKeyboard.voiceListeningPlaceholder")
                : model.voiceInputLiveTranscript)
                .font(.system(size: 13, weight: .regular, design: .default))
                .foregroundStyle(
                    model.voiceInputLiveTranscript.isEmpty && model.closedIslandVoiceInputPhase == .listening
                        ? .white.opacity(0.35)
                        : .white.opacity(0.88)
                )
                .italic(model.closedIslandVoiceInputPhase == .listening)
                .frame(maxWidth: .infinity, alignment: .leading)
                .textSelection(.enabled)
        }
    }

    // MARK: - Four-up quick keys (layout aligned with AhaKey `moduleCard` strip)

    private struct QuickPadItem: Identifiable {
        let id: String
        let systemImage: String
        let titleKey: String
        let insert: String
    }

    private static let quickPadItems: [QuickPadItem] = [
        .init(id: "voice", systemImage: "waveform", titleKey: "virtualKeyboard.quick.voice", insert: "\t"),
        .init(id: "device", systemImage: "battery.75percent", titleKey: "virtualKeyboard.quick.device", insert: "/"),
        .init(id: "approve", systemImage: "checkmark.circle", titleKey: "virtualKeyboard.quick.approve", insert: "./"),
        .init(id: "oled", systemImage: "rectangle.inset.filled", titleKey: "virtualKeyboard.quick.oled", insert: "\n"),
    ]

    private let quickPadCardCorner: CGFloat = 12
    private let quickPadCardHeight: CGFloat = 96
    private let quickPadIconSize: CGFloat = 22
    private let quickPadTitleFont: CGFloat = 11

    private var quickPadRow: some View {
        HStack(spacing: IslandChromeMetrics.expandedIslandComponentSpacing) {
            ForEach(Self.quickPadItems) { item in
                quickPadCard(item)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func quickPadCard(_ item: QuickPadItem) -> some View {
        Button {
            applyQuickInsert(item.insert)
        } label: {
            VStack(spacing: 0) {
                Spacer(minLength: 4)
                Image(systemName: item.systemImage)
                    .font(.system(size: quickPadIconSize, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.95))
                Spacer(minLength: 4)
                Rectangle()
                    .fill(Color.white.opacity(0.06))
                    .frame(height: 1)
                    .padding(.horizontal, max(8, 10))
                Text(lang.t(item.titleKey))
                    .font(.system(size: quickPadTitleFont, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.96))
                    .padding(.top, 4)
                    .padding(.bottom, 6)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity)
            .frame(height: quickPadCardHeight)
            .background(
                RoundedRectangle(cornerRadius: quickPadCardCorner, style: .continuous)
                    .fill(Color.white.opacity(0.06))
            )
            .overlay(
                RoundedRectangle(cornerRadius: quickPadCardCorner, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.1), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(lang.t(item.titleKey))
    }

    private func applyQuickInsert(_ text: String) {
        if model.virtualKeyboardSoundEnabled {
            NSSound.beep()
        }
        model.voiceInputLiveTranscript.append(contentsOf: text)
    }
}
