import AppKit

enum SlapSound: String, CaseIterable, Identifiable {
    case scifi, duck, gong, cat, custom, off

    static let builtIn: [SlapSound] = [.scifi, .duck, .gong, .cat]
    var id: String { rawValue }

    var name: String {
        switch self {
        case .scifi: say("Reactor")
        case .duck: say("Rubber duck")
        case .gong: say("Gong")
        case .cat: say("Upset cat")
        case .custom: say("Custom")
        case .off: say("Off")
        }
    }
}

/// Plays what is heard when a slap is felt.
final class SlapSounds: ObservableObject {
    /// Dictation starts right after a slap and would hear a longer one.
    static let longest = 2.0

    @Published private(set) var choice: SlapSound
    @Published private(set) var fileName: String?
    @Published private(set) var problem = ""
    private let defaults: UserDefaults
    private let folder: URL
    private var current: NSSound?

    init(
        _ defaults: UserDefaults = .standard, folder: URL = .applicationSupportDirectory.appending(path: "Swollen Hand")
    ) {
        self.defaults = defaults
        self.folder = folder
        fileName = defaults.string(forKey: "soundFile")
        choice = defaults.string(forKey: "sound").flatMap(SlapSound.init) ?? .scifi
    }

    /// A loud sound shakes the Mac, which must not count as another slap.
    var isPlaying: Bool { current?.isPlaying == true }

    func play() {
        current?.stop()
        current = file.flatMap { NSSound(contentsOf: $0, byReference: true) }
        guard let sound = current else { return }
        sound.play()
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.longest) { sound.stop() }
    }

    /// Something stood in the way of the slap.
    func playRefusal() {
        if choice != .off { NSSound(named: "Basso")?.play() }
    }

    func choose(_ sound: SlapSound) {
        choice = sound
        problem = ""
        defaults.set(sound.rawValue, forKey: "sound")
        play()
    }

    /// Keeps a copy, so that the sound survives the original being moved or deleted.
    func use(_ original: URL) {
        guard NSSound(contentsOf: original, byReference: true) != nil else {
            problem = say("That file cannot be played. Try another one.")
            return
        }
        do {
            let data = try Data(contentsOf: original)
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try data.write(to: copy(of: original.lastPathComponent), options: .atomic)
        } catch {
            problem = say("That file could not be saved.")
            return
        }
        fileName = original.lastPathComponent
        defaults.set(fileName, forKey: "soundFile")
        choose(.custom)
    }

    /// The ending stays, because some formats are only recognised by it.
    private func copy(of name: String) -> URL { folder.appending(path: "sound.\((name as NSString).pathExtension)") }

    private var file: URL? {
        switch choice {
        case .off: nil
        case .custom: fileName.map(copy)
        default: Bundle.main.url(forResource: choice.rawValue, withExtension: "wav", subdirectory: "Sounds")
        }
    }
}
