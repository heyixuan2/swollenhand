/// Decides when dictated words have reached the text box. Sent too early, a message would be cut short, so any doubt
/// means it is not sent at all.
struct Arrival {
    enum Verdict { case wait, send, giveUp }

    static let patience = 20.0
    /// How long the box must rest. Words that were there before the microphone stopped may still be corrected.
    static let rest = (afterNewWords: 0.8, otherwise: 1.5)

    /// What the box held when dictation began, or nil if that was not seen.
    let before: String?
    private var began: Double?
    private var last: String?
    private var since = 0.0
    private var moved = false

    init(before: String?) { self.before = before }

    mutating func feed(_ text: String?, recording: Bool, at time: Double) -> Verdict {
        let start = began ?? time
        began = start
        if time - start > Self.patience { return .giveUp }
        guard let text, !recording else {
            since = time
            return .wait
        }
        if text != last {
            moved = moved || last != nil
            (last, since) = (text, time)
        }
        guard !text.allSatisfy(\.isWhitespace), before.map({ $0 != text }) ?? moved else { return .wait }
        return time - since >= (moved ? Self.rest.afterNewWords : Self.rest.otherwise) ? .send : .wait
    }
}
