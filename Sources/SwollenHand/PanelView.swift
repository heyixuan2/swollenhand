import SwiftUI

/// All there is to set, on one level, under the menu bar icon.
struct PanelView: View {
    static let width = 334.0
    /// Room for the shadow of the glass, which the window would cut off.
    static let margin = 28.0
    @ObservedObject var model: PanelModel
    @ObservedObject var presser: Presser
    var settings: ActionSettings, sounds: SlapSounds

    var body: some View {
        VStack(spacing: 10) {
            ForceBar(line: $model.line, onRelease: model.keepLine)
            HStack(spacing: 10) {
                StatusTile(model: model)
                TodayTile(stats: model.stats)
            }
            if let problem = model.permissionHint ?? presser.problem {
                Text(problem).font(.system(size: 12)).foregroundStyle(Color.warning)
                    .fixedSize(horizontal: false, vertical: true)
            }
            PanelOptions(model: model, settings: settings, sounds: sounds)
            HStack(spacing: 10) {
                button(Label(say("Recalibrate"), systemImage: "hand.tap")) { model.onCalibrate(model.place.name) }
                button(Label(model.language.other.name, systemImage: "globe")) {
                    model.language = model.language.other
                }
                .frame(width: 98)
                button(Label(say("Quit"), systemImage: "power"), action: model.onQuit).frame(width: 90)
            }
        }
        .id(model.language)  // draws everything again in the new one
        .frame(width: Self.width)
        .padding(12)
        .foregroundStyle(Color.ink)
        .background { GlassPane(radius: 38) }
        .padding(Self.margin)
        .fixedSize()
    }

    private func button(_ label: some View, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            label.font(.system(size: 13, weight: .medium))
                .frame(maxWidth: .infinity).frame(height: 36)
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .glassTile(radius: 18)
    }
}

/// Says whether it is listening, and pauses it when clicked.
private struct StatusTile: View {
    @ObservedObject var model: PanelModel

    var body: some View {
        Button {
            if model.trusted { model.paused.toggle() } else { model.onAskPermission() }
        } label: {
            HStack(spacing: 10) {
                icon
                VStack(alignment: .leading, spacing: 1) {
                    Text(title).font(.system(size: 13, weight: .semibold)).monospacedDigit()
                    Text(detail).font(.system(size: 11)).foregroundStyle(Color.inkMuted)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity).frame(height: 76)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .glassTile(radius: 28)
    }

    private var icon: some View {
        Group {
            if model.trusted {
                SmallHand(size: 21)
            } else {
                Image(systemName: "exclamationmark").font(.system(size: 17, weight: .bold))
            }
        }
        .foregroundStyle(.white)
        .frame(width: 38, height: 38)
        .background(colour, in: .circle)
        .keyframeAnimator(initialValue: 1.0, trigger: model.tries) { icon, scale in
            icon.scaleEffect(scale)
        } keyframes: { _ in
            CubicKeyframe(0.8, duration: 0.06)
            SpringKeyframe(1, duration: 0.4, spring: .bouncy)
        }
    }

    private var colour: Color {
        switch model.status {
        case .noPermission: .warning
        case .paused: .gray
        case .tried, .waiting: .slapBright
        }
    }

    private var title: String {
        switch model.status {
        case .noPermission: say("No access")
        case .paused: say("Paused")
        case .tried(let g): say("Felt %@", force(g))
        case .waiting: say("Listening")
        }
    }

    private var detail: String {
        switch model.status {
        case .noPermission: say("Click to allow")
        case .paused: say("Click to listen")
        case .tried: say("Test slap")
        case .waiting: say("Click to pause")
        }
    }
}

/// Today's slaps and calories next to those of the last seven days.
private struct TodayTile: View {
    var stats: Stats

    var body: some View {
        let today = stats.day()
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 1) {
                Text(say("%lld today", today.slaps)).font(.system(size: 13, weight: .semibold))
                Text(say("%.2f kcal", today.kcal)).font(.system(size: 11)).foregroundStyle(Color.inkMuted)
            }
            .monospacedDigit().fixedSize()
            Spacer(minLength: 0)
            week
        }
        .padding(.horizontal, 14)
        .frame(maxWidth: .infinity).frame(height: 76)
        .glassTile(radius: 28)
        .help(record + "\n" + stats.peanuts())
        .accessibilityElement(children: .combine)
    }

    private var record: String {
        say("Days in a row: %lld. Best day: %lld. In all: %lld.", stats.streak(), stats.best, stats.total)
    }

    private var week: some View {
        let days = stats.week()
        let most = max(days.max() ?? 0, 1)
        return HStack(alignment: .bottom, spacing: 3) {
            ForEach(Array(days.enumerated()), id: \.offset) { i, slaps in
                Capsule().fill(Color.slap.opacity(i == days.count - 1 ? 1 : 0.4))
                    .frame(width: 5, height: max(34 * Double(slaps) / Double(most), 5))
            }
        }
        .frame(height: 34, alignment: .bottom)
        .accessibilityHidden(true)
    }
}
