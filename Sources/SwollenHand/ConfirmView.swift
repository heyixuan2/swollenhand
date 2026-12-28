import SwiftUI

/// The last page of the guide: the force lies between the hardest key and the lightest slap.
/// Confirm it, drag it, or start over.
struct ConfirmView: View {
    @ObservedObject var model: Calibration
    private let size = CGSize(width: 440, height: 112)

    var body: some View {
        VStack(spacing: 0) {
            Text(say("A slap is at least")).font(.system(size: 17, weight: .medium)).foregroundStyle(Color.inkMuted)
            Text(force(model.line)).font(.system(size: 72, weight: .bold, design: .rounded)).monospacedDigit()
            RedBar(line: $model.line, size: size) { icons(onRed: $0) }.padding(.top, 14)
            legend.padding(.top, 16)
            if model.line <= model.typing {
                Text(say("Your typing is as hard as that. Drag the red to the right."))
                    .font(.callout).foregroundStyle(Color.warning).padding(.top, 12)
            }
            Spacer(minLength: 0)
            HStack(spacing: 12) {
                Button(say("Start over")) { model.begin(suggestedName: model.name) }.buttonStyle(.largePill)
                Button(say("Done")) { model.finish() }.buttonStyle(.largeMainPill).keyboardShortcut(.defaultAction)
            }
        }
        .frame(width: size.width)
        .padding(.top, 22)
    }

    private func icons(onRed: Bool) -> some View {
        ZStack {
            Image(systemName: "keyboard").font(.system(size: 23, weight: .medium)).position(at(model.keyShown))
            SmallHand(size: 34).position(at(model.slapShown))
                .foregroundStyle(onRed ? .white : model.slapTried == nil ? Color.ink : Color.slapBright)
        }
        .frame(width: size.width, height: size.height)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: model.lastTry)
    }

    /// Kept clear of the round ends of the bar.
    private func at(_ force: Double) -> CGPoint {
        CGPoint(x: min(max(size.width * ForceScale.position(force), 24), size.width - 24), y: size.height / 2)
    }

    /// Says what the two marks are, and how hard.
    private var legend: some View {
        HStack(spacing: 28) {
            entry(keyLabel, model.keyShown) { Image(systemName: "keyboard") }
            entry(slapLabel, model.slapShown) { SmallHand(size: 18) }
        }
        .font(.system(size: 14))
    }

    private func entry(_ label: String, _ g: Double, @ViewBuilder icon: () -> some View) -> some View {
        HStack(spacing: 6) {
            icon()
            Text(label).foregroundStyle(Color.inkMuted)
            Text(force(g)).fontWeight(.semibold).monospacedDigit()
        }
        .fixedSize()
        .accessibilityElement(children: .combine)
    }

    private var keyLabel: String {
        if case .key? = model.lastTry { say("This key") } else { say("Hardest key") }
    }

    private var slapLabel: String {
        guard let tried = model.slapTried else { return say("Lightest slap") }
        return tried >= model.line ? say("This slap counts") : say("This slap is too light")
    }
}
