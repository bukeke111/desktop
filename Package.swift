// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "OpenIsland",
    defaultLocalization: "en",
    platforms: [
        .macOS(.v14),
    ],
    products: [
        .library(name: "OpenIslandCore", targets: ["OpenIslandCore"]),
        .executable(name: "OpenIslandHooks", targets: ["OpenIslandHooks"]),
        .executable(name: "OpenIslandSetup", targets: ["OpenIslandSetup"]),
        .executable(name: "AhaKeyAgent", targets: ["AhaKeyAgent"]),
        .executable(name: "OpenIslandApp", targets: ["OpenIslandApp"]),
    ],
    dependencies: [
        .package(url: "https://github.com/gonzalezreal/swift-markdown-ui", from: "2.4.1"),
        .package(url: "https://github.com/sparkle-project/Sparkle", from: "2.9.0"),
    ],
    targets: [
        .target(name: "OpenIslandCore"),
        .executableTarget(
            name: "OpenIslandHooks",
            dependencies: ["OpenIslandCore"]
        ),
        .executableTarget(
            name: "OpenIslandSetup",
            dependencies: ["OpenIslandCore"]
        ),
        .executableTarget(
            name: "AhaKeyAgent",
            path: "Sources/AhaKeyAgent",
            swiftSettings: [
                .unsafeFlags(["-swift-version", "5"], .when(platforms: [.macOS])),
            ]
        ),
        .executableTarget(
            name: "OpenIslandApp",
            dependencies: [
                "OpenIslandCore",
                .product(name: "MarkdownUI", package: "swift-markdown-ui"),
                .product(name: "Sparkle", package: "Sparkle"),
            ],
            path: "Sources/OpenIslandApp",
            resources: [
                .process("Resources"),
            ],
            swiftSettings: [
                .unsafeFlags(["-swift-version", "5"], .when(platforms: [.macOS])),
            ]
        ),
        .testTarget(
            name: "OpenIslandCoreTests",
            dependencies: ["OpenIslandCore"]
        ),
        .testTarget(
            name: "OpenIslandAppTests",
            dependencies: ["OpenIslandApp", "OpenIslandCore"]
        ),
    ]
)
