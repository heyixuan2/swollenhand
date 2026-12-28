import Foundation
import Testing

@testable import SwollenHand

struct CalibrationTests {
    private static let slaps = [0.9, 0.7, 0.8, 1.0, 0.75]

    /// 25 seconds: typing from the first second on, then slaps from the thirteenth.
    private func calibrated(keys: Int = 25, slaps: [Double] = slaps, ownInput: Bool = false) -> Calibration {
        let guide = Calibration()
        guide.ownInput = { ownInput }
        guide.begin()
        guide.startTyping()
        let taps = (0..<keys).map { (at: 1 + Double($0) * 9.5 / Double(keys), size: 0.07) }
        let hits = taps + slaps.enumerated().map { (at: 13 + Double($0.offset) * 1.2, size: $0.element) }
        var next = 0
        for i in 0..<5000 {
            let time = Double(i) / 200
            while next < taps.count, taps[next].at <= time {
                guide.keyPressed()
                next += 1
            }
            guide.feed(motion(hits, at: time), at: time)
        }
        return guide
    }

    /// Three more seconds with one hit in them, and a key registering that long after it.
    private func play(_ size: Double, on guide: Calibration, from second: Double, keyAfter: Double? = nil) {
        for i in 0..<600 {
            let time = second + Double(i) / 200
            guide.feed(motion([(at: second + 2, size: size)], at: time), at: time)
            if let keyAfter, i == 400 + Int(keyAfter * 200) { guide.keyPressed() }
        }
    }

    @Test func typingThenFiveSlapsSetsAForceInBetween() {
        let guide = calibrated()
        #expect(guide.step == .confirm && guide.slaps.count == 5 && guide.slaps.allSatisfy { $0 >= guide.line })
        #expect(abs(guide.line - 0.54) < 0.03)
        #expect(abs(guide.typing - 0.07) < 0.01)
    }

    @Test func tooLittleTypingStartsThatStepAgain() {
        #expect(calibrated(keys: 5, slaps: []).step == .typing)
    }

    @Test func noSlapFeltSaysSoAndKeepsWaiting() {
        let guide = calibrated(slaps: [])
        #expect(guide.step == .slapping && !guide.hint.isEmpty)
    }

    @Test func joltsFromKeysAndClicksAreNotSlaps() {
        #expect(calibrated(ownInput: true).slaps.isEmpty)
    }

    @Test func theLastPageShowsTypingAndSlaps() {
        let guide = calibrated()
        play(0, on: guide, from: 100)
        play(0.05, on: guide, from: 103, keyAfter: 0.02)
        #expect(isKey(guide.lastTry, of: 0.05))
        #expect(guide.typing < 0.08)
        play(0.12, on: guide, from: 106, keyAfter: -0.01)
        #expect(isKey(guide.lastTry, of: 0.12))
        #expect(abs(guide.typing - 0.12) < 0.01)
        play(0.8, on: guide, from: 109)
        guard case .slap(let g)? = guide.lastTry else {
            Issue.record("the slap was not shown as one")
            return
        }
        #expect(abs(g - 0.8) < 0.05 && guide.slapShown == g)
        play(0, on: guide, from: 112)
        #expect(guide.lastTry == nil && guide.slapShown == guide.slaps.min() && guide.keyShown == guide.typing)
    }

    private func isKey(_ shown: Calibration.Try?, of size: Double) -> Bool {
        if case .key(let g)? = shown { abs(g - size) < 0.01 } else { false }
    }

    @Test func draggingTheLineIsKept() {
        let guide = calibrated()
        guide.line = 0.85
        var saved: Strength?
        guide.onFinish = { saved = $0 }
        guide.finish()
        #expect(saved?.line == 0.85 && saved?.slaps == guide.slaps)
    }

    /// Hardest key, lightest slap and hardest cup or phone put down, in g, on metal, stone, wood and a sofa.
    @Test(arguments: [(0.122, 0.736, 0.131), (0.067, 0.254, 0.186), (0.072, 0.674, 0.481), (0.092, 1.62, 0.636)])
    func cupsStayUnderTheForceInBetween(typing: Double, slap: Double, cup: Double) {
        let line = Strength.between(typing: typing, slaps: [slap, slap * 1.3])
        #expect(typing < line && cup < line && line < slap)
    }

    @Test func startingOverForgetsEverything() {
        let guide = calibrated()
        guide.begin()
        #expect(guide.step == .intro && guide.slaps.isEmpty && guide.typing == 0 && guide.lastTry == nil)
    }

    @Test(arguments: [0.03, 0.2, 1, 3]) func positionAndForceMatchBothWays(g: Double) {
        #expect(abs(ForceScale.value(at: ForceScale.position(g)) - g) < 1e-9)
    }
}
