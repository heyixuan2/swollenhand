import SwiftUI

/// The window of the calibration guide.
extension SwollenHandApp: NSWindowDelegate {
    func connectCalibration() {
        calibration.onFinish = { [weak self] strength in
            self?.model.save(strength)
            UserDefaults.standard.set(true, forKey: "calibrated")
            self?.window?.close()
            self?.showPanel()
        }
    }

    func calibrate() {
        calibration.begin()
        let w = window ?? glassWindow()
        w.contentViewController = NSHostingController(rootView: CalibrationView(model: calibration))
        w.title = say("Calibrate")
        if window == nil { w.center() }
        window = w
        NSApp.activate(ignoringOtherApps: true)
        w.makeKeyAndOrderFront(nil)
    }

    /// See-through, so that the glass its content is drawn on has the desktop behind it.
    private func glassWindow() -> NSWindow {
        let w = NSWindow(
            contentRect: .zero, styleMask: [.titled, .closable, .fullSizeContentView], backing: .buffered, defer: true)
        w.titlebarAppearsTransparent = true
        w.titleVisibility = .hidden
        w.standardWindowButton(.miniaturizeButton)?.isHidden = true
        w.standardWindowButton(.zoomButton)?.isHidden = true
        w.isOpaque = false
        w.backgroundColor = .clear
        w.isReleasedWhenClosed = false
        w.delegate = self
        return w
    }

    func windowWillClose(_: Notification) { listenAgain() }
}
