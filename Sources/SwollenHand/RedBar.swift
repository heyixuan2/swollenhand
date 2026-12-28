import SwiftUI

/// A bar of glass: its red end is dragged to say how hard a slap has to be.
struct RedBar<Marks: View>: View {
    @Binding var line: Double
    var size: CGSize, radius = 28.0
    var onRelease: () -> Void = {}
    /// What lies on the bar, told whether it is drawn for the red part, where it has to be white.
    @ViewBuilder var marks: (_ onRed: Bool) -> Marks
    @State private var grabbed: Double?  // where the red ended when the drag began, 0...1

    /// How far the red goes. Its handle always stays in reach.
    static func filled(_ line: Double, of width: Double) -> Double { max(width * ForceScale.position(line), 22) }

    /// Follows the pointer from where the red ends, so that a stray click changes nothing.
    static func dragged(from position: Double, by distance: Double, of width: Double) -> Double {
        ForceScale.value(at: position + distance / width)
    }

    var body: some View {
        let filled = Self.filled(line, of: size.width)
        ZStack(alignment: .leading) {
            Color.clear
            Rectangle()
                .fill(LinearGradient(colors: [.slapDeep, .slapBright], startPoint: .leading, endPoint: .trailing))
                .overlay(alignment: .trailing) {
                    Capsule().fill(.white).frame(width: 5, height: 36).padding(.trailing, 8)
                }
                .frame(width: filled)
            marks(false).foregroundStyle(Color.ink)
                .mask(alignment: .trailing) { Rectangle().frame(width: size.width - filled) }
            marks(true).foregroundStyle(.white).mask(alignment: .leading) { Rectangle().frame(width: filled) }
        }
        .frame(width: size.width, height: size.height)
        .glassTile(radius: radius)
        .contentShape(Rectangle())
        .gesture(drag)
        .accessibilityElement()
        .accessibilityLabel(say("A slap is at least"))
        .accessibilityValue(force(line))
        .accessibilityAdjustableAction {
            line = ForceScale.value(at: ForceScale.position(line) + ($0 == .increment ? 0.03 : -0.03))
            onRelease()
        }
    }

    private var drag: some Gesture {
        DragGesture(minimumDistance: 1)
            .onChanged {
                let start = grabbed ?? ForceScale.position(line)
                grabbed = start
                line = Self.dragged(from: start, by: $0.translation.width, of: size.width)
            }
            .onEnded { _ in
                grabbed = nil
                onRelease()
            }
    }
}
