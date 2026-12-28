import Foundation

/// How much slapping was done, day by day. Kept only in the app's preferences on this Mac.
struct Stats: Codable, Equatable {
    struct Day: Codable, Equatable { var slaps = 0, kcal = 0.0 }
    var days: [String: Day] = [:]  // "2026-12-28"

    /// A usual slap: lifting and swinging a forearm is about 13 J of work, and muscles need four to five
    /// times that in food energy, so 0.015 kcal; arm exercise at 3 MET comes to 0.04. A joke, not a measurement.
    static let kcalPerSlap = 0.02
    static let kcalPerPeanut = 5.7

    static func key(_ date: Date) -> String {
        let day = Calendar(identifier: .gregorian).dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", day.year ?? 0, day.month ?? 0, day.day ?? 0)
    }

    /// `effort` is the force compared with the user's usual slap on that desk, since a sofa shakes more than
    /// stone. It counts for at most double, so that hitting harder and harder does not pay.
    mutating func add(effort: Double, on date: Date = Date()) {
        var d = days[Self.key(date)] ?? Day()
        d.slaps += 1
        d.kcal += Self.kcalPerSlap * min(max(effort * effort, 0.5), 2)
        days[Self.key(date)] = d
    }

    func day(_ date: Date = Date()) -> Day { days[Self.key(date)] ?? Day() }
    var total: Int { days.values.reduce(0) { $0 + $1.slaps } }
    var best: Int { days.values.map(\.slaps).max() ?? 0 }

    private static func daysBefore(_ date: Date, _ days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: -days, to: date) ?? date
    }

    func week(until date: Date = Date()) -> [(label: String, slaps: Int)] {
        (0..<7).reversed().map { back in
            let d = Self.daysBefore(date, back)
            let names = ["日", "一", "二", "三", "四", "五", "六"]
            return (names[Calendar.current.component(.weekday, from: d) - 1], day(d).slaps)
        }
    }

    /// Days in a row with at least one slap. Today not having started yet does not break it.
    func streak(until date: Date = Date()) -> Int {
        var n = 0
        var back = day(date).slaps > 0 ? 0 : 1
        while day(Self.daysBefore(date, back)).slaps > 0 {
            n += 1
            back += 1
        }
        return n
    }

    /// How far today's calories go in peanuts.
    func peanuts() -> String {
        let kcal = day().kcal
        let toNext = Self.kcalPerPeanut - kcal.truncatingRemainder(dividingBy: Self.kcalPerPeanut)
        let left = Int((toNext / Self.kcalPerSlap).rounded(.up))
        let eaten = Int(kcal / Self.kcalPerPeanut)
        return eaten == 0 ? "再拍 \(left) 下，抵一颗花生。" : "今天抵了 \(eaten) 颗花生，再拍 \(left) 下抵下一颗。"
    }

    static func load(_ d: UserDefaults = .standard) -> Stats {
        d.data(forKey: "stats").flatMap { try? JSONDecoder().decode(Stats.self, from: $0) } ?? Stats()
    }
    func store(_ d: UserDefaults = .standard) { d.set(try? JSONEncoder().encode(self), forKey: "stats") }
}

extension Place {
    /// The middle one of the calibration slaps.
    var usualSlap: Double { slaps.isEmpty ? line / 0.8 : slaps.sorted()[slaps.count / 2] }
}
