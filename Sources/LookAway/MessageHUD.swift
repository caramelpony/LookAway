import AppKit

/// A short message in the middle of the screen.
final class MessageHUD {
    private var panel: OverlayPanel?

    func show(_ text: String) {
        hide()
        guard let screen = NSScreen.main else { return }
        let size = NSSize(width: 460, height: 90)
        let origin = NSPoint(x: screen.frame.midX - size.width / 2, y: screen.frame.midY - size.height / 2)

        let view = NSView()
        view.wantsLayer = true
        view.layer?.backgroundColor = NSColor(white: 0.1, alpha: 0.92).cgColor
        view.layer?.cornerRadius = 16
        view.addCenteredLabel(text, size: 20, color: .white)

        let panel = OverlayPanel(frame: NSRect(origin: origin, size: size), contentView: view)
        panel.ignoresMouseEvents = true
        panel.orderFrontRegardless()
        self.panel = panel
    }

    func hide() {
        panel?.close()
        panel = nil
    }
}
