import Foundation

/// The languages of the app. The code is in English, and `Resources/<language>.lproj` holds the rest.
enum Language: String {
    case english = "en"
    case chinese = "zh-Hans"

    /// Follows macOS until the user picks one in the panel.
    private(set) static var current = first(of: Locale.preferredLanguages)
    private static var words = current.bundle

    /// The first of the user's macOS languages that the app speaks.
    static func first(of preferred: [String]) -> Language {
        preferred.lazy.compactMap { $0.hasPrefix("zh") ? .chinese : $0.hasPrefix("en") ? .english : nil }.first
            ?? .english
    }

    /// Stored where macOS keeps the language set for a single app, so its own settings show and change the same one.
    static func choose(_ language: Language, _ defaults: UserDefaults = .standard) {
        defaults.set([language.rawValue], forKey: "AppleLanguages")
        current = language
        words = language.bundle
    }

    var other: Language { self == .english ? .chinese : .english }

    /// What it calls itself.
    var name: String { self == .english ? "English" : "中文" }

    private var bundle: Bundle? {
        Bundle.main.url(forResource: rawValue, withExtension: "lproj").flatMap(Bundle.init(url:))
    }

    static func translate(_ english: String, _ values: [CVarArg], with words: Bundle? = words) -> String {
        let text = words?.localizedString(forKey: english, value: english, table: nil) ?? english
        return values.isEmpty ? text : String(format: text, arguments: values)
    }
}

/// Text for the user, in their language: `say("%lld today", 12)`.
func say(_ english: String, _ values: CVarArg...) -> String { Language.translate(english, values) }
