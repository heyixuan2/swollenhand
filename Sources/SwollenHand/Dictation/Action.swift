import Foundation

/// What a slap does.
struct Action: Codable, Equatable, Identifiable {
    var id: String
    var shortcut: Shortcut?
    var app: String?  // brought to the front first; nil presses the shortcut wherever you are
    var owner: String?  // for a system-wide shortcut: must be running, or the keys would land in the app in front

    static let follow = Action(id: "follow")
    static let chatGPT = Action(
        id: "chatgpt", shortcut: .init(key: KeyCode.d, flags: [.command, .shift], name: "D"),
        app: "com.openai.codex")
    static let claude = Action(
        id: "claude", shortcut: .init(key: KeyCode.d, flags: .command, name: "D"),
        app: "com.anthropic.claudefordesktop")
    static let antigravity = Action(
        id: "antigravity", shortcut: .init(key: KeyCode.m, flags: .control, name: "M"),
        app: "com.google.antigravity")
    static let skydive = Action(
        id: "skydive", shortcut: skydiveShortcut(), owner: "com.openai.sky.dive.agent")
    static let custom = Action(id: "custom")

    var name: String {
        switch id {
        case Self.follow.id: say("Dictation in the front app")
        case Self.chatGPT.id: say("%@ dictation", "ChatGPT")
        case Self.claude.id: say("%@ dictation", "Claude")
        case Self.claudeNewChatID: say("Claude dictation, new chat")
        case Self.antigravity.id: say("%@ dictation", "Antigravity")
        case Self.skydive.id: "Skydive"
        default: say("Custom")
        }
    }

    private static let claudeNewChatID = "claude-new"

    /// Claude's own system-wide key for dictating a new chat. It is off until the user sets one there.
    static var claudeNewChat: Action? {
        let file = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(
            "Library/Application Support/Claude/claude_desktop_config.json")
        guard let data = try? Data(contentsOf: file),
            let config = try? JSONDecoder().decode(ClaudeConfig.self, from: data),
            let accelerator = config.preferences?.quickEntryDictationShortcut?.accelerator,
            let shortcut = Shortcut(accelerator: accelerator)
        else { return nil }
        return Action(id: claudeNewChatID, shortcut: shortcut, owner: claude.app)
    }

    /// ⌃Space unless the user changed it in ChatGPT's settings.
    private static func skydiveShortcut() -> Shortcut {
        struct Saved: Decodable { var keyCode: UInt16, key: String, modifiers: UInt }
        let data = UserDefaults(suiteName: "com.openai.Tinysky")?.data(forKey: "skydive.launcherShortcut")
        guard let saved = data.flatMap({ try? JSONDecoder().decode(Saved.self, from: $0) }) else {
            return .init(key: KeyCode.space, flags: .control, name: "Space")
        }
        return .init(
            key: saved.keyCode, flags: .init(rawValue: saved.modifiers),
            name: KeyCode.names[saved.keyCode] ?? saved.key.uppercased())
    }

    static var presets: [Action] {
        [follow, chatGPT, skydive, claude] + [claudeNewChat].compactMap { $0 } + [antigravity]
    }

    /// `follow` becomes the app in front if it is a known one, otherwise ChatGPT.
    func resolved(frontApp: String?) -> Action {
        guard id == Self.follow.id else { return self }
        return [Self.chatGPT, Self.claude, Self.antigravity].first { $0.app == frontApp } ?? .chatGPT
    }

    /// The app that listens. For Skydive that is not the helper which waits for the shortcut.
    var listener: String? { id == Self.skydive.id ? "com.openai.sky.dive" : app ?? owner }

    /// A system-wide shortcut opens a box of its own, which is not known to send with ↩.
    var canSend: Bool { owner == nil }

    /// ChatGPT finishes a dictation and sends it by itself if ↩ is pressed while it listens.
    var returnEndsAndSends: Bool { id == Self.chatGPT.id }

    /// Claude writes while it listens, so what its box holds at the end is what was said.
    var writesWhileListening: Bool { id == Self.claude.id }

    var label: String { shortcut.map { say("%@ (%@)", name, $0.label) } ?? name }

    static func load(_ defaults: UserDefaults = .standard) -> Action {
        defaults.data(forKey: "action").flatMap { try? JSONDecoder().decode(Action.self, from: $0) } ?? .chatGPT
    }
    func store(_ defaults: UserDefaults = .standard) { defaults.set(try? JSONEncoder().encode(self), forKey: "action") }
}

/// The one part of Claude's settings file that is read.
private struct ClaudeConfig: Decodable {
    struct Preferences: Decodable { var quickEntryDictationShortcut: ClaudeShortcut? }
    var preferences: Preferences?
}

/// A shortcut the way Claude writes it down, such as `Alt+Space`.
private struct ClaudeShortcut: Decodable { var accelerator: String? }
