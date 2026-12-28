import SwiftUI

struct CalibrationView: View {
    @ObservedObject var model: Calibration

    var body: some View {
        VStack(spacing: 0) {
            Group {
                switch model.step {
                case .intro: intro
                case .typing: typing
                case .slapping: slapping
                case .adjust: AdjustView(model: model)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            Text(model.hint).font(.callout).foregroundStyle(Color.warning).frame(height: 20)
        }
        .padding(28)
        .glassWindow()
    }

    private var intro: some View {
        VStack(spacing: 20) {
            Hand()
            PageTitle(
                say("How hard do you slap?"),
                say("Every hand and every desk is different. This takes 20 seconds."),
                say("Type hard for 10 seconds, then slap the desk 5 times."))
            TextField(say("Where is this? Kitchen table?"), text: $model.name)
                .textFieldStyle(.plain).multilineTextAlignment(.center)
                .padding(.vertical, 8).frame(width: 260)
                .background(Color.chip, in: .capsule)
            Button(say("Start")) { model.startTyping() }.buttonStyle(.mainPill).keyboardShortcut(.defaultAction)
        }
    }

    private var typing: some View {
        VStack(spacing: 24) {
            KeyboardPicture(progress: model.progress, presses: model.keys)
            PageTitle(
                say("Type hard"),
                model.keys == 0
                    ? say("Any keys, for 10 seconds. The first one starts the clock.")
                    : say("Keep going, %lld s left", secondsLeft)
            )
            .monospacedDigit()
            Text(say("Keys: %lld, hardest: %@. Which keys they are is not recorded.", model.keys, force(model.typing)))
                .font(.callout).foregroundStyle(Color.inkMuted).monospacedDigit()
        }
    }

    private var secondsLeft: Int { Int((Calibration.typingTime * (1 - model.progress)).rounded(.up)) }

    private var slapping: some View {
        let done = model.slaps.count
        let needed = Calibration.slapsNeeded
        return VStack(spacing: 24) {
            Hand(redness: Double(done) / Double(needed), beat: done)
            PageTitle(
                say("Slap the desk 5 times"), say("One at a time, as hard as feels natural."),
                say("The desk, not the computer."))
            HStack(spacing: 12) {
                ForEach(0..<needed, id: \.self) { i in
                    Circle().fill(i < done ? Color.slap : Color.chip).frame(width: 14, height: 14)
                }
            }
            .accessibilityElement().accessibilityLabel(say("%lld of %lld slaps", done, needed))
        }
    }
}

struct PageTitle: View {
    var title: String, detail: String

    init(_ title: String, _ lines: String...) { (self.title, detail) = (title, lines.joined(separator: "\n")) }

    var body: some View {
        VStack(spacing: 8) {
            Text(title).font(.system(size: 26, weight: .bold))
            Text(detail).foregroundStyle(Color.inkMuted).multilineTextAlignment(.center)
        }
    }
}

/// The slider page: how hard counts as a slap.
private struct AdjustView: View {
    @ObservedObject var model: Calibration

    var body: some View {
        VStack(spacing: 18) {
            PageTitle(
                say("How hard is a slap?"),
                model.slaps.isEmpty
                    ? say("Drag the red line, then slap to try it.")
                    : say("Recommended: %@. Drag the red line if that feels wrong.", force(model.recommended)))
            ForceSlider(line: $model.line, typing: model.typing, slaps: model.slaps, lastTry: model.lastTry)
            VStack(spacing: 6) {
                if !model.slaps.isEmpty {
                    Text(say("Of your %lld calibration slaps, %lld would count.", model.slaps.count, model.caught))
                        .foregroundStyle(model.caught == model.slaps.count ? Color.inkMuted : Color.warning)
                }
                if model.line <= model.typing {
                    Text(say("The line is below your hardest key, so typing may set it off."))
                        .foregroundStyle(Color.warning)
                }
                lastTry.monospacedDigit().font(.headline)
            }
            buttons
        }
    }

    private var lastTry: Text {
        switch model.lastTry {
        case .slap(let g)? where g >= model.line:
            Text(say("✓ That was %@. It counts.", force(g))).foregroundStyle(Color.good)
        case .slap(let g)?:
            Text(say("✗ That was %@. Too light to count.", force(g))).foregroundStyle(Color.inkMuted)
        case .key(let g)? where g >= model.line:
            Text(say("That key was %@, past the line. Move it to the right.", force(g))).foregroundStyle(Color.warning)
        case .key(let g)?:
            Text(say("That key was %@. It does not count.", force(g))).foregroundStyle(Color.inkMuted)
        case nil:
            Text(say("Slap, or type a little. Nothing opens while you try.")).foregroundStyle(Color.inkMuted)
        }
    }

    private var buttons: some View {
        HStack {
            Button(say("Calibrate again")) { model.begin(suggestedName: model.name) }.buttonStyle(.pill)
            if !model.slaps.isEmpty {
                Button(say("Use recommended")) { model.line = model.recommended }.buttonStyle(.pill)
                    .disabled(abs(model.line - model.recommended) < 0.001)
            }
            Spacer()
            Button(say("Done")) { model.finish() }.buttonStyle(.mainPill).keyboardShortcut(.defaultAction)
        }
    }
}
