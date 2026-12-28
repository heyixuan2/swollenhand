import AppKit
import Testing

@testable import SwollenHand

@Suite struct ActionTests {
    private func typed(_ key: UInt16, _ flags: NSEvent.ModifierFlags, _ text: String) throws -> NSEvent {
        try #require(
            NSEvent.keyEvent(
                with: .keyDown, location: .zero, modifierFlags: flags, timestamp: 0, windowNumber: 0, context: nil,
                characters: text, charactersIgnoringModifiers: text, isARepeat: false, keyCode: key))
    }

    @Test func theCurrentAppGetsItsOwnShortcut() {
        #expect(Action.follow.resolved(frontApp: "com.anthropic.claudefordesktop").label == "Claude dictation (⌘D)")
        #expect(Action.follow.resolved(frontApp: "com.google.antigravity").label == "Antigravity dictation (⌃M)")
        #expect(Action.follow.resolved(frontApp: "com.apple.finder") == .chatGPT)
        #expect(Action.claude.resolved(frontApp: "com.openai.codex") == .claude)
    }

    @Test func theShortcutGoesDownThenUp() throws {
        let presses = try #require(Action.chatGPT.shortcut).events.compactMap { NSEvent(cgEvent: $0) }
        #expect(presses.map(\.type) == [.keyDown, .keyUp])
        for press in presses {
            #expect(press.keyCode == 2)
            #expect(press.modifierFlags.intersection([.command, .shift, .control, .option]) == [.command, .shift])
        }
    }

    @Test func claudesWayOfWritingShortcutsIsUnderstood() {
        let written = Shortcut(accelerator: "Alt+Ctrl+Cmd+A")
        #expect(written?.label == "⌃⌥⌘A" && written?.key == 0)
        #expect(Shortcut(accelerator: "CommandOrControl+Space")?.label == "⌘Space")
        #expect(Shortcut(accelerator: "Cmd+Nope") == nil)
    }

    @Test func aPlainLetterCannotBeRecorded() throws {
        #expect(Shortcut(recorded: try typed(40, [], "k")) == nil)
        #expect(Shortcut(recorded: try typed(40, .option, "k"))?.label == "⌥K")
        #expect(Shortcut(recorded: try typed(96, .function, "\u{F708}"))?.label == "F5")
    }

    /// Up to 0.3 the name was saved as well, in Chinese.
    @Test func anActionSavedByAnOlderVersionIsRead() throws {
        let shortcut = #"{"key":2,"flags":1179648,"name":"D"}"#
        let old = #"{"id":"chatgpt","name":"ChatGPT 听写","app":"com.openai.codex","shortcut":\#(shortcut)}"#
        try withScratchDefaults { defaults in
            defaults.set(Data(old.utf8), forKey: "action")
            #expect(Action.load(defaults) == .chatGPT)
            #expect(Action.load(defaults).name == "ChatGPT dictation")
        }
    }

    @Test func aCustomActionIsRecordedAndSurvivesARestart() throws {
        let settings = ActionSettings()
        var kept = Action.chatGPT
        settings.onChange = { kept = $0 }
        settings.begin(.chatGPT)
        settings.choose("custom")
        #expect(settings.keyDown(try typed(40, [], "k")) && settings.refused)
        #expect(settings.keyDown(try typed(40, [.command, .option], "k")) && !settings.recording)
        settings.set { $0.app = "com.apple.Notes" }
        #expect(kept.label == "Custom (⌥⌘K)" && kept.app == "com.apple.Notes")
        try withScratchDefaults { defaults in
            #expect(Action.load(defaults) == .chatGPT)
            kept.store(defaults)
            #expect(Action.load(defaults) == kept)
        }
    }
}
