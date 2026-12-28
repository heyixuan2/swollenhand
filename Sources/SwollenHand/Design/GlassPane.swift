import SwiftUI

extension View {
    /// Light running around a polished edge: bright at the top left, almost gone, then a soft return.
    func litEdge(_ shape: some InsettableShape, width: Double = 1.4) -> some View {
        modifier(LitEdge(shape: shape, width: width))
    }

    /// Fills the window with one pane of Liquid Glass, or a frosted material before macOS 26.
    func glassWindow() -> some View {
        frame(width: 540, height: 470)
            .foregroundStyle(Color.ink)
            .tint(Color.brand)
            .background { GlassPane(radius: 26).ignoresSafeArea() }
    }

    /// Glass lying on the pane of a panel, which gives way a little when pressed.
    @ViewBuilder func glassTile(radius: Double) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        if #available(macOS 26, *) {
            clipShape(shape)
                .background {
                    shape.fill(Color.ground.opacity(0.12))
                        .glassEffect(.regular.tint(.ground.opacity(0.1)).interactive(), in: shape)
                }
                .litEdge(shape, width: 1)
        } else {
            clipShape(shape).background(Color.chip, in: shape).litEdge(shape, width: 0.5)
        }
    }
}

/// See `litEdge`.
private struct LitEdge<S: InsettableShape>: ViewModifier {
    var shape: S, width: Double
    @Environment(\.colorScheme) private var scheme

    func body(content: Content) -> some View {
        let dark = scheme == .dark
        let light = LinearGradient(
            stops: [
                .init(color: .white.opacity(dark ? 0.6 : 1), location: 0),
                .init(color: .white.opacity(dark ? 0.08 : 0.2), location: 0.46),
                .init(color: .white.opacity(dark ? 0.25 : 0.55), location: 1),
            ],
            startPoint: .topLeading, endPoint: .bottomTrailing)
        content.overlay { shape.strokeBorder(light, lineWidth: width).allowsHitTesting(false) }
    }
}

/// The pane everything lies on.
struct GlassPane: View {
    var radius: Double
    @Environment(\.controlActiveState) private var windowState

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        if #available(macOS 26, *) {
            // Behind other windows macOS thins the glass out, and text on it would be lost.
            shape.fill(Color.ground.opacity(windowState == .inactive ? 0.68 : 0.3))
                .glassEffect(.regular.tint(.ground.opacity(0.35)), in: shape)
                .litEdge(shape)
        } else {
            shape.fill(.regularMaterial)
        }
    }
}
