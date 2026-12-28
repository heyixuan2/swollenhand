import AppKit

final class DeskSlapApp: NSObject, NSApplicationDelegate {
    enum Panel { case calibration, action, workout }

    let sensor = MotionSensor()
    let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    let calibration = Calibration()
    let settings = ActionSettings()
    let workout = Workout()
    var places = Places.load()
    var action = Action.load()
    var meter = SlapMeter()
    var busyUntil = 0.0  // no slaps right after one has done something
    var panel = Panel.calibration
    var firstRun = false
    let sounds: SlapSounds
    let presser: Presser
    var paused = false
    var window: NSWindow?

    override init() {
        sounds = SlapSounds()
        presser = Presser(sounds: sounds)
    }

    func applicationDidFinishLaunching(_: Notification) {
        let menu = NSMenu()
        menu.delegate = self
        item.menu = menu
        item.button?.image = .menuHand
        listenAgain()

        let begin = Date()
        sensor.onSample = { [weak self] a in self?.feed(a, at: Date().timeIntervalSince(begin)) }
        guard sensor.start() else {
            let alert = NSAlert()
            alert.messageText = "这台 Mac 感觉不到拍桌子"
            alert.informativeText =
                "需要 2021 年及以后的 MacBook Pro（M1 Pro、M1 Max 起），或 2022 年及以后的 MacBook Air（M2 起）。MacBook Neo 和台式 Mac 用不了。"
            alert.runModal()
            return NSApp.terminate(nil)
        }

        connectWindows()
        NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] in self?.keyDown($0) ?? $0 }
        if UserDefaults.standard.bool(forKey: "calibrated") {
            askForPermission()
        } else {
            firstRun = true
            calibrate()
        }
    }

    /// Opening the app again shows a window, in case the menu bar icon is hidden behind the notch.
    func applicationShouldHandleReopen(_: NSApplication, hasVisibleWindows _: Bool) -> Bool {
        if window?.isVisible == true { window?.makeKeyAndOrderFront(nil) } else { chooseAction() }
        return false
    }

    func applicationWillTerminate(_: Notification) { sensor.stop() }

    /// Typing in the calibration window is part of the test, so it must not beep or press buttons there.
    /// Returns nil for a key that has been used up.
    private func keyDown(_ e: NSEvent) -> NSEvent? {
        guard window?.isVisible == true else { return e }
        if panel == .action { return settings.keyDown(e) ? nil : e }
        guard panel == .calibration, !e.modifierFlags.contains(.command) else { return e }
        if !e.isARepeat { calibration.keyPressed() }
        switch calibration.step {
        case .typing: return nil
        // Return, arrows and so on still work the window.
        case .adjust: return Shortcut.names[e.keyCode] == nil && e.keyCode != 53 ? nil : e
        default: return e
        }
    }

    private func feed(_ a: (Double, Double, Double), at time: Double) {
        let halfway = panel == .calibration && calibration.step != .adjust
        let open = onlyTrying(windowOpen: window?.isVisible == true, inFront: NSApp.isActive, calibrating: halfway)
        if open, panel == .calibration { return calibration.feed(a, at: time) }
        let force = meter.feed(a, at: time).slap
        guard let force, time >= busyUntil, !sounds.isPlaying, !paused || open,
            !isOwnInput(secondsSinceInput: secondsSinceInput())
        else { return }
        if open, panel == .action {
            settings.lastTry = force
            sounds.play()
            return
        }
        workout.stats.add(effort: force / places.active.usualSlap)
        workout.stats.store()
        if open { return }
        busyUntil = time + 1
        presser.carryOut(action, force: force)
    }

    func askForPermission() {
        _ = AXIsProcessTrustedWithOptions(
            [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary)
    }
}
