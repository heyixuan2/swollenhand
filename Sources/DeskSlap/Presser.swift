import AppKit

/// Carries out what a slap is set to do: brings the app to the front and presses its shortcut.
final class Presser {
    /// What happened last, for the first line of the menu.
    private(set) var status = "等你拍桌子"
    private let sounds: SlapSounds
    private var what = ""

    init(sounds: SlapSounds) { self.sounds = sounds }

    func carryOut(_ chosen: Action, force g: Double) {
        let action = chosen.resolved(frontApp: NSWorkspace.shared.frontmostApplication?.bundleIdentifier)
        what = "拍到了（\(force(g))）"
        guard let shortcut = action.shortcut else { return refuse("没有设置要按什么键") }
        guard AXIsProcessTrusted() else { return refuse("还没有辅助功能权限") }
        if let owner = action.owner, NSRunningApplication.runningApplications(withBundleIdentifier: owner).isEmpty {
            return refuse(" \(action.name) 没在运行")
        }
        guard let app = action.app else {
            sounds.play()
            for e in shortcut.events { e.post(tap: .cghidEventTap) }
            return succeed(action)
        }
        guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: app) else {
            return refuse("没有安装这个 App")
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
            succeed(action)
        } else if triesLeft == 0 {
            refuse(" App 没能切到最前面，没有按键")
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                self.press(shortcut, for: action, triesLeft: triesLeft - 1)
            }
        }
    }

    private func succeed(_ action: Action) {
        status = "\(what)，已按 \(action.label)"
    }

    private func refuse(_ why: String) {
        sounds.playRefusal()
        status = "\(what)，但\(why)"
    }
}
