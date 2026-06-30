// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "clipboard",
    platforms: [
        .macOS(.v13)
    ],
    targets: [
        .executableTarget(
            name: "clipboard",
            path: "Sources/clipboard",
            exclude: ["Resources"]
        )
    ]
)
