// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "Eikana",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "EikanaKit"),
        .executableTarget(name: "Eikana", dependencies: ["EikanaKit"]),
        .executableTarget(name: "MakeIcon", dependencies: ["EikanaKit"]),
        .testTarget(name: "EikanaKitTests", dependencies: ["EikanaKit"]),
    ]
)
