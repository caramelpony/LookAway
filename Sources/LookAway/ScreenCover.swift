import AppKit

/// Covers every display.
final class ScreenCover {
    var onClick: (() -> Void)?
    private(set) var panels: [OverlayPanel] = []

    var isVisible: Bool { !panels.isEmpty }

    func show(opacity: CGFloat) {
        guard !isVisible else { return }
        panels = NSScreen.screens.map { screen in
            let view = ClickableView()
            view.onClick = { [weak self] in self?.onClick?() }
            view.wantsLayer = true
            view.layer?.backgroundColor = NSColor.black.withAlphaComponent(opacity).cgColor
            view.addCenteredLabel(
                "Look back to reveal, or click to recalibrate here", size: 15, color: NSColor(white: 0.45, alpha: 1))
            return OverlayPanel(frame: screen.frame, contentView: view)
        }
        for panel in panels { panel.orderFrontRegardless() }
    }

    func hide() {
        for panel in panels { panel.close() }
        panels = []
    }
}

private final class ClickableView: NSView {
    var onClick: (() -> Void)?

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func mouseDown(with event: NSEvent) {
        onClick?()
    }
}
