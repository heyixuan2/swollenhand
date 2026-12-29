import AppKit

/// Carries out what a slap is set to do: brings the app to the front and presses its shortcut.
final class Presser: ObservableObject {
    /// Why the last slap opened nothing.
    @Published private(set) var problem: String?
    private let sounds: SoundPlayer
    private let sender = Sender()
    private var sends = false
    private var felt = ""

    init(sounds: SoundPlayer) { self.sounds = sounds }

    /// `sends`: the slap that ends dictation also sends what was said.
    func carryOut(_ chosen: Action, force g: Double, sends: Bool) {
        if sender.isWaiting {
            sender.cancel()
            sounds.play(.end)
            problem = say("You slapped again, so nothing was sent. Your words are still there.")
            return
        }
        sender.cancel()
        let front = NSWorkspace.shared.frontmostApplication?.bundleIdentifier
        let action = chosen.resolved(frontApp: front)
        felt = force(g)
        self.sends = sends && action.canSend
        guard let shortcut = action.shortcut else { return refuse(say("Felt %@, but no shortcut is set.", felt)) }
        guard AXIsProcessTrusted() else {
            return refuse(say("Felt %@, but the app has no Accessibility access yet.", felt))
        }
        if let owner = action.owner, NSRunningApplication.runningApplications(withBundleIdentifier: owner).isEmpty {
            return refuse(say("Felt %@, but %@ is not running.", felt, action.name))
        }
        // The same shortcut starts and stops, so what it will do now depends on whether the app is recording.
        let ends = (action.listener ?? front).map { Microphone.isUsed(by: $0) } == true
        guard let app = action.app else {
            if !ends { sounds.play(.start) }
            for event in shortcut.events { event.post(tap: .cghidEventTap) }
            return pressed(action, ends: ends, in: NSWorkspace.shared.frontmostApplication)
        }
        guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: app) else {
            return refuse(say("Felt %@, but that app is not installed.", felt))
        }
        if !ends { sounds.play(.start) }
        // Opening an app that is in front already would only cost time.
        if front == app { return press(shortcut, for: action, ends: ends, triesLeft: 30) }
        let config = NSWorkspace.OpenConfiguration()
        config.activates = true
        NSWorkspace.shared.openApplication(at: url, configuration: config) { _, _ in
            DispatchQueue.main.async { self.press(shortcut, for: action, ends: ends, triesLeft: 30) }
        }
    }

    /// Presses the shortcut only once the right app is really in front, so it can never land elsewhere.
    private func press(_ shortcut: Shortcut, for action: Action, ends: Bool, triesLeft: Int) {
        if let app = NSWorkspace.shared.frontmostApplication, app.bundleIdentifier == action.app,
            app.isFinishedLaunching
        {
            if ends, sends, action.returnEndsAndSends, let listener = action.listener,
                TextBox(of: app.processIdentifier).text != nil
            {
                problem = nil
                sounds.play(.send)
                return sender.endWithReturn(in: app, listener: listener) { [weak self] in
                    for event in shortcut.events { event.postToPid(app.processIdentifier) }
                    self?.send(action, in: app)
                }
            }
            for event in shortcut.events { event.postToPid(app.processIdentifier) }
            pressed(action, ends: ends, in: app)
        } else if triesLeft == 0 {
            refuse(say("Felt %@, but the app did not come to the front, so nothing was pressed.", felt))
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                self.press(shortcut, for: action, ends: ends, triesLeft: triesLeft - 1)
            }
        }
    }

    /// The ending is heard only now, or the last words would have it in them.
    private func pressed(_ action: Action, ends: Bool, in app: NSRunningApplication?) {
        problem = nil
        guard sends, let app else {
            if ends { sounds.play(.end) }
            return
        }
        guard ends else { return sender.dictationBegan(in: app) }
        // Claude's box already shows what was said. If that is nothing, this is a plain ending.
        let nothingYet = action.writesWhileListening && TextBox(of: app.processIdentifier).text?.isBlank == true
        sounds.play(nothingYet ? .end : .send)
        send(action, in: app)
    }

    private func send(_ action: Action, in app: NSRunningApplication) {
        guard let listener = app.bundleIdentifier else { return }
        sender.send(action, in: app, listener: listener) { [weak self] outcome in
            switch outcome {
            case .sent, .nothingSaid: break
            // Not worth an alarm: most likely another page or app was opened in the meantime.
            case .leftInBox: self?.problem = say("Nothing was sent. What you said is still in the text box.")
            case .returnIgnored: self?.refuse(say("The app did not send it. Your words are still there."))
            }
        }
    }

    /// It has been read, or is no longer true.
    func forgetProblem() { problem = nil }

    func refuse(_ why: String) {
        sounds.playRefusal()
        problem = why
    }
}
