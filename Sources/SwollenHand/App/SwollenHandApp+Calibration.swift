import SwiftUI

/// The window of the calibration guide.
extension SwollenHandApp: NSWindowDelegate {
    func connectCalibration() {
        calibration.onFinish = { [weak self] strength in
            self?.model.save(strength)
            self?.isCalibrated = true
            self?.window?.close()
            self?.showPanel()
        }
    }

    func calibrate() {
        calibration.begin()
        let guide = window ?? glassWindow()
        guide.contentViewController = NSHostingController(rootView: CalibrationView(model: calibration))
        guide.title = say("Calibrate")
        if window == nil { guide.center() }
        window = guide
        NSApp.activate(ignoringOtherApps: true)
        guide.makeKeyAndOrderFront(nil)
    }

    /// See-through, so that the glass its content is drawn on has the desktop behind it.
    private func glassWindow() -> NSWindow {
        let new = NSWindow(
            contentRect: .zero, styleMask: [.titled, .closable, .fullSizeContentView], backing: .buffered, defer: true)
        new.titlebarAppearsTransparent = true
        new.titleVisibility = .hidden
        new.standardWindowButton(.miniaturizeButton)?.isHidden = true
        new.standardWindowButton(.zoomButton)?.isHidden = true
        new.isOpaque = false
        new.backgroundColor = .clear
        new.isReleasedWhenClosed = false
        new.delegate = self
        return new
    }

    func windowWillClose(_: Notification) { listenAgain() }
}
