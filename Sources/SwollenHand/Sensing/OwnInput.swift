import CoreGraphics

/// Slaps only try things out while one of the app's windows is in front. Once the user has moved on to
/// another app they work for real, even with the window still open, except halfway through a calibration.
func onlyTrying(windowOpen: Bool, inFront: Bool, calibrating: Bool) -> Bool { windowOpen && (inFront || calibrating) }

/// Typing and clicking shake the machine too: a jolt that comes with a key or button press is not a slap.
func isOwnInput(secondsSinceInput: Double) -> Bool { secondsSinceInput < 0.35 }

/// Since the last key or mouse button, in any app.
func secondsSinceInput() -> Double {
    let kinds: [CGEventType] = [.keyDown, .flagsChanged, .leftMouseDown, .rightMouseDown, .leftMouseUp]
    return kinds.map { CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: $0) }.min() ?? 99
}
