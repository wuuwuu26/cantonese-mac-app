// swift-tools-version: 6.3

import PackageDescription

let package = Package(
    name: "CantoneseMac",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "JyutpingEngine", targets: ["JyutpingEngine"]),
        .library(name: "CantoneseCore", targets: ["CantoneseCore"]),
        .executable(name: "CantoneseMac", targets: ["CantoneseMac"]),
    ],
    targets: [
        .target(name: "JyutpingEngine"),
        .target(
            name: "CantoneseCore",
            dependencies: ["JyutpingEngine"],
            resources: [.process("Resources")]
        ),
        .executableTarget(
            name: "CantoneseMac",
            dependencies: ["CantoneseCore", "JyutpingEngine"]
        ),
        .testTarget(name: "JyutpingEngineTests", dependencies: ["JyutpingEngine"]),
        .testTarget(name: "CantoneseCoreTests", dependencies: ["CantoneseCore"]),
        .testTarget(
            name: "CantoneseMacTests",
            dependencies: ["CantoneseMac", "CantoneseCore", "JyutpingEngine"]
        ),
    ]
)
