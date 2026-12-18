// swift-tools-version: 6.4
// SPDX-License-Identifier: GPL-2.0-or-later
import PackageDescription

/// The settings every SwiftF.A.K.K.² module compiles with.
///
/// They turn on four upcoming language features and strict memory safety, and make every warning an error.
/// Strictness is a project rule, not a per-target choice (design doc, section 5).
let strictSwiftSettings: [SwiftSetting] = [
    .enableUpcomingFeature("ExistentialAny"),
    .enableUpcomingFeature("MemberImportVisibility"),
    .enableUpcomingFeature("InferIsolatedConformances"),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .strictMemorySafety(),
    .treatAllWarnings(as: .error),
]

/// An engine module and the modules it may import.
///
/// ``engineModules`` lists one for each module, and the package makes a library product and a target from
/// each entry.
///
/// ```swift
/// EngineModule(name: "FAKKCommands", dependencies: ["FAKKFoundation"])
/// ```
struct EngineModule {
    /// The module's name, which is also its target, its library product and its folder in `Sources`.
    let name: String

    /// The names of the engine modules this one may import.
    let dependencies: [String]
}

/// The modules every layer above the base may import: foundation, commands and the file system.
let baseModules = ["FAKKFileSystem", "FAKKCommands", "FAKKFoundation"]

/// The data modules, which the engine and game layers may import.
let dataModules = ["FAKKCollision", "FAKKTiki", "FAKKAssets"]

/// The engine's modules, from the lowest layer to the highest.
///
/// This table *is* the layering of design doc section 6: a module can only reach what is listed here, so
/// nothing depends upward. The game layer implements the server's and client's game boundaries
/// (`GameModule`, `ClientGameModule`), so it sits above them.
let engineModules: [EngineModule] = [
    // Base
    EngineModule(name: "FAKKFoundation", dependencies: []),
    EngineModule(name: "FAKKCommands", dependencies: ["FAKKFoundation"]),
    EngineModule(name: "FAKKFileSystem", dependencies: ["FAKKCommands", "FAKKFoundation"]),
    // Data
    EngineModule(name: "FAKKAssets", dependencies: baseModules),
    EngineModule(name: "FAKKTiki", dependencies: ["FAKKAssets"] + baseModules),
    EngineModule(name: "FAKKCollision", dependencies: ["FAKKAssets"] + baseModules),
    EngineModule(name: "FAKKNetworking", dependencies: ["FAKKCommands", "FAKKFoundation"]),
    // Shared game
    EngineModule(name: "FAKKGameShared", dependencies: dataModules + baseModules),
    // Engine
    EngineModule(name: "FAKKServer", dependencies: ["FAKKGameShared", "FAKKNetworking"] + dataModules + baseModules),
    EngineModule(name: "FAKKClient", dependencies: ["FAKKGameShared", "FAKKNetworking"] + dataModules + baseModules),
    EngineModule(name: "FAKKMetalRenderer", dependencies: ["FAKKClient"] + dataModules + baseModules),
    EngineModule(name: "FAKKAudio", dependencies: ["FAKKClient", "FAKKAssets"] + baseModules),
    // Game
    EngineModule(name: "FAKKGame", dependencies: ["FAKKServer", "FAKKGameShared"] + dataModules + baseModules),
    EngineModule(
        name: "FAKKClientGame", dependencies: ["FAKKClient", "FAKKGameShared"] + dataModules + baseModules),
    EngineModule(name: "FAKKInterface", dependencies: ["FAKKClient", "FAKKAssets"] + baseModules),
    // Host
    EngineModule(
        name: "FAKKHost",
        dependencies: [
            "FAKKGame", "FAKKClientGame", "FAKKInterface", "FAKKServer", "FAKKClient", "FAKKNetworking",
        ] + baseModules
    ),
]

/// The names of the engine modules that have a test target, `Tests/<Module>Tests`.
///
/// A phase adds its module here with its first test (audit S8). Phase 0 has none: its modules are empty.
let testedModules: [String] = []

/// The engine package: a library for each engine module, the `fakktool` executable and the test targets.
let package = Package(
    name: "SwiftFAKK2Engine",
    platforms: [.macOS(.v27)],
    products: engineModules.map { .library(name: $0.name, targets: [$0.name]) } + [
        .executable(name: "fakktool", targets: ["fakktool"]),
        // Test-only: lets the apps' test targets share retail-data discovery and tags.
        .library(name: "FAKKTestSupport", targets: ["FAKKTestSupport"]),
    ],
    targets: engineModules.map { module in
        .target(
            name: module.name,
            dependencies: module.dependencies.map { .byName(name: $0) },
            swiftSettings: strictSwiftSettings
        )
    } + [
        .executableTarget(name: "fakktool", swiftSettings: strictSwiftSettings),
        .target(name: "FAKKTestSupport", path: "Tests/FAKKTestSupport", swiftSettings: strictSwiftSettings),
        .testTarget(
            name: "FAKKTestSupportTests", dependencies: ["FAKKTestSupport"], swiftSettings: strictSwiftSettings),
    ]
        + testedModules.map { name in
            .testTarget(
                name: "\(name)Tests",
                dependencies: [.byName(name: name), "FAKKTestSupport"],
                swiftSettings: strictSwiftSettings
            )
        },
    swiftLanguageModes: [.v6]
)
