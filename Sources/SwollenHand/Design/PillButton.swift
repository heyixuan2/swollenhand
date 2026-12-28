import SwiftUI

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
