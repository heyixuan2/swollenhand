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

    @Test func typingThenFiveSlapsRecommendsAForce() {
        let c = calibrated()
        #expect(c.step == .adjust && c.slaps.count == 5 && c.caught == 5)
        #expect(abs(c.line - 0.56) < 0.03)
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

    @Test func theSliderPageShowsTypingAndSlaps() {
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
        #expect(abs(g - 0.8) < 0.05)
    }

    private func isKey(_ shown: Calibration.Try?, of size: Double) -> Bool {
        if case .key(let g)? = shown { abs(g - size) < 0.01 } else { false }
    }

    @Test func draggingTheLineIsKept() {
        let c = calibrated()
        c.line = 0.85
        #expect(c.caught == 2)
        var saved: Place?
        c.onFinish = { saved = $0 }
        c.finish()
        #expect(saved?.line == 0.85 && saved?.name == "木桌")
    }

    @Test(arguments: [0.03, 0.2, 1, 3]) func sliderPositionAndForceMatchBothWays(g: Double) {
        #expect(abs(ForceSlider.value(at: ForceSlider.position(g)) - g) < 1e-9)
    }
}
