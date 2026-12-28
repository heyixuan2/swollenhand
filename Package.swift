// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "SwollenHand",
    platforms: [.macOS(.v15)],
    targets: [
        .executableTarget(name: "SwollenHand"),
        .testTarget(name: "SwollenHandTests", dependencies: ["SwollenHand"]),
    ],
    swiftLanguageModes: [.v5]
)
