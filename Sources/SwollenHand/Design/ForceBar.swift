import SwiftUI

/// The bar in the panel, with the force written on it.
struct ForceBar: View {
    @Binding var line: Double
    var onRelease: () -> Void
    private let size = CGSize(width: PanelView.width, height: 84)

    var body: some View {
        RedBar(line: $line, size: size, onRelease: onRelease) { _ in labels }
    }

    private var labels: some View {
        let filled = RedBar<EmptyView>.filled(line, of: size.width)
        // Beside the red once there is no room left on it.
        let left = filled < 134 ? filled + 14 : 18
        return ZStack(alignment: .topLeading) {
            VStack(alignment: .leading, spacing: 1) {
                Text(say("A slap is at least")).font(.system(size: 12, weight: .medium))
                Text(force(line)).font(.system(size: 28, weight: .bold, design: .rounded)).monospacedDigit()
            }
            .frame(height: size.height)
            .padding(.leading, left)
            Text(say("Harder")).font(.system(size: 11, weight: .medium))
                .opacity(filled > size.width - 80 ? 0 : 1)  // the handle has got there
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .trailing)
                .padding(.trailing, 18)
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
    }
}
