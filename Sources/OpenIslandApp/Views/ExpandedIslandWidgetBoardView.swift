import SwiftUI

// MARK: - Canvas (drag + persist via AppModel)

struct ExpandedIslandWidgetBoardView: View {
    @Bindable var model: AppModel

    @State private var dragStart: [UUID: ExpandedWidgetPlacement] = [:]
    @State private var dragTranslation: CGSize = .zero
    @State private var activeDragId: UUID?
    /// Live layout while dragging (primary + neighbors after collision resolve); `nil` before first valid frame.
    @State private var dragResolvedPlacements: [ExpandedWidgetPlacement]?

    private var lang: LanguageManager { model.lang }

    private var arrange: Bool { model.expandedIslandWidgetArrangeMode }

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.black.opacity(0.35))

                if arrange {
                    WidgetBoardGridOverlay()
                        .allowsHitTesting(false)
                }

                let shownPlacements = dragResolvedPlacements ?? model.expandedWidgetPlacements

                ForEach(shownPlacements) { placement in
                    let rect = rect(for: placement, in: geo.size)
                    let offset: CGSize = {
                        guard arrange, activeDragId == placement.id else { return .zero }
                        if dragResolvedPlacements != nil { return .zero }
                        guard let start = dragStart[placement.id] else { return .zero }
                        return snappedDragOffset(
                            placement: placement,
                            start: start,
                            translation: dragTranslation,
                            canvasWidth: w,
                            canvasHeight: h
                        )
                    }()

                    WidgetArrangeShell(arrange: arrange, phaseSeed: phaseSeed(for: placement.id)) {
                        widgetChrome(placement.kind, size: rect.size)
                    }
                    .frame(width: rect.width, height: rect.height)
                    .position(x: rect.midX + offset.width, y: rect.midY + offset.height)
                    .gesture(
                        DragGesture(minimumDistance: arrange ? 2 : 1_000_000)
                            .onChanged { value in
                                guard arrange else { return }
                                dragTranslation = value.translation
                                if activeDragId != placement.id {
                                    activeDragId = placement.id
                                    dragStart[placement.id] = placement
                                }
                                guard let start = dragStart[placement.id] else { return }
                                let next = snappedPlacement(
                                    start: start,
                                    translation: value.translation,
                                    canvasWidth: w,
                                    canvasHeight: h
                                )
                                var base = dragResolvedPlacements ?? model.expandedWidgetPlacements
                                guard let idx = base.firstIndex(where: { $0.id == placement.id }) else { return }
                                base[idx] = next.clamped()
                                ExpandedIslandWidgetLayoutResolver.resolveCollisions(&base, primaryId: placement.id)
                                guard !ExpandedIslandWidgetLayoutResolver.hasOverlaps(base) else { return }
                                dragResolvedPlacements = base.map { $0.clamped() }
                            }
                            .onEnded { value in
                                guard arrange else { return }
                                guard let start = dragStart[placement.id] else {
                                    resetDragState()
                                    return
                                }
                                let next = snappedPlacement(
                                    start: start,
                                    translation: value.translation,
                                    canvasWidth: w,
                                    canvasHeight: h
                                )
                                var copy = dragResolvedPlacements ?? model.expandedWidgetPlacements
                                guard let idx = copy.firstIndex(where: { $0.id == placement.id }) else {
                                    resetDragState()
                                    return
                                }
                                copy[idx] = next.clamped()
                                ExpandedIslandWidgetLayoutResolver.resolveCollisions(&copy, primaryId: placement.id)
                                if !ExpandedIslandWidgetLayoutResolver.hasOverlaps(copy) {
                                    model.replaceExpandedWidgetPlacements(copy.map { $0.clamped() })
                                }
                                resetDragState()
                            }
                    )
                    .accessibilityLabel(Text(lang.t(placement.kind.titleKey())))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(minHeight: model.expandedWidgetBoardMinHeightPoints)
        .onChange(of: arrange) { _, isArranging in
            if !isArranging { resetDragState() }
        }
    }

    private func phaseSeed(for id: UUID) -> Double {
        var sum = 0
        for byte in id.uuidString.utf8 {
            sum += Int(byte)
        }
        return Double(sum % 628) / 100.0
    }

    private func snappedDragOffset(
        placement: ExpandedWidgetPlacement,
        start: ExpandedWidgetPlacement,
        translation: CGSize,
        canvasWidth w: CGFloat,
        canvasHeight h: CGFloat
    ) -> CGSize {
        let next = snappedPlacement(
            start: start,
            translation: translation,
            canvasWidth: w,
            canvasHeight: h
        )
        let curRect = rect(for: placement, in: CGSize(width: w, height: h))
        let nextRect = rect(for: next, in: CGSize(width: w, height: h))
        return CGSize(width: nextRect.midX - curRect.midX, height: nextRect.midY - curRect.midY)
    }

    private func snappedPlacement(
        start: ExpandedWidgetPlacement,
        translation: CGSize,
        canvasWidth w: CGFloat,
        canvasHeight h: CGFloat
    ) -> ExpandedWidgetPlacement {
        let dx = translation.width / w
        let dy = translation.height / h
        var next = start
        let snapped = ExpandedIslandWidgetGrid.snapOrigin(
            x: start.x + dx,
            y: start.y + dy,
            width: start.width,
            height: start.height
        )
        next.x = snapped.0
        next.y = snapped.1
        return next.clamped()
    }

    private func rect(for p: ExpandedWidgetPlacement, in size: CGSize) -> CGRect {
        ExpandedIslandWidgetGrid.boardRect(for: p, boardSize: size)
    }

    private func resetDragState() {
        activeDragId = nil
        dragTranslation = .zero
        dragStart = [:]
        dragResolvedPlacements = nil
    }

    @ViewBuilder
    private func widgetChrome(_ kind: ExpandedWidgetKind, size: CGSize) -> some View {
        let corner: CGFloat = 14
        Group {
            switch kind {
            case .systemGauges:
                SystemGaugesWidgetView(lang: lang)
            case .notebook:
                NotebookStubWidgetView(lang: lang)
            case .binaryDots:
                BinaryDotsWidgetView()
            case .appShortcuts:
                AppShortcutsStubWidgetView()
            case .clipboardHistory:
                ClipboardStubWidgetView(lang: lang)
            case .timeProgress:
                TimeProgressStubWidgetView(lang: lang)
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .fill(MacOSVibeBarDesignSystem.surfaceCard.opacity(0.92))
        )
        .overlay(
            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .strokeBorder(MacOSVibeBarDesignSystem.strokeColor, lineWidth: 1)
        )
        .shadow(color: MacOSVibeBarDesignSystem.shadowColor.opacity(0.25), radius: 6, y: 2)
    }
}

/// Faint 7×4 inner cell outlines while arranging (aligned with widget-board gutters).
private struct WidgetBoardGridOverlay: View {
    var body: some View {
        GeometryReader { geo in
            let m = ExpandedIslandWidgetGrid.layoutMetrics(boardSize: geo.size)
            let columns = ExpandedIslandWidgetGrid.columns
            let rows = ExpandedIslandWidgetGrid.rows
            Path { path in
                for c in 0..<columns {
                    let left = m.gap + CGFloat(c) * (m.innerW + m.gap)
                    for r in 0..<rows {
                        let top = m.gap + CGFloat(r) * (m.innerH + m.gap)
                        let cell = CGRect(x: left, y: top, width: m.innerW, height: m.innerH)
                        path.addRoundedRect(in: cell, cornerSize: CGSize(width: 3, height: 3))
                    }
                }
            }
            .stroke(Color.white.opacity(0.10), lineWidth: 0.5)
        }
    }
}

/// Jiggle + minus affordance while arranging (closer to iOS home-screen edit wobble).
private struct WidgetArrangeShell<Content: View>: View {
    var arrange: Bool
    var phaseSeed: Double
    @ViewBuilder var content: () -> Content

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: !arrange)) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            let p = phaseSeed
            // iOS-style: small compound rotation + slight XY drift, irregular phase mix.
            let rot = sin(t * 4.1 + p) * 2.6 + sin(t * 6.3 + p * 1.7) * 1.2
            let ox = sin(t * 5.4 + p * 0.85) * 1.9 + sin(t * 7.1 + p * 1.15) * 1.1
            let oy = cos(t * 4.9 + p * 1.05) * 1.7 + cos(t * 6.8 + p * 0.75) * 0.95
            ZStack(alignment: .topLeading) {
                content()
                    .rotationEffect(.degrees(arrange ? rot : 0), anchor: .center)
                    .offset(x: arrange ? ox : 0, y: arrange ? oy : 0)
                if arrange {
                    Image(systemName: "minus.circle.fill")
                        .font(.system(size: 17, weight: .semibold))
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(.white, Color.red.opacity(0.92))
                        .shadow(color: .black.opacity(0.35), radius: 1, y: 1)
                        .rotationEffect(.degrees(rot), anchor: .center)
                        .offset(x: 4 + ox * 0.35, y: 4 + oy * 0.35)
                        .allowsHitTesting(false)
                }
            }
        }
    }
}

// MARK: - Stub widgets (replace with real data sources later)

private struct SystemGaugesWidgetView: View {
    var lang: LanguageManager

    var body: some View {
        GeometryReader { geo in
            let w = max(geo.size.width, 1)
            let h = max(geo.size.height, 1)
            // Reserve space for CPU/GPU/MEM labels under each ring so total height matches sibling tiles in the row.
            let labelSpace: CGFloat = 11
            let vGap: CGFloat = 3
            let interGauge = max(4, min(10, w * 0.028))
            let maxRingFromHeight = h - labelSpace - vGap
            let maxRingFromWidth = (w - interGauge * 2) / 3
            let ring = max(24, min(36, min(maxRingFromHeight, maxRingFromWidth)))
            let stroke = max(2.5, min(4, ring * 0.09))
            let pctSize = max(8, min(11, ring * 0.24))
            let labelFont = max(8, min(10, ring * 0.22))

            HStack(spacing: interGauge) {
                gauge(
                    label: lang.t("expandedIsland.stub.cpu"),
                    value: 0.14,
                    tint: Color(red: 0.35, green: 0.65, blue: 1),
                    ring: ring,
                    stroke: stroke,
                    pctSize: pctSize,
                    labelFont: labelFont,
                    vGap: vGap
                )
                gauge(
                    label: lang.t("expandedIsland.stub.gpu"),
                    value: 0.07,
                    tint: Color(red: 0.65, green: 0.45, blue: 1),
                    ring: ring,
                    stroke: stroke,
                    pctSize: pctSize,
                    labelFont: labelFont,
                    vGap: vGap
                )
                gauge(
                    label: lang.t("expandedIsland.stub.mem"),
                    value: 0.65,
                    tint: Color(red: 1, green: 0.55, blue: 0.35),
                    ring: ring,
                    stroke: stroke,
                    pctSize: pctSize,
                    labelFont: labelFont,
                    vGap: vGap
                )
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        }
    }

    private func gauge(
        label: String,
        value: Double,
        tint: Color,
        ring: CGFloat,
        stroke: CGFloat,
        pctSize: CGFloat,
        labelFont: CGFloat,
        vGap: CGFloat
    ) -> some View {
        VStack(spacing: vGap) {
            ZStack {
                Circle()
                    .stroke(tint.opacity(0.22), lineWidth: stroke)
                Circle()
                    .trim(from: 0, to: value)
                    .stroke(tint, style: StrokeStyle(lineWidth: stroke, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text("\(Int(value * 100))%")
                    .font(.system(size: pctSize, weight: .bold, design: .rounded))
                    .foregroundStyle(MacOSVibeBarDesignSystem.primaryTextColor)
            }
            .frame(width: ring, height: ring)
            Text(label)
                .font(.system(size: labelFont, weight: .semibold))
                .foregroundStyle(MacOSVibeBarDesignSystem.secondaryTextColor)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct NotebookStubWidgetView: View {
    var lang: LanguageManager

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "book.closed.fill")
                    .foregroundStyle(MacOSVibeBarDesignSystem.accentColor)
                Text(lang.t("expandedIsland.stub.notebookTitle"))
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(MacOSVibeBarDesignSystem.primaryTextColor)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(MacOSVibeBarDesignSystem.tertiaryTextColor)
            }
            Text(lang.t("expandedIsland.stub.notebookBody"))
                .font(.system(size: 11))
                .foregroundStyle(MacOSVibeBarDesignSystem.secondaryTextColor)
                .lineLimit(4)
            Spacer(minLength: 0)
            Text(lang.t("expandedIsland.stub.notebookFooter"))
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(MacOSVibeBarDesignSystem.tertiaryTextColor)
        }
    }
}

private struct BinaryDotsWidgetView: View {
    var body: some View {
        VStack(spacing: 6) {
            Text("BINARY")
                .font(.system(size: 9, weight: .heavy, design: .monospaced))
                .foregroundStyle(MacOSVibeBarDesignSystem.secondaryTextColor)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 3), count: 5), spacing: 3) {
                ForEach(0..<15, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(MacOSVibeBarDesignSystem.accentColor.opacity(i % 3 == 0 ? 0.85 : 0.25))
                        .frame(height: 6)
                }
            }
        }
    }
}

private struct AppShortcutsStubWidgetView: View {
    var body: some View {
        HStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 8)
                .fill(MacOSVibeBarDesignSystem.surfaceElevated)
                .frame(width: 36, height: 36)
                .overlay(
                    Image(systemName: "message.fill")
                        .foregroundStyle(.green.opacity(0.9))
                )
            ForEach(0..<3, id: \.self) { _ in
                RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(MacOSVibeBarDesignSystem.strokeColor, lineWidth: 1)
                    .frame(width: 36, height: 36)
                    .overlay(
                        Image(systemName: "plus")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(MacOSVibeBarDesignSystem.tertiaryTextColor)
                    )
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private struct ClipboardStubWidgetView: View {
    var lang: LanguageManager

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "doc.on.doc.fill")
                    .foregroundStyle(MacOSVibeBarDesignSystem.accentColor)
                Text(lang.t("expandedIsland.stub.clipboardTitle"))
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(MacOSVibeBarDesignSystem.primaryTextColor)
            }
            Spacer(minLength: 0)
            Text(lang.t("expandedIsland.stub.clipboardEmpty"))
                .font(.system(size: 12))
                .foregroundStyle(MacOSVibeBarDesignSystem.tertiaryTextColor)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

private struct TimeProgressStubWidgetView: View {
    var lang: LanguageManager

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(Date.now, format: .dateTime.month(.defaultDigits).day().weekday(.abbreviated))
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Color.mint)
            Text(Date.now, format: .dateTime.hour().minute())
                .font(.system(size: 36, weight: .heavy, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [MacOSVibeBarDesignSystem.accentColor, .mint],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
            Spacer(minLength: 0)
            progressRow(title: lang.t("expandedIsland.stub.today"), value: 0.89)
            progressRow(title: lang.t("expandedIsland.stub.week"), value: 0.43)
        }
    }

    private func progressRow(title: String, value: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(MacOSVibeBarDesignSystem.secondaryTextColor)
                Spacer()
                Text("\(Int(value * 100))%")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(MacOSVibeBarDesignSystem.tertiaryTextColor)
            }
            GeometryReader { g in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.08))
                    Capsule()
                        .fill(MacOSVibeBarDesignSystem.accentColor.opacity(0.85))
                        .frame(width: max(4, g.size.width * value))
                }
            }
            .frame(height: 6)
        }
    }
}
