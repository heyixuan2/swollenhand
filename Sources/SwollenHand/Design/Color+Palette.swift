import SwiftUI

// Clear glass, near-black ink, one blue for what can be pressed, one red for slaps. What is read is
// painted on the glass, never seen through it.

extension Color {
    private static func adaptive(light: NSColor, dark: NSColor) -> Color {
        Color(nsColor: NSColor(name: nil) { $0.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua ? dark : light })
    }

    /// Pure grays only: over a dark desktop, glass turns the faintest warmth into khaki.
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
