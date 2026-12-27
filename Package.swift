// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "SpotKey",
    platforms: [.macOS(.v26)],
    targets: [
        .target(name: "SpotKeyCore"),
        .executableTarget(name: "SpotKey", dependencies: ["SpotKeyCore"]),
        .testTarget(name: "SpotKeyCoreTests", dependencies: ["SpotKeyCore"]),
    ],
    swiftLanguageModes: [.v6]
)
