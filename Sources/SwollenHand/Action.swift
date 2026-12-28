import Foundation

/// What a slap does.
struct Action: Codable, Equatable, Identifiable {
    var id: String, name: String
    var shortcut: Shortcut?
    var app: String?  // brought to the front first; nil presses the shortcut wherever you are
    var owner: String?  // for a system-wide shortcut: must be running, or the keys would land in the app in front

    static let follow = Action(id: "follow", name: "当前 App 的听写")
    static let chatGPT = Action(
        id: "chatgpt", name: "ChatGPT 听写", shortcut: .init(key: 2, flags: [.command, .shift], name: "D"),
        app: "com.openai.codex")
    static let claude = Action(
        id: "claude", name: "Claude 听写", shortcut: .init(key: 2, flags: .command, name: "D"),
        app: "com.anthropic.claudefordesktop")
    static let antigravity = Action(
        id: "antigravity", name: "Antigravity 听写", shortcut: .init(key: 46, flags: .control, name: "M"),
        app: "com.google.antigravity")
    static let skydive = Action(
        id: "skydive", name: "Skydive", shortcut: skydiveShortcut(), owner: "com.openai.sky.dive.agent")
    static let custom = Action(id: "custom", name: "自定义")

    /// Claude's own system-wide key for dictating a new chat. It is off until the user sets one there.
    static var claudeNewChat: Action? {
        let file = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(
            "Library/Application Support/Claude/claude_desktop_config.json")
        guard let data = try? Data(contentsOf: file),
            let config = try? JSONDecoder().decode(ClaudeConfig.self, from: data),
            let accelerator = config.preferences?.quickEntryDictationShortcut?.accelerator,
            let shortcut = Shortcut(accelerator: accelerator)
        else { return nil }
        return Action(
            id: "claude-new", name: "Claude 新对话听写", shortcut: shortcut, owner: "com.anthropic.claudefordesktop")
    }

    /// ⌃Space unless the user changed it in ChatGPT's settings.
    private static func skydiveShortcut() -> Shortcut {
        struct Saved: Decodable { var keyCode: UInt16, key: String, modifiers: UInt }
        let data = UserDefaults(suiteName: "com.openai.Tinysky")?.data(forKey: "skydive.launcherShortcut")
        guard let s = data.flatMap({ try? JSONDecoder().decode(Saved.self, from: $0) }) else {
            return .init(key: 49, flags: .control, name: "空格")
        }
        return .init(
            key: s.keyCode, flags: .init(rawValue: s.modifiers), name: Shortcut.names[s.keyCode] ?? s.key.uppercased())
    }

    static var presets: [Action] {
        [follow, chatGPT, skydive, claude] + [claudeNewChat].compactMap { $0 } + [antigravity]
    }

    /// `follow` becomes the app in front if it is a known one, otherwise ChatGPT.
    func resolved(frontApp: String?) -> Action {
        guard id == Self.follow.id else { return self }
        return [Self.chatGPT, Self.claude, Self.antigravity].first { $0.app == frontApp } ?? .chatGPT
    }

    var label: String { shortcut.map { "\(name)（\($0.label)）" } ?? name }

    static func load(_ d: UserDefaults = .standard) -> Action {
        d.data(forKey: "action").flatMap { try? JSONDecoder().decode(Action.self, from: $0) } ?? .chatGPT
    }
    func store(_ d: UserDefaults = .standard) { d.set(try? JSONEncoder().encode(self), forKey: "action") }
}

/// The one part of Claude's settings file that is read.
private struct ClaudeConfig: Decodable {
    struct Preferences: Decodable { var quickEntryDictationShortcut: ClaudeShortcut? }
    var preferences: Preferences?
}

private struct ClaudeShortcut: Decodable { var accelerator: String? }
