import Foundation
import Testing

@testable import SwollenHand

@Suite struct LanguageTests {
    private static let root = URL(filePath: #filePath).deletingLastPathComponent().appending(path: "../..")
        .standardizedFileURL
    private static let chinese = root.appending(path: "Resources/zh-Hans.lproj")

    private func translations() throws -> [String: String] {
        let file = try Data(contentsOf: Self.chinese.appending(path: "Localizable.strings"))
        return try #require(try PropertyListSerialization.propertyList(from: file, format: nil) as? [String: String])
    }

    private func source() throws -> String {
        let folder = Self.root.appending(path: "Sources/SwollenHand")
        let files = try FileManager.default.subpathsOfDirectory(atPath: folder.path).filter { $0.hasSuffix(".swift") }
        return try files.map { try String(contentsOf: folder.appending(path: $0), encoding: .utf8) }
            .joined(separator: "\n")
    }

    @Test func everyTextIsTranslatedAndNoTranslationIsLeftOver() throws {
        let used = try source().matches(of: #/\bsay\(\s*"([^"]*)"/#).map { String($0.output.1) }
        #expect(used.count > 60)
        #expect(Set(used) == Set(try translations().keys))
    }

    /// `say(` with anything but a plain text would slip through the test above.
    @Test func textsAreWrittenOutWhereTheyAreUsed() throws {
        let calls = try source().matches(of: #/\bsay\(\s*[^"\s]/#)
        #expect(calls.count == 1)  // its own definition
    }

    @Test func noTextIsWrittenInChineseInTheCode() throws {
        let literals = try source().matches(of: #/"[^"\n]*\p{Han}[^"\n]*"/#).map { String($0.output) }
        #expect(literals == ["\"中文\""])
    }

    @Test func theSameValuesGoIntoBothLanguages() throws {
        for (english, chinese) in try translations() {
            let values = [english, chinese].map { $0.matches(of: #/%(?:lld|@|\.2f)/#).map { String($0.output) } }
            #expect(values[0] == values[1], "\(english)")
        }
    }

    @Test func aTextIsLookedUpAndFilledIn() throws {
        let words = try #require(Bundle(url: Self.chinese))
        #expect(Language.translate("%lld today", [12], with: words) == "今天 12 下")
        #expect(
            Language.translate("Felt %@, but %@ is not running.", ["0.62 g", "Skydive"], with: words)
                == "刚才拍了 0.62 g，但 Skydive 没在运行")
        #expect(Language.translate("%lld today", [12], with: nil) == "12 today")
    }

    @Test func macOSDecidesUntilALanguageIsPicked() throws {
        #expect(Language.first(of: ["en-US", "zh-Hans-US"]) == .english)
        #expect(Language.first(of: ["fr-FR", "zh-Hant-TW", "en-US"]) == .chinese)
        #expect(Language.first(of: ["fr-FR"]) == .english)
        try withScratchDefaults { defaults in
            let before = Language.current
            defer { Language.choose(before, defaults) }
            let model = PanelModel(defaults)
            model.language = .chinese
            #expect(Language.current == .chinese)
            #expect(defaults.stringArray(forKey: "AppleLanguages") == ["zh-Hans"])
        }
    }
}
