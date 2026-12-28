import AppKit

/// Has no title bar, and takes keys without taking the front from the app the user is in.
final class PanelWindow: NSPanel {
    override var canBecomeKey: Bool { true }

    init(_ content: NSView) {
        super.init(
            contentRect: .zero,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered, defer: false)
        contentView = content
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        level = .statusBar
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient]
        isReleasedWhenClosed = false
    }
}
