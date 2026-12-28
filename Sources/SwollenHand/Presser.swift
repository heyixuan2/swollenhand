import AppKit

/// Carries out what a slap is set to do: brings the app to the front and presses its shortcut.
final class Presser: ObservableObject {
    /// Why the last slap opened nothing.
    @Published private(set) var problem: String?
    private let sounds: SlapSounds
    private var felt = ""

    init(sounds: SlapSounds) { self.sounds = sounds }

    func carryOut(_ chosen: Action, force g: Double) {
        let action = chosen.resolved(frontApp: NSWorkspace.shared.frontmostApplication?.bundleIdentifier)
        felt = force(g)
        guard let shortcut = action.shortcut else { return refuse(say("Felt %@, but no shortcut is set.", felt)) }
        guard AXIsProcessTrusted() else {
            return refuse(say("Felt %@, but the app has no Accessibility access yet.", felt))
        }
        if let owner = action.owner, NSRunningApplication.runningApplications(withBundleIdentifier: owner).isEmpty {
            return refuse(say("Felt %@, but %@ is not running.", felt, action.name))
        }
        guard let app = action.app else {
            sounds.play()
            for e in shortcut.events { e.post(tap: .cghidEventTap) }
            problem = nil
            return
        }
        guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: app) else {
            return refuse(say("Felt %@, but that app is not installed.", felt))
        }
        sounds.play()
        let config = NSWorkspace.OpenConfiguration()
        config.activates = true
        NSWorkspace.shared.openApplication(at: url, configuration: config) { _, _ in
            DispatchQueue.main.async { self.press(shortcut, for: action, triesLeft: 30) }
        }
    }

    /// Presses the shortcut only once the right app is really in front, so it can never land elsewhere.
    private func press(_ shortcut: Shortcut, for action: Action, triesLeft: Int) {
        if let app = NSWorkspace.shared.frontmostApplication, app.bundleIdentifier == action.app,
            app.isFinishedLaunching
        {
            for e in shortcut.events { e.postToPid(app.processIdentifier) }
            problem = nil
        } else if triesLeft == 0 {
            refuse(say("Felt %@, but the app did not come to the front, so nothing was pressed.", felt))
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                self.press(shortcut, for: action, triesLeft: triesLeft - 1)
            }
        }
    }

    private func refuse(_ why: String) {
        sounds.playRefusal()
        problem = why
    }
}
