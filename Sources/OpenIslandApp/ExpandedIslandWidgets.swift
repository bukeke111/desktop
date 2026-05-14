import Foundation
import SwiftUI

/// What fills the **opened** island body below the header.
enum ExpandedIslandContentMode: String, Codable, CaseIterable, Identifiable, Sendable {
    case sessions
    case virtualKeyboard
    case widgets

    var id: String { rawValue }
}

/// Normalized board is divided into **7 × 4** cells; the smallest widget occupies one cell.
enum ExpandedIslandWidgetGrid: Sendable {
    static let columns = 7
    static let rows = 4
    /// Visual gap between adjacent widgets (iOS home-screen style gutters); matches `IslandChromeMetrics.expandedIslandComponentSpacing`.
    static var interWidgetGapPoints: CGFloat { IslandChromeMetrics.expandedIslandComponentSpacing }

    static var cellWidth: CGFloat { 1 / CGFloat(columns) }
    static var cellHeight: CGFloat { 1 / CGFloat(rows) }

    static func layoutMetrics(boardSize: CGSize) -> (gap: CGFloat, innerW: CGFloat, innerH: CGFloat) {
        let g = interWidgetGapPoints
        let innerW = (boardSize.width - CGFloat(columns + 1) * g) / CGFloat(columns)
        let innerH = (boardSize.height - CGFloat(rows + 1) * g) / CGFloat(rows)
        return (g, innerW, innerH)
    }

    /// Pixel rect for a placement with gutters so widgets never visually overlap.
    static func boardRect(for placement: ExpandedWidgetPlacement, boardSize: CGSize) -> CGRect {
        let (g, innerW, innerH) = layoutMetrics(boardSize: boardSize)
        let cw = cellWidth
        let ch = cellHeight

        let c0 = Int(round(placement.x / cw))
        let r0 = Int(round(placement.y / ch))
        let dc = max(1, Int(round(placement.width / cw)))
        let dr = max(1, Int(round(placement.height / ch)))

        let xPx = g + CGFloat(c0) * (innerW + g)
        let yPx = g + CGFloat(r0) * (innerH + g)
        let wPx = CGFloat(dc) * innerW + CGFloat(max(0, dc - 1)) * g
        let hPx = CGFloat(dr) * innerH + CGFloat(max(0, dr - 1)) * g
        return CGRect(x: xPx, y: yPx, width: max(0, wPx), height: max(0, hPx))
    }

    /// Snap a span (width or height) to an integer number of cells, clamped to `1...maxCells`.
    static func snapSpan(_ span: CGFloat, maxCells: Int, cell: CGFloat) -> CGFloat {
        let cells = max(1, min(maxCells, Int(round(span / cell))))
        return CGFloat(cells) * cell
    }

    /// Snap top-left origin to the nearest cell corner, then clamp so the rect stays in-bounds.
    static func snapOrigin(x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat) -> (CGFloat, CGFloat) {
        let cw = cellWidth
        let ch = cellHeight
        var col = Int(round(x / cw))
        var row = Int(round(y / ch))
        let colSpan = max(1, Int(round(width / cw)))
        let rowSpan = max(1, Int(round(height / ch)))
        col = min(max(0, col), columns - colSpan)
        row = min(max(0, row), rows - rowSpan)
        return (CGFloat(col) * cw, CGFloat(row) * ch)
    }
}

/// Modular tiles for the expanded widget board (layout inspired by desktop widget strips).
enum ExpandedWidgetKind: String, Codable, CaseIterable, Identifiable, Sendable {
    case systemGauges
    case notebook
    case binaryDots
    case appShortcuts
    case clipboardHistory
    case timeProgress

    var id: String { rawValue }

    func titleKey() -> String {
        switch self {
        case .systemGauges: return "expandedIsland.widget.systemGauges"
        case .notebook: return "expandedIsland.widget.notebook"
        case .binaryDots: return "expandedIsland.widget.binaryDots"
        case .appShortcuts: return "expandedIsland.widget.appShortcuts"
        case .clipboardHistory: return "expandedIsland.widget.clipboardHistory"
        case .timeProgress: return "expandedIsland.widget.timeProgress"
        }
    }
}

/// Normalized layout in the opened content rectangle (fractions 0…1).
struct ExpandedWidgetPlacement: Identifiable, Codable, Equatable, Sendable {
    var id: UUID
    var kind: ExpandedWidgetKind
    var x: CGFloat
    var y: CGFloat
    var width: CGFloat
    var height: CGFloat

    init(id: UUID = UUID(), kind: ExpandedWidgetKind, x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat) {
        self.id = id
        self.kind = kind
        self.x = x
        self.y = y
        self.width = width
        self.height = height
    }

    func clamped() -> ExpandedWidgetPlacement {
        let cw = ExpandedIslandWidgetGrid.cellWidth
        let ch = ExpandedIslandWidgetGrid.cellHeight
        let maxC = ExpandedIslandWidgetGrid.columns
        let maxR = ExpandedIslandWidgetGrid.rows

        var copy = self
        let colSpan = max(1, min(maxC, Int(round(copy.width / cw))))
        let rowSpan = max(1, min(maxR, Int(round(copy.height / ch))))
        copy.width = CGFloat(colSpan) * cw
        copy.height = CGFloat(rowSpan) * ch

        let snapped = ExpandedIslandWidgetGrid.snapOrigin(x: copy.x, y: copy.y, width: copy.width, height: copy.height)
        copy.x = snapped.0
        copy.y = snapped.1
        return copy
    }

    static func defaultBoard() -> [ExpandedWidgetPlacement] {
        let cw = ExpandedIslandWidgetGrid.cellWidth
        let ch = ExpandedIslandWidgetGrid.cellHeight
        return [
            // Row 0: gauges 4×1, binary 1×1, shortcuts 2×1
            ExpandedWidgetPlacement(kind: .systemGauges, x: 0, y: 0, width: 4 * cw, height: 1 * ch),
            ExpandedWidgetPlacement(kind: .binaryDots, x: 4 * cw, y: 0, width: 1 * cw, height: 1 * ch),
            ExpandedWidgetPlacement(kind: .appShortcuts, x: 5 * cw, y: 0, width: 2 * cw, height: 1 * ch),
            // Rows 1–3: notebook 2×3, clipboard 3×2, clock 2×3
            ExpandedWidgetPlacement(kind: .notebook, x: 0, y: 1 * ch, width: 2 * cw, height: 3 * ch),
            ExpandedWidgetPlacement(kind: .clipboardHistory, x: 2 * cw, y: 1 * ch, width: 3 * cw, height: 2 * ch),
            ExpandedWidgetPlacement(kind: .timeProgress, x: 5 * cw, y: 1 * ch, width: 2 * cw, height: 3 * ch),
        ]
    }
}

// MARK: - Collision resolve (iOS-style “push neighbors”)

enum ExpandedIslandWidgetLayoutResolver: Sendable {
    struct CellFrame: Equatable {
        var c: Int
        var r: Int
        var dc: Int
        var dr: Int
    }

    static func cellFrame(of p: ExpandedWidgetPlacement) -> CellFrame {
        let cw = ExpandedIslandWidgetGrid.cellWidth
        let ch = ExpandedIslandWidgetGrid.cellHeight
        let c = Int(round(p.x / cw))
        let r = Int(round(p.y / ch))
        let dc = max(1, Int(round(p.width / cw)))
        let dr = max(1, Int(round(p.height / ch)))
        return CellFrame(c: c, r: r, dc: dc, dr: dr)
    }

    static func overlaps(_ a: CellFrame, _ b: CellFrame) -> Bool {
        a.c < b.c + b.dc && a.c + a.dc > b.c &&
            a.r < b.r + b.dr && a.r + a.dr > b.r
    }

    static func hasOverlaps(_ placements: [ExpandedWidgetPlacement]) -> Bool {
        for i in placements.indices {
            let fi = cellFrame(of: placements[i])
            for j in placements.indices where j > i {
                if overlaps(fi, cellFrame(of: placements[j])) { return true }
            }
        }
        return false
    }

    /// Mutates `placements` so no two widgets share a cell; `primaryId` is the dragged tile (others move first).
    static func resolveCollisions(_ placements: inout [ExpandedWidgetPlacement], primaryId: UUID) {
        let maxIterations = 64
        for _ in 0..<maxIterations {
            guard let (i, j) = firstOverlappingPair(in: placements) else {
                clampAll(&placements)
                return
            }

            let pushIndex: Int
            if placements[i].id == primaryId {
                pushIndex = j
            } else if placements[j].id == primaryId {
                pushIndex = i
            } else {
                pushIndex = j
            }

            if relocateFirstFree(index: pushIndex, placements: &placements) {
                continue
            }
            let alternate = pushIndex == i ? j : i
            if relocateFirstFree(index: alternate, placements: &placements) {
                continue
            }
            clampAll(&placements)
            return
        }
        clampAll(&placements)
    }

    private static func firstOverlappingPair(in placements: [ExpandedWidgetPlacement]) -> (Int, Int)? {
        for i in placements.indices {
            let fi = cellFrame(of: placements[i])
            for j in placements.indices where j > i {
                if overlaps(fi, cellFrame(of: placements[j])) {
                    return (i, j)
                }
            }
        }
        return nil
    }

    private static func clampAll(_ placements: inout [ExpandedWidgetPlacement]) {
        for idx in placements.indices {
            placements[idx] = placements[idx].clamped()
        }
    }

    private static func overlapsTrial(_ trial: ExpandedWidgetPlacement, excludingIndex: Int, placements: [ExpandedWidgetPlacement]) -> Bool {
        let tf = cellFrame(of: trial)
        for k in placements.indices where k != excludingIndex {
            if overlaps(tf, cellFrame(of: placements[k])) { return true }
        }
        return false
    }

    @discardableResult
    private static func relocateFirstFree(index: Int, placements: inout [ExpandedWidgetPlacement]) -> Bool {
        let cw = ExpandedIslandWidgetGrid.cellWidth
        let ch = ExpandedIslandWidgetGrid.cellHeight
        let cols = ExpandedIslandWidgetGrid.columns
        let rows = ExpandedIslandWidgetGrid.rows

        let target = placements[index].clamped()
        let f = cellFrame(of: target)
        let dc = f.dc
        let dr = f.dr

        for r in 0...(rows - dr) {
            for c in 0...(cols - dc) {
                if c == f.c && r == f.r { continue }
                var trial = target
                trial.x = CGFloat(c) * cw
                trial.y = CGFloat(r) * ch
                trial.width = CGFloat(dc) * cw
                trial.height = CGFloat(dr) * ch
                trial = trial.clamped()
                if !overlapsTrial(trial, excludingIndex: index, placements: placements) {
                    placements[index] = trial
                    return true
                }
            }
        }
        return false
    }
}
