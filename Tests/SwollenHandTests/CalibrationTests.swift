import Foundation
import Testing

@testable import SwollenHand

@Suite struct CalibrationTests {
    private static let slaps = [0.9, 0.7, 0.8, 1.0, 0.75]

    /// 25 seconds: typing from the first second on, then slaps from the thirteenth.
    private func calibrated(keys: Int = 25, slaps: [Double] = slaps, ownInput: Bool = false) -> Calibration {
        let c = Calibration()
        c.ownInput = { ownInput }
        c.begin(suggestedName: " 木桌 ")
        c.startTyping()
        let taps = (0..<keys).map { (at: 1 + Double($0) * 9.5 / Double(keys), size: 0.07) }
        let hits = taps + slaps.enumerated().map { (at: 13 + Double($0.offset) * 1.2, size: $0.element) }
        var next = 0
        for i in 0..<5000 {
            let t = Double(i) / 200
            while next < taps.count, taps[next].at <= t {
                c.keyPressed()
                next += 1
            }
            c.feed(motion(hits, at: t), at: t)
        }
        return c
    }

    /// Three more seconds with one hit in them, and a key registering that long after it.
    private func play(_ size: Double, on c: Calibration, from second: Double, keyAfter: Double? = nil) {
        for i in 0..<600 {
            let t = second + Double(i) / 200
            c.feed(motion([(at: second + 2, size: size)], at: t), at: t)
            if let keyAfter, i == 400 + Int(keyAfter * 200) { c.keyPressed() }
        }
    }

    @Test func typingThenFiveSlapsSetsAForceInBetween() {
        let c = calibrated()
        #expect(c.step == .confirm && c.slaps.count == 5 && c.slaps.allSatisfy { $0 >= c.line })
        #expect(abs(c.line - 0.54) < 0.03)
        #expect(abs(c.typing - 0.07) < 0.01)
    }

    @Test func tooLittleTypingStartsThatStepAgain() {
        #expect(calibrated(keys: 5, slaps: []).step == .typing)
    }

    @Test func noSlapFeltSaysSoAndKeepsWaiting() {
        let c = calibrated(slaps: [])
        #expect(c.step == .slapping && !c.hint.isEmpty)
    }

    @Test func joltsFromKeysAndClicksAreNotSlaps() {
        #expect(calibrated(ownInput: true).slaps.isEmpty)
    }

    @Test func theLastPageShowsTypingAndSlaps() {
        let c = calibrated()
        play(0, on: c, from: 100)
        play(0.05, on: c, from: 103, keyAfter: 0.02)
        #expect(isKey(c.lastTry, of: 0.05))
        #expect(c.typing < 0.08)
        play(0.12, on: c, from: 106, keyAfter: -0.01)
        #expect(isKey(c.lastTry, of: 0.12))
        #expect(abs(c.typing - 0.12) < 0.01)
        play(0.8, on: c, from: 109)
        guard case .slap(let g)? = c.lastTry else {
            Issue.record("the slap was not shown as one")
            return
        }
        #expect(abs(g - 0.8) < 0.05 && c.slapShown == g)
        play(0, on: c, from: 112)
        #expect(c.lastTry == nil && c.slapShown == c.slaps.min() && c.keyShown == c.typing)
    }

    private func isKey(_ shown: Calibration.Try?, of size: Double) -> Bool {
        if case .key(let g)? = shown { abs(g - size) < 0.01 } else { false }
    }

    @Test func draggingTheLineIsKept() {
        let c = calibrated()
        c.line = 0.85
        var saved: Place?
        c.onFinish = { saved = $0 }
        c.finish()
        #expect(saved?.line == 0.85 && saved?.name == "木桌")
    }

    /// Hardest key, lightest slap and hardest cup or phone put down, in g, on metal, stone, wood and a sofa.
    @Test(arguments: [(0.122, 0.736, 0.131), (0.067, 0.254, 0.186), (0.072, 0.674, 0.481), (0.092, 1.62, 0.636)])
    func cupsStayUnderTheForceInBetween(typing: Double, slap: Double, cup: Double) {
        let line = Place.between(typing: typing, slaps: [slap, slap * 1.3])
        #expect(typing < line && cup < line && line < slap)
    }

    @Test func startingOverForgetsEverything() {
        let c = calibrated()
        c.begin(suggestedName: c.name)
        #expect(c.step == .intro && c.slaps.isEmpty && c.typing == 0 && c.lastTry == nil)
    }

    @Test(arguments: [0.03, 0.2, 1, 3]) func positionAndForceMatchBothWays(g: Double) {
        #expect(abs(ForceScale.value(at: ForceScale.position(g)) - g) < 1e-9)
    }
}
