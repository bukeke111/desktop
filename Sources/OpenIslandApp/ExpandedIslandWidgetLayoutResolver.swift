import CoreGraphics
import Foundation

/// Integer footprint on the 7×4 logical grid (same cell math as `ExpandedWidgetPlacement` fractions).
struct WidgetGridRect: Equatable, Sendable {
    var column: Int
    var row: Int
    var columnSpan: Int
    var rowSpan: Int
}

extension ExpandedWidgetPlacement {
    var widgetGridRect: WidgetGridRect {
        let cw = ExpandedIslandWidgetGrid.cellWidth
        let ch = ExpandedIslandWidgetGrid.cellHeight
        let maxC = ExpandedIslandWidgetGrid.columns
        let maxR = ExpandedIslandWidgetGrid.rows
        let cs = max(1, min(maxC, Int(round(width / cw))))
        let rs = max(1, min(maxR, Int(round(height / ch))))
        let c = min(max(0, Int(round(x / cw))), maxC - cs)
        let r = min(max(0, Int(round(y / ch))), maxR - rs)
        return WidgetGridRect(column: c, row: r, columnSpan: cs, rowSpan: rs)
    }

    /// Same spans, new top-left cell (clamped).
    func placedAt(grid: WidgetGridRect) -> ExpandedWidgetPlacement {
        let cw = ExpandedIslandWidgetGrid.cellWidth
        let ch = ExpandedIslandWidgetGrid.cellHeight
        var copy = self
        copy.x = CGFloat(grid.column) * cw
        copy.y = CGFloat(grid.row) * ch
        copy.width = CGFloat(grid.columnSpan) * cw
        copy.height = CGFloat(grid.rowSpan) * ch
        return copy.clamped()
    }
}

enum ExpandedWidgetLayoutResolver: Sendable {
    private static func overlaps(_ a: WidgetGridRect, _ b: WidgetGridRect) -> Bool {
        !(a.column + a.columnSpan <= b.column
            || b.column + b.columnSpan <= a.column
            || a.row + a.rowSpan <= b.row
            || b.row + b.rowSpan <= a.row)
    }

    private static func overlapsWithAny(_ tile: ExpandedWidgetPlacement, in list: [ExpandedWidgetPlacement], ignoringId: UUID? = nil) -> Bool {
        let g = tile.widgetGridRect
        for other in list {
            if let ignoringId, other.id == ignoringId { continue }
            if other.id == tile.id { continue }
            if overlaps(g, other.widgetGridRect) { return true }
        }
        return false
    }

    /// First top-left scan that fits `tile`'s span without overlapping others (excluding `tile.id`).
    private static func firstNonOverlappingPlacement(for tile: ExpandedWidgetPlacement, among others: [ExpandedWidgetPlacement]) -> ExpandedWidgetPlacement? {
        let g = tile.widgetGridRect
        let maxC = ExpandedIslandWidgetGrid.columns
        let maxR = ExpandedIslandWidgetGrid.rows
        for row in 0...(maxR - g.rowSpan) {
            for column in 0...(maxC - g.columnSpan) {
                let candidate = tile.placedAt(WidgetGridRect(column: column, row: row, columnSpan: g.columnSpan, rowSpan: g.rowSpan))
                if !overlapsWithAny(candidate, in: others, ignoringId: tile.id) {
                    return candidate
                }
            }
        }
        return nil
    }

    /// Keeps `movedId` at its (already clamped) position and pushes any overlapping tiles to the nearest free grid slots (iOS-like reflow).
    static func resolveCollisions(placements: [ExpandedWidgetPlacement], movedId: UUID) -> [ExpandedWidgetPlacement] {
        var result = placements
        guard let movedIndex = result.firstIndex(where: { $0.id == movedId }) else {
            return result
        }
        result[movedIndex] = result[movedIndex].clamped()

        for _ in 0..<48 {
            var pair: (Int, Int)?
            outer: for i in 0..<result.count {
                for j in (i + 1)..<result.count {
                    if overlaps(result[i].widgetGridRect, result[j].widgetGridRect) {
                        pair = (i, j)
                        break outer
                    }
                }
            }
            guard let (i, j) = pair else { break }

            // Prefer displacing the tile that is *not* the user-moved one; otherwise displace the higher index.
            let pushIndex: Int
            if result[i].id == movedId {
                pushIndex = j
            } else if result[j].id == movedId {
                pushIndex = i
            } else {
                pushIndex = j
            }

            let tile = result[pushIndex]
            if let resolved = firstNonOverlappingPlacement(for: tile, among: result) {
                result[pushIndex] = resolved
            } else {
                // No free cell (should be rare); leave as-is to avoid an infinite loop.
                break
            }
        }

        return result
    }
}

extension ExpandedIslandWidgetGrid {
    /// Outer inset from the board edge; gaps between logical cells (iOS-like gutters).
    static let boardMargin: CGFloat = 12
    static let interWidgetGap: CGFloat = 12

    /// Pixel `CGRect` (SwiftUI top-left coords) for a logical placement inside `boardSize`.
    static func frameInBoard(for placement: ExpandedWidgetPlacement, boardSize: CGSize) -> CGRect {
        let m = boardMargin
        let gap = interWidgetGap
        let innerW = max(0, boardSize.width - 2 * m)
        let innerH = max(0, boardSize.height - 2 * m)
        let cellPxW = (innerW - CGFloat(columns - 1) * gap) / CGFloat(columns)
        let cellPxH = (innerH - CGFloat(rows - 1) * gap) / CGFloat(rows)
        let g = placement.widgetGridRect
        let x = m + CGFloat(g.column) * (cellPxW + gap)
        let y = m + CGFloat(g.row) * (cellPxH + gap)
        let w = CGFloat(g.columnSpan) * cellPxW + CGFloat(max(0, g.columnSpan - 1)) * gap
        let h = CGFloat(g.rowSpan) * cellPxH + CGFloat(max(0, g.rowSpan - 1)) * gap
        return CGRect(x: x, y: y, width: w, height: h)
    }
}
