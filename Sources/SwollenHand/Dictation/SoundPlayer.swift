import AppKit

/// A set of sounds to choose from.
enum SlapSound: String, CaseIterable, Identifiable {
    case touch, open, night, quick, far, custom, off

    static let builtIn: [SlapSound] = [.touch, .open, .night, .quick, .far]
    var id: String { rawValue }

    var name: String {
        switch self {
        case .touch: say("Light touch")
        case .open: say("Open air")
        case .night: say("Night")
        case .quick: say("Quick two")
        case .far: say("Far away")
        case .custom: say("Custom")
        case .off: say("Off")
        }
    }
}

/// Plays what is heard when a slap is felt: a rising sound when dictation starts, a falling one
/// when it ends, and one that falls and flies off when it is sent as well.
final class SlapSounds: ObservableObject {
    enum Moment: String, CaseIterable { case start, end, send }
    static let longest = 2.0

    @Published private(set) var choice: SlapSound
    /// The user's own sounds, by what they are for. One that is missing is replaced by another.
    @Published private(set) var files: [Moment: String] = [:]
    @Published private(set) var problem = ""
    private let defaults: UserDefaults
    private let folder: URL
    private var current: NSSound?
    private var began = Date.distantPast

    init(
        _ defaults: UserDefaults = .standard, folder: URL = .applicationSupportDirectory.appending(path: "Swollen Hand")
    ) {
        self.defaults = defaults
        self.folder = folder
        choice = defaults.string(forKey: "sound").flatMap(SlapSound.init) ?? .touch
        for moment in Moment.allCases { files[moment] = defaults.string(forKey: Self.key(moment)) }
    }

    var ownName: String? {
        let names = Moment.allCases.compactMap { files[$0] }
        return names.isEmpty ? nil : names.joined(separator: " / ")
    }

    var isPlaying: Bool { current?.isPlaying == true }
    /// A loud sound shakes the Mac, which must not count as another slap. Its long echo is too soft for that.
    var isLoud: Bool { isPlaying && Date().timeIntervalSince(began) < 1 }

    func play(_ moment: Moment) {
        current?.stop()
        current = file(for: moment).flatMap { NSSound(contentsOf: $0, byReference: true) }
        guard let sound = current else { return }
        began = Date()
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
        play(.start)
        guard file(for: .start) != file(for: .end), let first = current else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) { [weak self] in
            if self?.current === first { self?.play(.end) }
        }
    }

    /// Keeps a copy, so that the sound survives the original being moved or deleted.
    func use(_ original: URL, for moment: Moment) {
        guard NSSound(contentsOf: original, byReference: true) != nil else {
            problem = say("That file cannot be played. Try another one.")
            return
        }
        do {
            let data = try Data(contentsOf: original)
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try data.write(to: copy(of: original.lastPathComponent, for: moment), options: .atomic)
        } catch {
            problem = say("That file could not be saved.")
            return
        }
        files[moment] = original.lastPathComponent
        defaults.set(original.lastPathComponent, forKey: Self.key(moment))
        (choice, problem) = (.custom, "")
        defaults.set(choice.rawValue, forKey: "sound")
        play(moment)
    }

    /// The ending stays, because some formats are only recognized by it.
    private func copy(of name: String, for moment: Moment) -> URL {
        let stem = moment == .start ? "sound" : "sound-\(moment.rawValue)"
        return folder.appending(path: "\(stem).\((name as NSString).pathExtension)")
    }

    private static func key(_ moment: Moment) -> String {
        moment == .start ? "soundFile" : "soundFile" + moment.rawValue.capitalized
    }

    private func file(for moment: Moment) -> URL? {
        switch choice {
        case .off: nil
        case .custom:
            [moment, .end, .start].lazy.compactMap { one in self.files[one].map { self.copy(of: $0, for: one) } }.first
        default:
            Bundle.main.url(
                forResource: "\(choice.rawValue)-\(moment.rawValue)", withExtension: "wav", subdirectory: "Sounds")
        }
    }
}
