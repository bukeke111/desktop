import SwiftUI

// MARK: - Mood (pixel face)

enum ClosedIslandMood: Equatable {
    case calm
    case working
    case needsAttention
}

/// Low-res pixel “emoji” that shifts expression with `mood` and blinks when `isAnimating`.
struct ClosedIslandMoodPixelView: View {
    let mood: ClosedIslandMood
    let isAnimating: Bool
    let tint: Color

    private let cell: CGFloat = 2.0
    private let gap: CGFloat = 0.9
    private let columns = 10
    private let rows = 5

    var body: some View {
        TimelineView(.animation(minimumInterval: 0.22, paused: !isAnimating)) { context in
            let blink = isAnimating && Int(context.date.timeIntervalSinceReferenceDate / 0.44) % 5 == 0
            Canvas { ctx, _ in
                for (r, row) in pixelRows(blinkEyes: blink).enumerated() {
                    for (c, on) in row.enumerated() where on {
                        let x = CGFloat(c) * (cell + gap)
                        let y = CGFloat(r) * (cell + gap)
                        let rect = CGRect(x: x, y: y, width: cell, height: cell)
                        let color: Color = (mood == .needsAttention && r >= 3)
                            ? Color.orange.opacity(0.92)
                            : tint.opacity(0.52 + Double((r + c) % 3) * 0.1)
                        ctx.fill(Path(roundedRect: rect, cornerRadius: 0.35), with: .color(color))
                    }
                }
            }
            .frame(width: gridWidth, height: gridHeight)
        }
        .frame(width: gridWidth, height: gridHeight)
        .accessibilityLabel(accessibilityLabel)
    }

    private var gridWidth: CGFloat { CGFloat(columns) * cell + CGFloat(columns - 1) * gap }
    private var gridHeight: CGFloat { CGFloat(rows) * cell + CGFloat(rows - 1) * gap }

    private var accessibilityLabel: String {
        switch mood {
        case .calm: return "Island status calm"
        case .working: return "Island status working"
        case .needsAttention: return "Island needs attention"
        }
    }

    private func pixelRows(blinkEyes: Bool) -> [[Bool]] {
        switch mood {
        case .calm:
            calmFace(blinkEyes: blinkEyes)
        case .working:
            workingFace(blinkEyes: blinkEyes)
        case .needsAttention:
            alertFace(blinkEyes: blinkEyes)
        }
    }

    /// 10x5 bitmaps: `true` = lit pixel.
    private func calmFace(blinkEyes: Bool) -> [[Bool]] {
        var rows: [[Bool]] = Array(repeating: Array(repeating: false, count: columns), count: self.rows)
        func set(_ r: Int, _ c: Int, _ v: Bool) { rows[r][c] = v }
        // eyes
        for r in 1...2 {
            for c in [2, 3, 6, 7] { set(r, c, true) }
        }
        if blinkEyes {
            for c in 2...3 { set(2, c, false) }
            for c in 6...7 { set(2, c, false) }
        }
        // smile
        for c in 2...7 { set(4, c, true) }
        set(3, 1, true)
        set(3, 8, true)
        return rows
    }

    private func workingFace(blinkEyes: Bool) -> [[Bool]] {
        var rows: [[Bool]] = Array(repeating: Array(repeating: false, count: columns), count: self.rows)
        func set(_ r: Int, _ c: Int, _ v: Bool) { rows[r][c] = v }
        for r in 1...2 {
            for c in [2, 3, 6, 7] { set(r, c, true) }
        }
        if blinkEyes {
            for c in 2...3 { set(2, c, false) }
            for c in 6...7 { set(2, c, false) }
        }
        // neutral / focused mouth
        for c in 3...6 { set(4, c, true) }
        return rows
    }

    private func alertFace(blinkEyes: Bool) -> [[Bool]] {
        var rows: [[Bool]] = Array(repeating: Array(repeating: false, count: columns), count: self.rows)
        func set(_ r: Int, _ c: Int, _ v: Bool) { rows[r][c] = v }
        set(1, 2, true)
        set(1, 3, true)
        set(2, 1, true)
        set(2, 4, true)
        set(1, 6, true)
        set(1, 7, true)
        set(2, 5, true)
        set(2, 8, true)
        if blinkEyes {
            set(2, 2, false)
            set(2, 3, false)
            set(2, 6, false)
            set(2, 7, false)
        }
        set(3, 4, true)
        set(3, 5, true)
        set(4, 3, true)
        set(4, 6, true)
        return rows
    }
}

// MARK: - Voice capsule (center)

struct ClosedIslandVoiceInputCapsuleView: View {
    let phase: ClosedIslandVoiceInputPhase
    let height: CGFloat

    private var expanded: Bool { phase != .idle }

    private var capsuleWidth: CGFloat {
        switch phase {
        case .idle: 30
        case .awaitingResponse: 44
        case .listening: 58
        }
    }

    var body: some View {
        ZStack {
            if expanded {
                VoiceRippleRingsView(isActive: phase == .listening, tint: MacOSVibeBarDesignSystem.accentColor)
            }

            Capsule()
                .fill(MacOSVibeBarDesignSystem.surfaceElevated.opacity(expanded ? 0.95 : 0.55))
                .overlay(
                    Capsule()
                        .strokeBorder(MacOSVibeBarDesignSystem.strokeColor, lineWidth: 1)
                )
                .frame(width: capsuleWidth, height: max(18, height - 6))
                .shadow(color: MacOSVibeBarDesignSystem.shadowColor.opacity(expanded ? 0.35 : 0.12), radius: expanded ? 8 : 3, y: 1)

            Image(systemName: phase == .awaitingResponse ? "waveform" : "mic.fill")
                .font(.system(size: expanded ? 13 : 11, weight: .semibold))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(
                    phase == .idle
                        ? MacOSVibeBarDesignSystem.tertiaryTextColor
                        : MacOSVibeBarDesignSystem.accentColor
                )
        }
        .frame(width: max(capsuleWidth, 30), height: height)
        .animation(.spring(response: 0.42, dampingFraction: 0.78), value: phase)
        .accessibilityLabel(voiceA11y)
    }

    private var voiceA11y: String {
        switch phase {
        case .idle: return "Voice input idle"
        case .listening: return "Voice input listening"
        case .awaitingResponse: return "Voice input awaiting response"
        }
    }
}

private struct VoiceRippleRingsView: View {
    let isActive: Bool
    let tint: Color

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 24.0, paused: !isActive)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            ZStack {
                ForEach(0..<4, id: \.self) { ring in
                    let offset = Double(ring) * 0.38
                    let cycle = (t + offset).truncatingRemainder(dividingBy: 1.65) / 1.65
                    let scale = 0.65 + cycle * 0.95
                    Circle()
                        .stroke(tint.opacity(0.55 * (1 - cycle)), lineWidth: 1.1)
                        .frame(width: 14 * scale, height: 14 * scale)
                }
            }
        }
        .allowsHitTesting(false)
    }
}
