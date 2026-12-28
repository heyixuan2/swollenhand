import SwiftUI

/// Chooses what a slap does.
final class ActionSettings: ObservableObject {
    @Published var action = Action.chatGPT
    @Published var recording = false
    @Published var refused = false
    var onChange: (Action) -> Void = { _ in }

    func begin(_ saved: Action) { (action, recording, refused) = (saved, false, false) }

    func set(_ change: (inout Action) -> Void) {
        change(&action)
        onChange(action)
    }

    func choose(_ id: String) {
        if let picked = (Action.presets + [.custom]).first(where: { $0.id == id }) { set { $0 = picked } }
        (recording, refused) = (id == Action.custom.id, false)
    }

    /// Returns true if the key press was used up by the recorder.
    func keyDown(_ event: NSEvent) -> Bool {
        guard recording else { return false }
        if event.keyCode == KeyCode.escape {
            recording = false
            return true
        }
        guard let shortcut = Shortcut(recorded: event) else {
            refused = true
            return true
        }
        set { $0.shortcut = shortcut }
        (recording, refused) = (false, false)
        return true
    }

    /// Apps that are open now, plus the chosen one even if it is not.
    func apps() -> [(id: String, name: String)] {
        var all = NSWorkspace.shared.runningApplications.filter { $0.activationPolicy == .regular }
            .compactMap { app in app.bundleIdentifier.map { (id: $0, name: app.localizedName ?? $0) } }
        if let chosen = action.app, !all.contains(where: { $0.id == chosen }) {
            let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: chosen)
            all.append((chosen, url?.deletingPathExtension().lastPathComponent ?? chosen))
        }
        return all.sorted { $0.name.localizedCompare($1.name) == .orderedAscending }
    }
}
