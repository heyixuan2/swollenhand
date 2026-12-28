import SwiftUI

/// A bar as wide as the panel: the red end is dragged to say how hard a slap has to be.
struct ForceBar: View {
    @Binding var line: Double
    var onRelease: () -> Void
    @State private var grabbed: Double?  // where the red ended when the drag began, 0...1
    static let size = CGSize(width: PanelView.width, height: 84)

    /// Follows the pointer from where the red ends, so that a stray click changes nothing.
    static func dragged(from position: Double, by distance: Double) -> Double {
        ForceSlider.value(at: position + distance / size.width)
    }

    private var filled: Double { max(Self.size.width * ForceSlider.position(line), 22) }

    var body: some View {
        ZStack(alignment: .leading) {
            Color.clear
            Rectangle()
                .fill(LinearGradient(colors: [.slapDeep, .slapBright], startPoint: .leading, endPoint: .trailing))
                .overlay(alignment: .trailing) {
                    Capsule().fill(.white).frame(width: 5, height: 36).padding(.trailing, 8)
                }
                .frame(width: filled)
            labels.foregroundStyle(Color.ink)
            labels.foregroundStyle(.white).mask(alignment: .leading) { Rectangle().frame(width: filled) }
        }
        .frame(width: Self.size.width, height: Self.size.height)
        .glassTile(radius: 28)
        .contentShape(Rectangle())
        .gesture(drag)
        .accessibilityElement()
        .accessibilityLabel(say("A slap is at least"))
        .accessibilityValue(force(line))
        .accessibilityAdjustableAction {
            line = ForceSlider.value(at: ForceSlider.position(line) + ($0 == .increment ? 0.03 : -0.03))
            onRelease()
        }
    }

    private var drag: some Gesture {
        DragGesture(minimumDistance: 1)
            .onChanged {
                let start = grabbed ?? ForceSlider.position(line)
                grabbed = start
                line = Self.dragged(from: start, by: $0.translation.width)
            }
            .onEnded { _ in
                grabbed = nil
                onRelease()
            }
    }

    private var labels: some View {
        // Beside the red once there is no room left on it.
        let left = filled < 134 ? filled + 14 : 18
        return ZStack(alignment: .topLeading) {
            VStack(alignment: .leading, spacing: 1) {
                Text(say("A slap is at least")).font(.system(size: 12, weight: .medium))
                Text(force(line)).font(.system(size: 28, weight: .bold, design: .rounded)).monospacedDigit()
            }
            .frame(height: Self.size.height)
            .padding(.leading, left)
            Text(say("Harder")).font(.system(size: 11, weight: .medium))
                .opacity(filled > Self.size.width - 80 ? 0 : 1)  // the handle has got there
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .trailing)
                .padding(.trailing, 18)
        }
        .frame(width: Self.size.width, height: Self.size.height, alignment: .topLeading)
    }
}
