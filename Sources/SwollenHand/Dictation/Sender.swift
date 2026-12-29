import AppKit

/// Presses ↩ once the dictated words are in the text box, and sees to it that they really go.
final class Sender {
    enum Outcome { case sent, nothingSaid, leftInBox, returnIgnored }

    /// Nothing has been pressed yet, so there is still time to change one's mind.
    private(set) var isWaiting = false
    private var began: (app: pid_t, text: String?)?
    private var timer: Timer?

    /// Remembers what was in the box before a word was said.
    func dictationBegan(in app: NSRunningApplication) {
        let pid = app.processIdentifier
        began = (pid, nil)
        look(TextBox(of: pid), triesLeft: 8)
    }

    /// The box may take a moment to answer the first time.
    private func look(_ box: TextBox, triesLeft: Int) {
        if let text = box.text {
            began?.text = text
        } else if triesLeft > 0 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { self.look(box, triesLeft: triesLeft - 1) }
        }
    }

    /// Waits for the words, then sends them.
    func send(_ action: Action, in app: NSRunningApplication, listener: String, done: @escaping (Outcome) -> Void) {
        let pid = app.processIdentifier
        let box = TextBox(of: pid)
        let before = began?.app == pid ? began?.text : nil
        var arrival = Arrival(before: before, writesWhileListening: action.writesWhileListening)
        began = nil
        repeatedly { [weak self] now in
            let text = box.text
            let inFront = Self.isInFront(pid)
            let verdict = arrival.feed(text, recording: Microphone.isUsed(by: listener), at: now)
            if inFront, verdict == .wait { return }
            self?.cancel()
            guard let text, !text.isBlank, text != before else { return done(text == nil ? .leftInBox : .nothingSaid) }
            guard inFront, verdict == .send else { return done(.leftInBox) }
            self?.deliver(text, in: box, of: pid, done: done)
        }
        isWaiting = true
    }

    private func deliver(_ text: String, in box: TextBox, of pid: pid_t, done: @escaping (Outcome) -> Void) {
        var delivery = Delivery(of: text)
        repeatedly { [weak self] now in
            switch delivery.feed(box.text, inFront: Self.isInFront(pid), at: now) {
            case .wait: return
            case .press: Self.pressReturn(in: pid)
            case .sent: self?.finish(.sent, done)
            case .refused: self?.finish(.returnIgnored, done)
            }
        }
    }

    /// For an app that ends dictation and sends on ↩ alone. `ignored` is called if it goes on listening.
    func endWithReturn(in app: NSRunningApplication, listener: String, ignored: @escaping () -> Void) {
        let start = ProcessInfo.processInfo.systemUptime
        Self.pressReturn(in: app.processIdentifier)
        repeatedly { [weak self] now in
            let listens = Microphone.isUsed(by: listener)
            if listens, now - start < 1.5 { return }
            self?.cancel()
            if listens { ignored() } else { self?.began = nil }
        }
    }

    func cancel() {
        timer?.invalidate()
        timer = nil
        isWaiting = false
    }

    private func finish(_ outcome: Outcome, _ done: (Outcome) -> Void) {
        cancel()
        done(outcome)
    }

    private func repeatedly(_ look: @escaping (Double) -> Void) {
        cancel()
        timer = .scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
            look(ProcessInfo.processInfo.systemUptime)
        }
    }

    private static func isInFront(_ pid: pid_t) -> Bool {
        NSWorkspace.shared.frontmostApplication?.processIdentifier == pid
    }

    private static func pressReturn(in pid: pid_t) {
        for event in Shortcut(key: KeyCode.returnKey, flags: [], name: "↩").events { event.postToPid(pid) }
    }
}
