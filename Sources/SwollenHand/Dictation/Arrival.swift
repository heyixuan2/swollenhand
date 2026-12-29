/// Decides when dictated words have reached the text box. Sent too early, a message would be cut short, so any doubt
/// means it is not sent at all.
struct Arrival {
    enum Verdict { case wait, send, giveUp }

    /// How long to wait for words, and how long after the microphone stopped if the app writes while it listens.
    static let patience = (atMost: 20.0, writesWhileListening: 4.0)
    /// How long the box must rest. Words that were there before the microphone stopped may still be corrected.
    struct Rest { var afterNewWords: Double, otherwise: Double }
    static let rest = Rest(afterNewWords: 0.8, otherwise: 1.5)
    /// An app that writes while it listens has little left to do: Claude's last correction came within 0.21 s,
    /// and this leaves 0.4 s to spare.
    static let restIfWritesWhileListening = Rest(afterNewWords: 0.4, otherwise: 0.65)

    /// What the box held when dictation began, or nil if that was not seen.
    let before: String?
    /// The app writes while it listens, so words can be trusted even if `before` was not seen.
    let writesWhileListening: Bool
    private var began: Double?
    private var stopped: Double?
    private var last: String?
    private var since = 0.0
    private var moved = false

    init(before: String?, writesWhileListening: Bool = false) {
        self.before = before
        self.writesWhileListening = writesWhileListening
    }

    mutating func feed(_ text: String?, recording: Bool, at time: Double) -> Verdict {
        let start = began ?? time
        began = start
        if !recording, stopped == nil { stopped = time }
        let isOver = writesWhileListening && stopped.map { time - $0 > Self.patience.writesWhileListening } == true
        if isOver || time - start > Self.patience.atMost { return .giveUp }
        guard let text, !recording else {
            since = time
            return .wait
        }
        if text != last {
            moved = moved || last != nil
            (last, since) = (text, time)
        }
        let isNew = before.map { $0 != text } ?? (moved || writesWhileListening)
        guard !text.isBlank, isNew else { return .wait }
        let rest = writesWhileListening ? Self.restIfWritesWhileListening : Self.rest
        return time - since >= (moved ? rest.afterNewWords : rest.otherwise) ? .send : .wait
    }
}

extension String {
    /// Holds nothing one could send.
    var isBlank: Bool { allSatisfy(\.isWhitespace) }
}
