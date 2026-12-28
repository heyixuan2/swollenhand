import SwiftUI

/// SwiftUI's `@State`. By its own name it is a macro since the SDK of macOS 27, and that macro comes only with Xcode;
/// by this one the app also builds with the much smaller Command Line Tools.
typealias Kept<Value> = SwiftUI.State<Value>
