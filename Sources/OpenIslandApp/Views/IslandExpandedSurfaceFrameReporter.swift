import AppKit
import SwiftUI

/// Reports the island chrome view’s frame in **screen** coordinates so AppKit hit-testing
/// (leave-to-dismiss) matches the visible pill instead of the full transparent panel.
struct IslandExpandedSurfaceFrameReporter: NSViewRepresentable {
    var isExpanded: Bool
    var onFrameChange: (CGRect?) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onFrameChange: onFrameChange)
    }

    func makeNSView(context: Context) -> ReportingNSView {
        let view = ReportingNSView()
        view.coordinator = context.coordinator
        return view
    }

    func updateNSView(_ nsView: ReportingNSView, context: Context) {
        nsView.coordinator = context.coordinator
        nsView.isExpanded = isExpanded
        if !isExpanded {
            context.coordinator.reportFrame(from: nsView, isExpanded: false)
        }
    }

    @MainActor
final class Coordinator {
        let onFrameChange: (CGRect?) -> Void

        init(onFrameChange: @escaping (CGRect?) -> Void) {
            self.onFrameChange = onFrameChange
        }

        func reportFrame(from view: NSView, isExpanded: Bool) {
            guard isExpanded, let window = view.window else {
                onFrameChange(nil)
                return
            }
            let rectInWindowBase = view.convert(view.bounds, to: nil)
            let screenRect = window.convertToScreen(rectInWindowBase)
            onFrameChange(screenRect)
        }
    }

    final class ReportingNSView: NSView {
        weak var coordinator: Coordinator?
        var isExpanded: Bool = false

        override func layout() {
            super.layout()
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                self.coordinator?.reportFrame(from: self, isExpanded: self.isExpanded)
            }
        }
    }
}
