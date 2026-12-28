import SwiftUI

/// Type hard, slap the desk, then confirm the force in between.
final class Calibration: ObservableObject {
    enum Step { case intro, typing, slapping, confirm }
    enum Try: Equatable {
        case key(Double)
        case slap(Double)
    }
    static let typingTime = 10.0, slapsNeeded = 5, fewestKeys = 20

    @Published var step = Step.intro
    @Published var name = ""
    @Published var hint = ""
    @Published var keys = 0
    @Published var progress = 0.0  // of the typing step, 0...1
    @Published var slaps: [Double] = []
    @Published var typing = 0.0
    @Published var line = 0.2 {
        didSet { if step == .confirm { meter.threshold = Place.trialThreshold(line: line, typing: typing) } }
    }
    @Published var lastTry: Try?

    var onFinish: (Place) -> Void = { _ in }
    var ownInput: () -> Bool = { isOwnInput(secondsSinceInput: secondsSinceInput()) }

    /// How hard the last slap on the last page was; nil shows the lightest of the five.
    var slapTried: Double? { if case .slap(let g)? = lastTry { g } else { nil } }
    var slapShown: Double { slapTried ?? slaps.min() ?? line }
    var keyShown: Double { if case .key(let g)? = lastTry { g } else { typing } }

    private var meter = SlapMeter()
    private var now = 0.0
    private var stepBegan = 0.0
    private var firstKey: Double?
    private var lastKey = -Double.infinity
    private var triedAt = 0.0
    /// The last 0.1 s: a key shakes the Mac just before it registers.
    private var recent: [(time: Double, jolt: Double)] = []

    /// A fresh calibration.
    func begin(suggestedName: String) {
        (name, hint, slaps, typing, lastTry) = (suggestedName, "", [], 0, nil)
        step = .intro
    }

    func startTyping() {
        (keys, progress, typing, firstKey, hint) = (0, 0, 0, nil, "")
        meter = SlapMeter()
        step = .typing
    }

    func startSlapping() {
        (slaps, hint, stepBegan) = ([], "", now)
        // Slaps on every sampled surface were at least 3.8 times as hard as the hardest keystroke.
        meter = SlapMeter(threshold: max(typing * 1.5, 0.03), quietTime: 0.6)
        step = .slapping
    }

    func finish() {
        let clean = name.trimmingCharacters(in: .whitespaces)
        onFinish(Place(name: clean.isEmpty ? say("My desk") : clean, typing: typing, slaps: slaps, line: line))
    }

    /// Counts key presses only; which keys they were is never looked at.
    func keyPressed() {
        if step == .confirm {
            lastKey = now
            show(key: recent.map(\.jolt).max() ?? 0)
        }
        guard step == .typing else { return }
        if firstKey == nil { firstKey = now }
        keys += 1
    }

    private func show(key force: Double) {
        (lastTry, triedAt) = (.key(force), now)
        typing = max(typing, force)
    }

    func feed(_ a: (Double, Double, Double), at time: Double) {
        now = time
        let r = meter.feed(a, at: time)
        recent = recent.filter { time - $0.time < 0.1 } + [(time, r.jolt)]
        switch step {
        case .intro: break
        case .typing: feedTyping(r.jolt)
        case .slapping: feedSlapping(r.slap)
        case .confirm: feedConfirm(r.jolt, r.slap)
        }
    }

    private func feedTyping(_ jolt: Double) {
        guard let first = firstKey else { return }
        typing = max(typing, jolt)
        let p = min((now - first) / Self.typingTime, 1)
        if p - progress > 0.01 || p == 1 { progress = p }
        guard p == 1 else { return }
        if keys < Self.fewestKeys {
            startTyping()
            hint = say("That was too little typing. Once more, for all 10 seconds.")
        } else {
            startSlapping()
        }
    }

    private func feedSlapping(_ slap: Double?) {
        if let slap, now - stepBegan > 1, !ownInput() {
            slaps.append(slap)
            (hint, stepBegan) = ("", now - 1)
            if slaps.count == Self.slapsNeeded {
                step = .confirm
                line = Place.between(typing: typing, slaps: slaps)
            }
        } else if hint.isEmpty, now - stepBegan > 9 {
            hint = say("Felt nothing? Move closer to the Mac, or slap a little harder.")
        }
    }

    private func feedConfirm(_ jolt: Double, _ slap: Double?) {
        if now - lastKey < 0.12 {
            if case .key(let shown)? = lastTry, jolt > shown { show(key: jolt) }
        } else if let slap, !ownInput() {
            (lastTry, triedAt) = (.slap(slap), now)
        } else if lastTry != nil, now - triedAt > 2.5 {
            lastTry = nil
        }
    }
}

func force(_ g: Double) -> String { String(format: "%.2f g", g) }
