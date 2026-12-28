import Foundation
import Testing

@testable import SwollenHand

@Suite struct MicrophoneTests {
    private let place = URL(filePath: "/Applications/ChatGPT.app")

    private func used(_ bundle: String, _ path: String = "") -> Bool {
        Microphone.isUsed(by: "com.openai.codex", among: [.init(bundle: bundle, path: path)], at: place)
    }

    @Test func anAppRecordsItselfOrThroughItsHelpers() {
        #expect(used("com.openai.codex") && used("com.openai.codex.helper"))
        #expect(used("", "/Applications/ChatGPT.app/Contents/Resources/recorder"))
    }

    @Test func otherAppsRecordingDoNotEndADictation() {
        #expect(!used("com.apple.CoreSpeech") && !used("us.zoom.xos") && !used("com.openai.codexother"))
        #expect(!used("", "/Applications/ChatGPT.app.old/recorder"))
        #expect(!Microphone.isUsed(by: "com.openai.codex", among: [], at: place))
    }

    @Test func theListOfThisMacCanBeRead() {
        #expect(!Microphone.isUsed(by: "local.no.such.app"))
    }
}
