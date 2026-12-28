import Testing

@testable import SwollenHand

struct DeliveryTests {
    /// Looks ten times a second at a box that may change with every ↩. Returns how it ended and how many were pressed.
    private func run(
        _ text: String, inFrontFor: Double = .infinity, _ box: (_ presses: Int, _ time: Double) -> String?
    ) -> (Delivery.Verdict, presses: Int) {
        var delivery = Delivery(of: text)
        var presses = 0
        for i in 0..<300 {
            let time = Double(i) / 10
            let verdict = delivery.feed(box(presses, time), inFront: time < inFrontFor, at: 50 + time)
            if verdict == .press { presses += 1 }
            if verdict == .sent || verdict == .refused { return (verdict, presses) }
        }
        return (.wait, presses)
    }

    @Test func oneReturnIsEnoughIfTheBoxEmpties() {
        #expect(run("Hello") { presses, _ in presses == 0 ? "Hello" : "\n" } == (.sent, 1))
    }

    @Test func pressesAgainWhileTheAppIgnoresIt() {
        #expect(run("Hello") { presses, _ in presses < 3 ? "Hello" : "" } == (.sent, 3))
    }

    @Test func givesUpAndSaysSoIfNothingHelps() {
        #expect(run("Hello") { _, _ in "Hello" } == (.refused, Delivery.mostPresses))
    }

    @Test func waitsForALateCorrectionBeforePressingAgain() {
        let end = run("Hello their") { presses, time in presses > 1 ? "" : time < 0.6 ? "Hello their" : "Hello there" }
        #expect(end == (.sent, 2))
    }

    @Test func stopsIfReturnOnlyStartsANewLine() {
        #expect(run("Hello") { presses, _ in presses == 0 ? "Hello" : "Hello\n" } == (.refused, 1))
    }

    @Test func neverPressesAgainOnceAnotherAppIsInFront() {
        #expect(run("Hello", inFrontFor: 0.5) { _, _ in "Hello" } == (.refused, 1))
    }

    @Test func aBoxThatIsGoneMeansItWasSent() {
        #expect(run("Hello") { presses, _ in presses == 0 ? "Hello" : nil } == (.sent, 1))
    }
}
