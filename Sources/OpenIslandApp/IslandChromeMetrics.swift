import CoreGraphics

enum IslandChromeMetrics {
    static let openedShadowHorizontalInset: CGFloat = 18
    static let openedShadowBottomInset: CGFloat = 22
    static let closedShadowHorizontalInset: CGFloat = 12
    static let closedShadowBottomInset: CGFloat = 14
    static let closedHoverScale: CGFloat = 1.028
    /// Spacing between major blocks in the opened island body, and widget-board gutters (keep in sync with `ExpandedIslandWidgetGrid`).
    static let expandedIslandComponentSpacing: CGFloat = 10
    /// Vertical chrome in `IslandPanelView.openedContent` above the widget board (segmented picker + paddings + spacing).
    static let expandedIslandWidgetBoardChromeHeight: CGFloat = 52
}
