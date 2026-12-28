import AppKit

/// Presses ↩ once the dictated words are in the text box.
final class Sender {
    private var began: (app: pid_t, text: String?)?
    private var timer: Timer?

    var isWaiting: Bool { timer != nil }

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

    /// `done` is told whether it was sent.
    func send(in app: NSRunningApplication, listener: String, done: @escaping (Bool) -> Void) {
        let pid = app.processIdentifier
        let box = TextBox(of: pid)
        var arrival = Arrival(before: began?.app == pid ? began?.text : nil)
        began = nil
        cancel()
        timer = .scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            let inFront = NSWorkspace.shared.frontmostApplication?.processIdentifier == pid
            let now = ProcessInfo.processInfo.systemUptime
            let verdict = arrival.feed(box.text, recording: Microphone.isUsed(by: listener), at: now)
            if inFront, verdict == .wait { return }
            self?.cancel()
            guard inFront, verdict == .send else { return done(false) }
            for e in Shortcut(key: 36, flags: [], name: "↩").events { e.postToPid(pid) }
            done(true)
        }
    }

    func cancel() {
        timer?.invalidate()
        timer = nil
    }
}
