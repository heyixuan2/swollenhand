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
        let m = modifiers
        return (m.contains(.control) ? "⌃" : "") + (m.contains(.option) ? "⌥" : "") + (m.contains(.shift) ? "⇧" : "")
            + (m.contains(.command) ? "⌘" : "") + (key == 49 ? say("Space") : name)
    }

    /// Key down, then key up. NSEvent and CGEvent use the same modifier bits.
    var events: [CGEvent] {
        let source = CGEventSource(stateID: .privateState)
        return [true, false].compactMap { down in
            let e = CGEvent(keyboardEventSource: source, virtualKey: key, keyDown: down)
            e?.flags = CGEventFlags(rawValue: flags)
            // Without this flag system-wide shortcuts ignore function keys.
            if Self.functionKeys.contains(key) { e?.flags.insert(.maskSecondaryFn) }
            return e
        }
    }

    static let names: [UInt16: String] = [
        49: "Space", 36: "↩", 48: "⇥", 51: "⌫", 123: "←", 124: "→", 125: "↓", 126: "↑",
        122: "F1", 120: "F2", 99: "F3", 118: "F4", 96: "F5", 97: "F6", 98: "F7", 100: "F8", 101: "F9", 109: "F10",
        103: "F11", 111: "F12",
    ]
    static let functionKeys: Set<UInt16> = [122, 120, 99, 118, 96, 97, 98, 100, 101, 109, 103, 111, 123, 124, 125, 126]
    static let letters: [String: UInt16] = [
        "A": 0, "S": 1, "D": 2, "F": 3, "H": 4, "G": 5, "Z": 6, "X": 7, "C": 8, "V": 9, "B": 11, "Q": 12, "W": 13,
        "E": 14, "R": 15,
        "Y": 16, "T": 17, "O": 31, "U": 32, "I": 34, "P": 35, "L": 37, "J": 38, "K": 40, "N": 45, "M": 46,
    ]

    /// Recorded from the keyboard. Plain letters are refused: they would type into whatever is in front.
    init?(recorded e: NSEvent) {
        let name = Self.names[e.keyCode] ?? (e.charactersIgnoringModifiers ?? "").uppercased()
        let isFunctionKey = name.count > 1 && name.hasPrefix("F")
        guard !name.isEmpty, isFunctionKey || !e.modifierFlags.isDisjoint(with: [.command, .control, .option]) else {
            return nil
        }
        self.init(key: e.keyCode, flags: e.modifierFlags, name: name)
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
            } else if let code = Self.letters[word] ?? Self.names.first(where: { $0.value.uppercased() == word })?.key {
                key = (code, Self.names[code] ?? word)
            } else {
                return nil
            }
        }
        guard let key else { return nil }
        self.init(key: key.code, flags: flags, name: key.name)
    }
}
