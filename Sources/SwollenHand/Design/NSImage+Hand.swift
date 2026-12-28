import AppKit

// The mark a slap leaves. Artwork/make_assets.py makes every size of it from one picture.

extension NSImage {
    /// The hand in one color, which macOS picks to suit the menu bar.
    static let menuHand: NSImage = {
        let image = picture("MenuHand")
        image.isTemplate = true
        image.accessibilityDescription = "Swollen Hand"
        return image
    }()

    static let hand = picture("Hand")

    /// From Resources, which Scripts/build.sh copies into the app.
    private static func picture(_ name: String) -> NSImage {
        NSImage(named: name) ?? NSImage(size: NSSize(width: 18, height: 18))
    }
}
