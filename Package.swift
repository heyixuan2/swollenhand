// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "DeskSlap",
    platforms: [.macOS(.v15)],
    targets: [
        .executableTarget(name: "DeskSlap"),
        .testTarget(name: "DeskSlapTests", dependencies: ["DeskSlap"]),
    ],
    swiftLanguageModes: [.v5]
)
