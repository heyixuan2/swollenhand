import SwiftUI

/// Everything the panel under the menu bar icon shows and changes, apart from the action and the sound.
final class PanelModel: ObservableObject {
    enum Status: Equatable {
        case noPermission, paused
        case tried(Double)
        case waiting
    }

    @Published private(set) var strength: Strength
    @Published private(set) var stats: Stats
    @Published var paused = false
    @Published var trusted = true
    /// Went to allow it and came back without: macOS may hold on to an older copy of the app.
    @Published var askedPermission = false
    @Published var language = Language.current { didSet { Language.choose(language, defaults) } }
    /// The slap that ends dictation also sends it.
    @Published var sends: Bool { didSet { defaults.set(sends, forKey: "sends") } }
    @Published private(set) var lastTry: Double?
    @Published private(set) var tries = 0

    /// The force that counts is a different one now.
    var onNewLine: () -> Void = {}
    var onCalibrate: () -> Void = {}
    var onAskPermission: () -> Void = {}
    var onChooseSound: (SoundPlayer.Moment) -> Void = { _ in }
    var onQuit: () -> Void = {}
    private let defaults: UserDefaults

    init(_ defaults: UserDefaults = .standard) {
        self.defaults = defaults
        strength = Strength.load(defaults)
        stats = Stats.load(defaults)
        sends = defaults.bool(forKey: "sends")
    }

    var status: Status {
        if !trusted { return .noPermission }
        if paused { return .paused }
        return lastTry.map(Status.tried) ?? .waiting
    }

    var permissionHint: String? {
        guard askedPermission, !trusted else { return nil }
        return say("Already in the list? Remove it there with −, then click here again.")
    }

    /// Takes effect at once; `keepLine` stores it, which would be too much for every step of a drag.
    var line: Double {
        get { strength.line }
        set {
            strength.line = newValue
            onNewLine()
        }
    }

    func keepLine() { strength.store(defaults) }

    func save(_ new: Strength) {
        strength = new
        strength.store(defaults)
        onNewLine()
    }

    func forgetTries() { (lastTry, tries) = (nil, 0) }

    /// A slap made while the panel is open. It opens nothing, but a good one still counts for today.
    func tried(_ force: Double) {
        lastTry = force
        guard force >= line else { return }
        tries += 1
        count(force)
    }

    func count(_ force: Double) {
        stats.add(effort: force / strength.usualSlap)
        stats.store(defaults)
    }
}
