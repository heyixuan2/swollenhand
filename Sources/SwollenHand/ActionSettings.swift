import SwiftUI

/// Chooses what a slap does.
final class ActionSettings: ObservableObject {
    @Published var action = Action.chatGPT
    @Published var recording = false
    @Published var refused = false
    var onChange: (Action) -> Void = { _ in }

    func begin(_ a: Action) { (action, recording, refused) = (a, false, false) }

    func set(_ change: (inout Action) -> Void) {
        change(&action)
        onChange(action)
    }

    func choose(_ id: String) {
        if let picked = (Action.presets + [.custom]).first(where: { $0.id == id }) { set { $0 = picked } }
        (recording, refused) = (id == Action.custom.id, false)
    }

    /// Returns true if the key press was used up by the recorder.
    func keyDown(_ e: NSEvent) -> Bool {
        guard recording else { return false }
        if e.keyCode == 53 {
            recording = false
            return true
        }  // Esc
        guard let s = Shortcut(recorded: e) else {
            refused = true
            return true
        }
        set { $0.shortcut = s }
        (recording, refused) = (false, false)
        return true
    }

    /// Apps that are open now, plus the chosen one even if it is not.
    func apps() -> [(id: String, name: String)] {
        var all = NSWorkspace.shared.runningApplications.filter { $0.activationPolicy == .regular }
            .compactMap { a in a.bundleIdentifier.map { (id: $0, name: a.localizedName ?? $0) } }
        if let c = action.app, !all.contains(where: { $0.id == c }) {
            let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: c)
            all.append((c, url?.deletingPathExtension().lastPathComponent ?? c))
        }
        return all.sorted { $0.name.localizedCompare($1.name) == .orderedAscending }
    }
}
