import Foundation

/// How hard the user types and slaps, and the force that triggers.
struct Strength: Codable, Equatable {
    var typing: Double, slaps: [Double], line: Double

    static let uncalibrated = Strength(typing: 0.12, slaps: [], line: 0.2)

    /// The middle one of the calibration slaps.
    var usualSlap: Double { slaps.isEmpty ? line / 0.8 : slaps.sorted()[slaps.count / 2] }

    /// Between the hardest key and the lightest slap, three quarters of the way to the slap. Half way is
    /// too low: on stone and wood, putting a cup down would count.
    static func between(typing: Double, slaps: [Double]) -> Double {
        guard let lightest = slaps.min() else { return uncalibrated.line }
        return typing + 0.75 * (lightest - typing)
    }

    /// Low enough to show slaps that are too light, while someone is trying out the line.
    static func trialThreshold(line: Double, typing: Double) -> Double { min(line, typing * 1.2) * 0.9 }

    static func load(_ defaults: UserDefaults = .standard) -> Strength {
        let saved = defaults.data(forKey: "strength").flatMap { try? JSONDecoder().decode(Strength.self, from: $0) }
        return saved ?? fromPlaces(defaults) ?? .uncalibrated
    }

    func store(_ defaults: UserDefaults = .standard) {
        defaults.set(try? JSONEncoder().encode(self), forKey: "strength")
    }

    /// The app used to keep one for each place, by name. The one that was in use carries on.
    private static func fromPlaces(_ defaults: UserDefaults) -> Strength? {
        struct Place: Decodable { var name: String, typing: Double, slaps: [Double], line: Double }
        let saved = defaults.data(forKey: "places")
        let all = saved.flatMap { try? JSONDecoder().decode([Place].self, from: $0) } ?? []
        let used = all.first { $0.name == defaults.string(forKey: "place") } ?? all.last
        return used.map { Strength(typing: $0.typing, slaps: $0.slaps, line: $0.line) }
    }
}
