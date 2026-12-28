import SwiftUI

/// Everything the panel under the menu bar icon shows and changes, apart from the action and the sound.
final class PanelModel: ObservableObject {
    enum Status: Equatable {
        case noPermission, paused
        case tried(Double)
        case waiting
    }

    @Published private(set) var places: Places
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

    /// The force that counts, or the place it belongs to, is a different one now.
    var onNewLine: () -> Void = {}
    /// Opens the guide, with a name for the place filled in.
    var onCalibrate: (String) -> Void = { _ in }
    var onAskPermission: () -> Void = {}
    var onChooseSound: (SlapSounds.Moment) -> Void = { _ in }
    var onQuit: () -> Void = {}
    private let defaults: UserDefaults

    init(_ defaults: UserDefaults = .standard) {
        self.defaults = defaults
        places = Places.load(defaults)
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

    var place: Place { places.active }

    /// Takes effect at once; `keepLine` stores it, which would be too much for every step of a drag.
    var line: Double {
        get { place.line }
        set {
            var changed = place
            changed.line = newValue
            places.save(changed)
            onNewLine()
        }
    }

    func keepLine() { places.store(defaults) }

    func save(_ place: Place) {
        places.save(place)
        places.store(defaults)
        onNewLine()
    }

    func choosePlace(_ name: String) {
        places.current = name
        places.store(defaults)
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
        stats.add(effort: force / place.usualSlap)
        stats.store(defaults)
    }
}
