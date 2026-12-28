/// The numbers macOS gives to keys, by their place on the keyboard.
enum KeyCode {
    static let d: UInt16 = 2, m: UInt16 = 46
    static let returnKey: UInt16 = 36, space: UInt16 = 49, escape: UInt16 = 53

    static let names: [UInt16: String] = [
        49: "Space", 36: "↩", 48: "⇥", 51: "⌫", 123: "←", 124: "→", 125: "↓", 126: "↑",
        122: "F1", 120: "F2", 99: "F3", 118: "F4", 96: "F5", 97: "F6", 98: "F7", 100: "F8", 101: "F9", 109: "F10",
        103: "F11", 111: "F12",
    ]
    static let functionKeys: Set<UInt16> = [122, 120, 99, 118, 96, 97, 98, 100, 101, 109, 103, 111, 123, 124, 125, 126]
    private static let letters: [String: UInt16] = [
        "A": 0, "S": 1, "D": 2, "F": 3, "H": 4, "G": 5, "Z": 6, "X": 7, "C": 8, "V": 9, "B": 11, "Q": 12, "W": 13,
        "E": 14, "R": 15, "Y": 16, "T": 17, "O": 31, "U": 32, "I": 34, "P": 35, "L": 37, "J": 38, "K": 40, "N": 45,
        "M": 46,
    ]

    /// The key called `D`, `F5` or `SPACE`.
    static func named(_ word: String) -> UInt16? {
        letters[word] ?? names.first { $0.value.uppercased() == word }?.key
    }
}
