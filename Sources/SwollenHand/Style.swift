import SwiftUI

// Clear glass, near-black ink, one blue for what can be pressed, one red for slaps. What is read is
// painted on the glass, never seen through it.

extension Color {
    private static func adaptive(light: NSColor, dark: NSColor) -> Color {
        Color(nsColor: NSColor(name: nil) { $0.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua ? dark : light })
    }

    /// Pure greys only: over a dark desktop, glass turns the faintest warmth into khaki.
    static let ground = adaptive(light: NSColor(white: 1, alpha: 1), dark: NSColor(white: 0.06, alpha: 1))
    static let ink = adaptive(
        light: NSColor(red: 0.082, green: 0.082, blue: 0.102, alpha: 1),
        dark: NSColor(white: 0.95, alpha: 1))
    static let inkMuted = adaptive(light: NSColor(white: 0.25, alpha: 1), dark: NSColor(white: 0.83, alpha: 1))
    static let brand = Color(red: 0.122, green: 0.373, blue: 0.878)
    static let slap = adaptive(
        light: NSColor(red: 0.84, green: 0.20, blue: 0.18, alpha: 1),
        dark: NSColor(red: 1.0, green: 0.42, blue: 0.37, alpha: 1))
    /// The two ends of the slap mark's red, the same by day and by night.
    static let slapBright = Color(red: 0.93, green: 0.16, blue: 0.10)
    static let slapDeep = Color(red: 0.71, green: 0.04, blue: 0.03)
    static let good = adaptive(
        light: NSColor(red: 0.10, green: 0.50, blue: 0.27, alpha: 1),
        dark: NSColor(red: 0.42, green: 0.83, blue: 0.55, alpha: 1))
    static let warning = adaptive(
        light: NSColor(red: 0.70, green: 0.36, blue: 0.02, alpha: 1),
        dark: NSColor(red: 1.0, green: 0.70, blue: 0.33, alpha: 1))
    /// The fill under something small that sits on the glass.
    static let chip = Color.primary.opacity(0.08)
}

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

/// The one button a page is for is blue; the others are quiet.
struct PillButton: ButtonStyle {
    var prominent = false, large = false
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.medium))
            .foregroundStyle(prominent ? Color.white : Color.ink)
            .padding(.horizontal, 18)
            .frame(minWidth: 72, maxWidth: large ? .infinity : nil, minHeight: large ? 46 : 34)
            .background(prominent ? Color.brand : Color.chip, in: .capsule)
            .litEdge(Capsule(), width: prominent ? 1 : 0.5)
            .opacity(isEnabled ? (configuration.isPressed ? 0.7 : 1) : 0.4)
    }
}

extension ButtonStyle where Self == PillButton {
    static var mainPill: PillButton { PillButton(prominent: true) }
    static var largePill: PillButton { PillButton(large: true) }
    static var largeMainPill: PillButton { PillButton(prominent: true, large: true) }
}
