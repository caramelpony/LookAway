// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "LookAway",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(name: "LookAway", dependencies: ["LookAwayCore"]),
        .target(name: "LookAwayCore"),
        .testTarget(name: "LookAwayCoreTests", dependencies: ["LookAwayCore"]),
        .testTarget(name: "LookAwayTests", dependencies: ["LookAway"]),
    ]
)
