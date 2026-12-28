import AppKit

/// Owns the parts of the app, and passes on what the motion sensor feels.
final class SwollenHandApp: NSObject, NSApplicationDelegate {
    let sensor = MotionSensor()
    let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    let model = PanelModel()
    let settings = ActionSettings()
    let calibration = Calibration()
    let sounds: SoundPlayer
    let presser: Presser
    var firstRun = false
    var panel: PanelWindow?
    var panelCleanups: [() -> Void] = []  // for when the panel closes
    var window: NSWindow?  // the calibration guide
    private var meter = SlapMeter()
    private var busyUntil = 0.0  // no slaps right after one has done something

    var isCalibrated: Bool {
        get { UserDefaults.standard.bool(forKey: "calibrated") }
        set { UserDefaults.standard.set(newValue, forKey: "calibrated") }
    }

    override init() {
        sounds = SoundPlayer()
        presser = Presser(sounds: sounds)
    }

    func applicationDidFinishLaunching(_: Notification) {
        item.button?.image = .menuHand
        settings.begin(Action.load())
        listenAgain()

        let begin = Date()
        sensor.onSample = { [weak self] in self?.feed($0, at: Date().timeIntervalSince(begin)) }
        guard sensor.start() else { return giveUp() }

        connectPanel()
        connectCalibration()
        NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] in self?.keyDown($0) ?? $0 }
        if isCalibrated {
            askForPermission()
        } else {
            firstRun = true
            calibrate()
        }
    }

    private func giveUp() {
        let alert = NSAlert()
        alert.messageText = say("This Mac cannot feel a slap")
        alert.informativeText = [
            say("It takes a MacBook Pro from late 2021 on, or a MacBook Air from 2022 on."),
            say("MacBook Neo and desktop Macs do not have the sensor."),
        ].joined(separator: "\n")
        alert.runModal()
        NSApp.terminate(nil)
    }

    /// Opening the app again shows the panel, in case the menu bar icon is hidden behind the notch.
    func applicationShouldHandleReopen(_: NSApplication, hasVisibleWindows _: Bool) -> Bool {
        if window?.isVisible == true { window?.makeKeyAndOrderFront(nil) } else { showPanel() }
        return false
    }

    func applicationWillTerminate(_: Notification) { sensor.stop() }

    /// Starts afresh with the current force. While the panel is open, lighter slaps are shown as well.
    func listenAgain() {
        let strength = model.strength
        let trying = panel != nil
        meter = SlapMeter(
            threshold: trying ? Strength.trialThreshold(line: strength.line, typing: strength.typing) : strength.line)
    }

    /// Returns nil for a key that has been used up. Letters mean nothing in either window and would beep.
    private func keyDown(_ event: NSEvent) -> NSEvent? {
        let isEscape = event.keyCode == KeyCode.escape
        let worksTheWindow = KeyCode.names[event.keyCode] != nil || event.modifierFlags.contains(.command)
        if let panel, event.window === panel {
            if settings.keyDown(event) { return nil }
            if isEscape { hidePanel() }
            return worksTheWindow && !isEscape ? event : nil
        }
        guard window?.isVisible == true, !event.modifierFlags.contains(.command) else { return event }
        // Typing in the guide is part of the test.
        if !event.isARepeat { calibration.keyPressed() }
        switch calibration.step {
        case .typing: return nil
        case .confirm: return worksTheWindow || isEscape ? event : nil
        case .intro, .slapping: return event
        }
    }

    /// Slaps only try things out while one of the app's windows is in front. Once the user has moved on to another app
    /// they work for real, even with the window still open, except halfway through a calibration.
    static func isOnlyTrying(windowOpen: Bool, inFront: Bool, calibrating: Bool) -> Bool {
        windowOpen && (inFront || calibrating)
    }

    private func feed(_ sample: Acceleration, at time: Double) {
        let isTrying = Self.isOnlyTrying(
            windowOpen: window?.isVisible == true, inFront: NSApp.isActive, calibrating: calibration.step != .confirm)
        if isTrying { return calibration.feed(sample, at: time) }
        guard let force = meter.feed(sample, at: time).slap, time >= busyUntil else { return }
        guard !sounds.isLoud, !OwnInput.isRecent else { return }
        if panel != nil {
            if force >= model.line { sounds.play(.start) }
            return model.tried(force)
        }
        guard !model.paused else { return }
        model.count(force)
        busyUntil = time + 1
        presser.carryOut(settings.action, force: force, sends: model.sends)
    }

    func askForPermission() {
        _ = AXIsProcessTrustedWithOptions(
            [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary)
    }
}
