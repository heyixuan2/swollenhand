import Testing

@testable import SwollenHand

struct SlapMeterTests {
    /// Ten seconds of made-up motion at 200 samples a second.
    private func slaps(_ hits: [Hit], over line: Double = 0.06, tilt: Double = 0, fade: Double = 25) -> [Double] {
        var meter = SlapMeter(threshold: line)
        return (0..<2000).compactMap { i in
            let time = Double(i) / 200
            return meter.feed(motion(hits, at: time, tilt: tilt, fade: fade), at: time).slap
        }
    }

    @Test func stillnessTypingAndTiltingAreNotSlaps() {
        #expect(slaps([]).isEmpty)
        #expect(slaps((1...30).map { (Double($0) * 0.25, 0.03) }).isEmpty)
        #expect(slaps([], tilt: 0.02).isEmpty)
    }

    @Test func everySlapCounts() {
        #expect(slaps([(2, 0.12), (4, 0.12), (6, 0.12)]).count == 3)
        #expect(slaps([(3, 0.4), (3.3, 0.4), (3.6, 0.4)], over: 0.2).count == 3)
    }

    @Test func aRingingSlapCountsOnceAtItsPeak() throws {
        let one = slaps([(3, 0.4)])
        #expect(one.count == 1)
        #expect(abs(try #require(one.first) - 0.4) < 0.03)
        #expect(slaps([(3, 1.0)], over: 0.2, fade: 6).count == 1)
    }
}
