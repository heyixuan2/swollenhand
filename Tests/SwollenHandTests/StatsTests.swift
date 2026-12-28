import Foundation
import Testing

@testable import SwollenHand

struct StatsTests {
    private let noon = Date(timeIntervalSince1970: 1_798_477_200)

    private func ago(_ days: Int) -> Date { Calendar.current.date(byAdding: .day, value: -days, to: noon) ?? noon }

    /// 285 slaps today, a brutal one yesterday, one the day before, a day off, and one before that.
    private var stats: Stats {
        var stats = Stats()
        for _ in 0..<285 { stats.add(effort: 1, on: noon) }
        stats.add(effort: 10, on: ago(1))
        stats.add(effort: 1, on: ago(2))
        stats.add(effort: 1, on: ago(4))
        return stats
    }

    @Test func caloriesArePeanuts() {
        #expect(abs(stats.day(noon).kcal - Stats.kcalPerPeanut) < 0.01)
        #expect(abs(stats.day(ago(1)).kcal - 2 * Stats.kcalPerSlap) < 1e-9)
    }

    @Test func totalsAndWeek() {
        #expect(stats.total == 288 && stats.best == 285)
        #expect(stats.week(until: noon) == [0, 0, 1, 0, 1, 1, 285])
    }

    @Test func aStreakEndsAtTheFirstDayOffButNotBecauseTodayIsYoung() {
        #expect(stats.streak(until: noon) == 3)
        #expect(stats.streak(until: ago(-1)) == 3)
        #expect(stats.streak(until: ago(-2)) == 0)
    }

    @Test func survivesARestart() throws {
        try withScratchDefaults { defaults in
            stats.store(defaults)
            #expect(Stats.load(defaults) == stats)
        }
    }
}
