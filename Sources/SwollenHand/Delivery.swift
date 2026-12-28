/// Makes sure ↩ was taken. Claude ignores it while it is still finishing a dictation, so it may take more than one.
struct Delivery {
    enum Verdict { case press, wait, sent, refused }

    static let gap = 1.0
    static let mostPresses = 5

    private var text: String
    private var presses = 0
    private var since = 0.0

    /// `text`: what the box held right before the first ↩.
    init(of text: String) { self.text = text }

    /// The box is empty once the message is gone, or cannot be read because the app shows something else.
    mutating func feed(_ now: String?, inFront: Bool, at time: Double) -> Verdict {
        guard presses > 0 else { return press(at: time) }
        if now?.isBlank == true { return .sent }
        if let now, now != text {
            // ↩ only started a new line here, and more of them would not help.
            if now.filter({ !$0.isNewline }) == text.filter({ !$0.isNewline }) { return .refused }
            (text, since) = (now, time)  // the last words were still being corrected
        }
        guard time - since >= Self.gap else { return .wait }
        guard now != nil else { return .sent }
        return inFront && presses < Self.mostPresses ? press(at: time) : .refused
    }

    private mutating func press(at time: Double) -> Verdict {
        presses += 1
        since = time
        return .press
    }
}
