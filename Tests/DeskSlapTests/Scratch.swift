import Foundation
import Testing

/// Preferences that exist only while `body` runs.
func withScratchDefaults(_ body: (UserDefaults) throws -> Void) throws {
    let name = "local.deskslap.tests.\(UUID().uuidString)"
    let defaults = try #require(UserDefaults(suiteName: name))
    defer { defaults.removePersistentDomain(forName: name) }
    try body(defaults)
}
