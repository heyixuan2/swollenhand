import SwiftUI

/// Type hard, slap the desk, get a recommended force, then fine-tune it with a slider.
final class Calibration: ObservableObject {
    enum Step { case intro, typing, slapping, adjust }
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
    @Published var line = 0.2 { didSet { if step == .adjust { meter.threshold = min(line, typing * 1.2) * 0.9 } } }
    @Published var lastTry: Try?

    var onFinish: (Place) -> Void = { _ in }
    var ownInput: () -> Bool = { isOwnInput(secondsSinceInput: secondsSinceInput()) }
    var recommended: Double { Place.recommend(slaps) }
    var caught: Int { slaps.filter { $0 >= line }.count }

    private var meter = SlapMeter()
    private var now = 0.0
    private var stepBegan = 0.0
    private var firstKey: Double?
    private var lastKey = -Double.infinity
    /// The last 0.1 s: a key shakes the Mac just before it registers.
    private var recent: [(time: Double, jolt: Double)] = []

    /// A fresh calibration.
    func begin(suggestedName: String) {
        (name, hint, slaps, typing, lastTry) = (suggestedName, "", [], 0, nil)
        step = .intro
    }

    /// Only the slider, for a place that has been calibrated before.
    func adjust(_ p: Place) {
        (name, hint, slaps, typing, lastTry) = (p.name, "", p.slaps, p.typing, nil)
        step = .adjust
        line = p.line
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
        onFinish(Place(name: clean.isEmpty ? "我的桌子" : clean, typing: typing, slaps: slaps, line: line))
    }

    /// Counts key presses only; which keys they were is never looked at.
    func keyPressed() {
        if step == .adjust {
            lastKey = now
            show(key: recent.map(\.jolt).max() ?? 0)
        }
        guard step == .typing else { return }
        if firstKey == nil { firstKey = now }
        keys += 1
    }

    private func show(key force: Double) {
        lastTry = .key(force)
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
        case .adjust: feedAdjust(r.jolt, r.slap)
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
            hint = "刚才敲得太少了，再来一次，一直敲满 10 秒"
        } else {
            startSlapping()
        }
    }

    private func feedSlapping(_ slap: Double?) {
        if let slap, now - stepBegan > 1, !ownInput() {
            slaps.append(slap)
            (hint, stepBegan) = ("", now - 1)
            if slaps.count == Self.slapsNeeded {
                step = .adjust
                line = recommended
            }
        } else if hint.isEmpty, now - stepBegan > 9 {
            hint = "没感觉到？离电脑近一点，或者稍微重一点"
        }
    }

    private func feedAdjust(_ jolt: Double, _ slap: Double?) {
        if now - lastKey < 0.12 {
            if case .key(let shown)? = lastTry, jolt > shown { show(key: jolt) }
        } else if let slap, !ownInput() {
            lastTry = .slap(slap)
        }
    }
}

func force(_ g: Double) -> String { String(format: "%.2f g", g) }
