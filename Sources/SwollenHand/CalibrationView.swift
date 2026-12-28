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
                case .confirm: ConfirmView(model: model)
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
