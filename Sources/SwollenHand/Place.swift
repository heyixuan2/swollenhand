import Foundation

/// A place the user has calibrated: how hard they type and slap there, and the force that triggers.
struct Place: Codable, Equatable {
    var name: String, typing: Double, slaps: [Double], line: Double

    /// Just under the weakest slap. On four sampled surfaces this caught every normal slap and ignored
    /// typing and cups being put down, so those need no calibration step of their own.
    static func recommend(_ slaps: [Double]) -> Double { (slaps.min() ?? 0.25) * 0.8 }

    init(name: String, typing: Double, slaps: [Double], line: Double? = nil) {
        (self.name, self.typing, self.slaps) = (name, typing, slaps)
        self.line = line ?? Self.recommend(slaps)
    }

    /// Low enough to show slaps that are too light, while someone is trying out the line.
    static func trialThreshold(line: Double, typing: Double) -> Double { min(line, typing * 1.2) * 0.9 }

    static var uncalibrated: Place { Place(name: say("Not calibrated"), typing: 0.12, slaps: [], line: 0.2) }
}

/// Calibrated places and the one in use, kept in the app's preferences.
struct Places {
    var all: [Place] = []
    var current = ""
    var active: Place { all.first { $0.name == current } ?? all.last ?? .uncalibrated }

    mutating func save(_ p: Place) {
        if let i = all.firstIndex(where: { $0.name == p.name }) { all[i] = p } else { all.append(p) }
        current = p.name
    }

    static func load(_ d: UserDefaults = .standard) -> Places {
        let all = d.data(forKey: "places").flatMap { try? JSONDecoder().decode([Place].self, from: $0) }
        return Places(all: all ?? [], current: d.string(forKey: "place") ?? "")
    }

    func store(_ d: UserDefaults = .standard) {
        d.set(try? JSONEncoder().encode(all), forKey: "places")
        d.set(current, forKey: "place")
    }
}
