import SwiftUI

/// Chooses what a slap does. Slaps made while this window is in front only show that they were felt.
final class ActionSettings: ObservableObject {
    @Published var action = Action.chatGPT
    @Published var recording = false
    @Published var refused = false
    @Published var lastTry: Double? { didSet { if lastTry != nil { tries += 1 } } }
    @Published private(set) var tries = 0
    var onChange: (Action) -> Void = { _ in }
    var onFinish: () -> Void = {}

    func begin(_ a: Action) { (action, recording, refused, lastTry, tries) = (a, false, false, nil, 0) }

    func set(_ change: (inout Action) -> Void) {
        change(&action)
        lastTry = nil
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
}
