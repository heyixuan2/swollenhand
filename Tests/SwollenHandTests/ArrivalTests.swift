import Testing

@testable import SwollenHand

struct ArrivalTests {
    /// Looks ten times a second. Returns when it was sent, or nil if it never was.
    private func sentAt(
        before: String?, writesWhileListening: Bool = false, recordingUntil: Double = 0, _ box: (Double) -> String?
    ) -> Double? {
        var arrival = Arrival(before: before, writesWhileListening: writesWhileListening)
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

    /// Claude's box could not be read when dictation began, and all 66 characters were there when it ended.
    @Test func sendsWhatAnAppWroteWhileItListenedEvenIfTheStartWasNotSeen() throws {
        let sent = try #require(sentAt(before: nil, writesWhileListening: true, recordingUntil: 0.2) { _ in "Hello" })
        #expect(sent > 0.7 && sent < 1)
        #expect(sentAt(before: "A draft", writesWhileListening: true) { _ in "A draft" } == nil)
        #expect(sentAt(before: nil, writesWhileListening: true) { _ in "\n" } == nil)
    }

    /// Measured in Claude: the microphone stopped 0.1 s after the slap, and the last word changed 0.21 s later.
    @Test func sendsSoonAfterTheLastCorrectionInClaude() throws {
        let box = { (time: Double) in time < 0.3 ? "Hello their" : "Hello there" }
        let sent = try #require(sentAt(before: "", writesWhileListening: true, recordingUntil: 0.1, box))
        #expect(sent > 0.5 && sent < 0.8)
    }

    /// Otherwise the next slap would be taken for a change of mind instead of a new start.
    @Test func isOverSoonIfNothingWasSaid() {
        var arrival = Arrival(before: "", writesWhileListening: true)
        #expect(arrival.feed("", recording: true, at: 0) == .wait)
        #expect(arrival.feed("", recording: false, at: 9) == .wait)
        #expect(arrival.feed("", recording: false, at: 12.9) == .wait)
        #expect(arrival.feed("", recording: false, at: 13.1) == .giveUp)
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
