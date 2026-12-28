import SwiftUI

/// A slap mark pressed into the glass. The more it slaps, the more swollen it gets.
struct Hand: View {
    var redness = 0.0, beat = 0, size = 150.0
    @Environment(\.accessibilityReduceMotion) private var still
    @State private var hit = false

    var body: some View {
        Image(nsImage: .hand).resizable().scaledToFit()
            // Light catches the lower rim of a dent and leaves the upper one dark.
            .shadow(color: .white.opacity(0.75), radius: 1.5, y: 2)
            .shadow(color: .black.opacity(0.35), radius: 2, y: -1.5)
            .scaleEffect(0.84 + 0.16 * redness)
            .scaleEffect(hit ? 0.88 : 1)
            .brightness(hit ? -0.12 : 0)
            .frame(width: size, height: size)
            .animation(.spring(response: 0.4, dampingFraction: 0.5), value: redness)
            .task(id: beat) {
                guard beat > 0, !still else { return }
                withAnimation(.easeOut(duration: 0.05)) { hit = true }
                try? await Task.sleep(for: .milliseconds(90))
                withAnimation(.spring(response: 0.35, dampingFraction: 0.35)) { hit = false }
            }
            .accessibilityHidden(true)
    }
}

/// The hand as a small mark in the color of the text around it.
struct SmallHand: View {
    var size = 18.0

    var body: some View {
        Image(nsImage: .menuHand).renderingMode(.template).resizable().scaledToFit().frame(width: size, height: size)
    }
}
