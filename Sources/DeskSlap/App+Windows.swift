import SwiftUI

extension DeskSlapApp: NSWindowDelegate {
    func connectWindows() {
        calibration.onFinish = { [weak self] p in self?.finished(p) }
        settings.onChange = { [weak self] a in
            self?.action = a
            a.store()
        }
        settings.onFinish = { [weak self] in self?.window?.close() }
        workout.stats = Stats.load()
        workout.onFinish = { [weak self] in self?.window?.close() }
    }

    /// Starts afresh with the current place.
    func listenAgain() {
        meter = SlapMeter(threshold: places.active.line)
    }

    @objc func calibrate() {
        calibration.begin(suggestedName: "")
        show(.calibration, "校准拍桌子", CalibrationView(model: calibration))
    }

    @objc func adjust() {
        calibration.adjust(places.active)
        show(.calibration, "调整力度", CalibrationView(model: calibration))
    }

    @objc func chooseAction() {
        settings.begin(action)
        listenAgain()
        show(.action, "拍一下，做什么", ActionSettingsView(model: settings, sounds: sounds))
    }

    @objc func showWorkout() {
        listenAgain()
        show(.workout, "拍击战绩", WorkoutView(model: workout))
    }

    private func show(_ p: Panel, _ title: String, _ view: some View) {
        let w = window ?? glassWindow()
        panel = p
        w.contentViewController = NSHostingController(rootView: view)
        w.title = title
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

    func finished(_ p: Place) {
        places.save(p)
        places.store()
        UserDefaults.standard.set(true, forKey: "calibrated")
        if firstRun { chooseAction() } else { window?.close() }
    }

    func windowWillClose(_: Notification) {
        settings.recording = false
        listenAgain()
        if firstRun, UserDefaults.standard.bool(forKey: "calibrated") {
            firstRun = false
            askForPermission()
        }
    }
}
