import Foundation
import SwiftUI

/// What fills the **opened** island body below the header.
enum ExpandedIslandContentMode: String, Codable, CaseIterable, Identifiable, Sendable {
    case sessions
    case widgets

    var id: String { rawValue }
}

/// Normalized board is divided into **7 × 4** cells; the smallest widget occupies one cell.
enum ExpandedIslandWidgetGrid: Sendable {
    static let columns = 7
    static let rows = 4
    static var cellWidth: CGFloat { 1 / CGFloat(columns) }
    static var cellHeight: CGFloat { 1 / CGFloat(rows) }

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
