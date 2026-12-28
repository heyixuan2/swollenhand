import SwiftUI

/// A small keyboard that turns red as the typing step goes on. With every key pressed one of its keys goes
/// down, but never the one that was typed: that is not looked at.
struct KeyboardPicture: View {
    var progress: Double, presses: Int
    private static let rows = [10, 10, 9]
    private static let count = rows.reduce(0, +)
    @Environment(\.accessibilityReduceMotion) private var still

    var body: some View {
        VStack(spacing: 6) {
            ForEach(Self.rows.indices, id: \.self) { row in
                HStack(spacing: 6) {
                    ForEach(0..<Self.rows[row], id: \.self) { key(Self.rows[..<row].reduce(0, +) + $0) }
                }
            }
            cap(red: progress == 1, down: false).frame(width: 150, height: 22)
        }
        .padding(14)
        .background(Color.chip, in: .rect(cornerRadius: 20, style: .continuous))
        .litEdge(RoundedRectangle(cornerRadius: 20, style: .continuous), width: 1)
        .animation(.spring(response: 0.16, dampingFraction: 0.6), value: presses)
        .accessibilityHidden(true)
    }

    private func key(_ i: Int) -> some View {
        // Steps through the keys so that neighbours do not follow each other.
        let down = !still && presses > 0 && i == presses * 11 % Self.count
        return cap(red: Double(i) < progress * Double(Self.count), down: down).frame(width: 24, height: 22)
    }

    private func cap(red: Bool, down: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: 6, style: .continuous)
        return shape.fill(
            red ? AnyShapeStyle(Color.slapBright) : AnyShapeStyle(Color.primary.opacity(down ? 0.3 : 0.1))
        )
        .litEdge(shape, width: 0.8)
        .scaleEffect(down ? 0.82 : 1)
    }
}
