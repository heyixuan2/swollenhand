import SwiftUI

/// A logarithmic scale of force: the user's own typing and range of slaps are marked, the red line is dragged.
struct ForceSlider: View {
    @Binding var line: Double
    var typing: Double, slaps: [Double], lastTry: Calibration.Try?
    static let range = 0.03...3.0

    static func position(_ g: Double) -> Double {
        let g = min(max(g, range.lowerBound), range.upperBound)
        return log(g / range.lowerBound) / log(range.upperBound / range.lowerBound)
    }
    static func value(at position: Double) -> Double {
        range.lowerBound * pow(range.upperBound / range.lowerBound, min(max(position, 0), 1))
    }

    var body: some View {
        VStack(spacing: 6) {
            GeometryReader { box in
                ZStack(alignment: .topLeading) {
                    track(width: box.size.width)
                    marks(width: box.size.width)
                    handle(width: box.size.width)
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { line = Self.value(at: $0.location.x / box.size.width) })
            }
            .frame(height: 90)
            legend
        }
        .accessibilityElement()
        .accessibilityLabel(say("Force that counts"))
        .accessibilityValue(force(line))
        .accessibilityAdjustableAction {
            line = Self.value(at: Self.position(line) + ($0 == .increment ? 0.03 : -0.03))
        }
    }

    @ViewBuilder private func track(width: Double) -> some View {
        let x = width * Self.position(line)
        Capsule().fill(Color.chip).frame(height: 12).offset(y: 44)
        Capsule().fill(Color.slap.opacity(0.35)).frame(width: max(width - x, 12), height: 12)
            .offset(x: min(x, width - 12), y: 44)
    }

    @ViewBuilder private func marks(width: Double) -> some View {
        if typing > 0 {
            Image(systemName: "keyboard").foregroundStyle(Color.inkMuted)
                .position(x: width * Self.position(typing), y: 74)
        }
        if let weakest = slaps.min(), let hardest = slaps.max() {
            let from = width * Self.position(weakest)
            let to = width * Self.position(hardest)
            Capsule().fill(Color.primary.opacity(0.16)).frame(width: to - from + 26, height: 26)
                .position(x: (from + to) / 2, y: 76)
            SmallHand(size: 20).position(x: (from + to) / 2, y: 76)
        }
        switch lastTry {
        case .slap(let g)?: dot(g >= line ? .good : .inkMuted).position(x: width * Self.position(g), y: 50)
        case .key(let g)?: dot(g >= line ? .warning : .brand).position(x: width * Self.position(g), y: 50)
        case nil: EmptyView()
        }
    }

    @ViewBuilder private func handle(width: Double) -> some View {
        let x = width * Self.position(line)
        Text(force(line)).font(.callout.bold()).monospacedDigit().foregroundStyle(Color.slap)
            .position(x: min(max(x, 28), width - 28), y: 10)
        Capsule().fill(Color.slap).frame(width: 8, height: 40).litEdge(Capsule(), width: 1).position(x: x, y: 50)
    }

    private var legend: some View {
        HStack {
            Text(say("← A tap will do"))
            Spacer()
            Label(say("your hardest key"), systemImage: "keyboard")
            HStack(spacing: 4) {
                SmallHand(size: 14)
                Text(say("your slaps"))
            }
            Spacer()
            Text(say("Hit it →"))
        }
        .font(.caption).foregroundStyle(Color.inkMuted)
    }

    private func dot(_ color: Color) -> some View { Circle().fill(color).frame(width: 14, height: 14) }
}
