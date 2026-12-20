// swift-tools-version:6.4
import PackageDescription

/// What Xcode 27 turns on for a new app: Swift 6 language mode, the two settings
/// behind approachable concurrency, and imports that each file has to name itself.
let modern: [SwiftSetting] = [
    .swiftLanguageMode(.v6),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
    .enableUpcomingFeature("MemberImportVisibility"),
]

let package = Package(
    name: "ImperatorHotCorners",
    // Brandbook "Toolchain and SDK": the string form stamps minos 27.3 / sdk 27.3,
    // and the sdk field decides which generation of AppKit controls gets drawn.
    platforms: [.macOS("27.3")],
    targets: [
        .target(
            name: "HotCornersCore",
            path: "Sources/HotCornersCore",
            swiftSettings: modern
        ),
        // Main actor by default is what makes Swift 6 mode affordable for an
        // AppKit and SwiftUI app: the work is main actor work anyway. What runs
        // off the main thread says so with `nonisolated` or `@concurrent`.
        .executableTarget(
            name: "ImperatorHotCorners",
            dependencies: ["HotCornersCore"],
            path: "Sources/ImperatorHotCorners",
            swiftSettings: modern + [.defaultIsolation(MainActor.self)]
        ),
        .testTarget(
            name: "HotCornersCoreTests",
            dependencies: ["HotCornersCore"],
            path: "Tests/HotCornersCoreTests",
            swiftSettings: modern
        ),
    ]
)
