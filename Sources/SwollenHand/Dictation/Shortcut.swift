import AppKit

/// A keyboard shortcut.
struct Shortcut: Codable, Equatable {
    var key: UInt16, flags: UInt64, name: String  // `name` is the key alone, e.g. "D" or "Space"

    init(key: UInt16, flags: NSEvent.ModifierFlags, name: String) {
        self.key = key
        self.flags = UInt64(flags.intersection([.command, .shift, .option, .control]).rawValue)
        self.name = name
    }

    var modifiers: NSEvent.ModifierFlags { .init(rawValue: UInt(flags)) }
    var label: String {
        let signs: [(NSEvent.ModifierFlags, String)] = [
            (.control, "⌃"), (.option, "⌥"), (.shift, "⇧"), (.command, "⌘"),
        ]
        let held = signs.filter { modifiers.contains($0.0) }.map(\.1).joined()
        return held + (key == KeyCode.space ? say("Space") : name)
    }

    /// Key down, then key up. NSEvent and CGEvent use the same modifier bits.
    var events: [CGEvent] {
        let source = CGEventSource(stateID: .privateState)
        return [true, false].compactMap { down in
            let event = CGEvent(keyboardEventSource: source, virtualKey: key, keyDown: down)
            event?.flags = CGEventFlags(rawValue: flags)
            // Without this flag system-wide shortcuts ignore function keys.
            if KeyCode.functionKeys.contains(key) { event?.flags.insert(.maskSecondaryFn) }
            return event
        }
    }

    /// Recorded from the keyboard. Plain letters are refused: they would type into whatever is in front.
    init?(recorded event: NSEvent) {
        let name = KeyCode.names[event.keyCode] ?? (event.charactersIgnoringModifiers ?? "").uppercased()
        let isFunctionKey = name.count > 1 && name.hasPrefix("F")
        let isHeldWithAnother = !event.modifierFlags.isDisjoint(with: [.command, .control, .option])
        guard !name.isEmpty, isFunctionKey || isHeldWithAnother else { return nil }
        self.init(key: event.keyCode, flags: event.modifierFlags, name: name)
    }

    private static let modifierWords: [String: NSEvent.ModifierFlags] = [
        "CMD": .command, "COMMAND": .command, "CMDORCTRL": .command, "COMMANDORCONTROL": .command, "META": .command,
        "SUPER": .command, "CTRL": .control, "CONTROL": .control, "ALT": .option, "OPTION": .option, "SHIFT": .shift,
    ]

    /// From the notation Claude's settings use, e.g. "Alt+Ctrl+Cmd+A".
    init?(accelerator: String) {
        var flags: NSEvent.ModifierFlags = []
        var key: (code: UInt16, name: String)?
        for word in accelerator.split(separator: "+").map({ $0.uppercased() }) {
            if let flag = Self.modifierWords[word] {
                flags.insert(flag)
            } else if let code = KeyCode.named(word) {
                key = (code, KeyCode.names[code] ?? word)
            } else {
                return nil
            }
        }
        guard let key else { return nil }
        self.init(key: key.code, flags: flags, name: key.name)
    }
}
