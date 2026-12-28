import SwiftUI

/// Logos of other apps. They are read from the apps on this Mac, so none of them is part of this project.
enum AppLogo {
    /// Its helper is what listens for the shortcut, but only the app itself has the logo.
    static let skydive = "com.openai.sky.dive"
    private static var found: [String: NSImage] = [:]

    static func image(of id: String) -> Image? {
        if let logo = found[id] { return Image(nsImage: logo) }
        guard let app = location(of: id) else { return nil }
        let logo = NSWorkspace.shared.icon(forFile: app.path)
        logo.size = NSSize(width: 18, height: 18)
        found[id] = logo
        return Image(nsImage: logo)
    }

    private static func location(of id: String) -> URL? {
        let workspace = NSWorkspace.shared
        if let app = workspace.urlForApplication(withBundleIdentifier: id) { return app }
        // Skydive comes inside ChatGPT, which copies it out when it is first used.
        guard id == skydive, let host = Action.chatGPT.app,
            let inside = workspace.urlForApplication(withBundleIdentifier: host)?
                .appendingPathComponent("Contents/Resources/Skydive.app"),
            FileManager.default.fileExists(atPath: inside.path)
        else { return nil }
        return inside
    }
}

extension Action {
    /// The logo of the app it opens, or a symbol where there is no app.
    var logo: Image {
        if let id = id == Self.skydive.id ? AppLogo.skydive : app ?? owner {
            return AppLogo.image(of: id) ?? Image(systemName: "app.dashed")
        }
        return Image(systemName: id == Self.follow.id ? "macwindow" : "keyboard")
    }
}
