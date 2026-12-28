import CoreGraphics

/// Typing and clicking shake the Mac too: a jolt that comes with a key or button press is not a slap.
enum OwnInput {
    static var isRecent: Bool { secondsAgo < 0.35 }

    /// Since the last key or mouse button, in any app.
    private static var secondsAgo: Double {
        let kinds: [CGEventType] = [.keyDown, .flagsChanged, .leftMouseDown, .rightMouseDown, .leftMouseUp]
        return kinds.map { CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: $0) }.min() ?? 99
    }
}
