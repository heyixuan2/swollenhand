/// A set of sounds to choose from.
enum SoundSet: String, CaseIterable, Identifiable {
    case touch, open, night, quick, far, custom, off

    static let builtIn: [SoundSet] = [.touch, .open, .night, .quick, .far]
    var id: String { rawValue }

    var name: String {
        switch self {
        case .touch: say("Light touch")
        case .open: say("Open air")
        case .night: say("Night")
        case .quick: say("Quick two")
        case .far: say("Far away")
        case .custom: say("Custom")
        case .off: say("Off")
        }
    }
}
