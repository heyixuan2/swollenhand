import Testing

@testable import SwollenHand

struct ArrivalTests {
    /// Looks ten times a second. Returns when it was sent, or nil if it never was.
    private func sentAt(before: String?, recordingUntil: Double = 0, _ box: (Double) -> String?) -> Double? {
        var arrival = Arrival(before: before)
        for i in 0..<400 {
            let time = Double(i) / 10
            switch arrival.feed(box(time), recording: time < recordingUntil, at: 100 + time) {
            case .send: return time
            case .giveUp: return nil
            case .wait: continue
            }
        }
        return nil
    }

    @Test func waitsForWordsThatComeAllAtOnce() throws {
        let sent = try #require(sentAt(before: "") { $0 < 3 ? "" : "Hello there" })
        #expect(sent > 3.7 && sent < 4.1)
    }

    @Test func waitsForTheLastCorrectionOfWordsThatStreamIn() throws {
        let sent = try #require(sentAt(before: "") { $0 < 1 ? "Hello their" : "Hello there." })
        #expect(sent > 1.7 && sent < 2.1)
    }

    @Test func sendsWordsThatWereAllThereWhenTheMicrophoneStopped() throws {
        let sent = try #require(sentAt(before: "", recordingUntil: 0.5) { _ in "Hello there" })
        #expect(sent > 1.8 && sent < 2.3)
    }

    @Test func neverSendsADraftWithoutTheNewWords() {
        #expect(sentAt(before: "A draft") { _ in "A draft" } == nil)
        #expect(sentAt(before: nil) { _ in "A draft" } == nil)
    }

    @Test func sendsADraftTogetherWithTheNewWords() throws {
        let sent = try #require(sentAt(before: "A draft") { $0 < 2 ? "A draft" : "A draft and more" })
        #expect(sent > 2.7)
    }

    @Test func neverSendsAnEmptyBoxOrOneItCannotRead() {
        #expect(sentAt(before: nil) { $0 < 1 ? "x" : " \n" } == nil)
        #expect(sentAt(before: "") { _ in nil } == nil)
    }

    @Test func waitsWhileTheMicrophoneIsOn() {
        #expect(sentAt(before: "", recordingUntil: 60) { _ in "Hello" } == nil)
    }
}
