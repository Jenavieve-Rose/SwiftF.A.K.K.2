// SPDX-License-Identifier: GPL-2.0-or-later
public import Foundation
public import Testing

/// The retail *Heavy Metal: F.A.K.K.2* data used by tests tagged `.retailData`.
///
/// The data is a `fakk` folder holding either retail release, Windows or Mac (``RetailRelease``). It is looked
/// for in this order, and the first place that is set or holds the data wins:
///
/// 1. `SWIFTFAKK2_DATA`, the path of a `fakk` folder. A bad path finds nothing, and nothing else is tried.
/// 2. `Heavy Metal - FAKK 2/fakk` in a folder above the project.
///
/// Tests add ``enabled`` so that they are skipped, and never pass silently, when the data is absent. The type
/// has no cases because it is never instantiated.
///
/// ```swift
/// @Test("The first archive is a ZIP archive", .tags(.retailData), RetailData.enabled)
/// func firstArchiveIsReadable() throws {
///     let archive = try #require(RetailData.archive(named: "pak0.pk3"))
///     #expect(try Data(contentsOf: archive).prefix(4) == Data("PK\u{3}\u{4}".utf8))
/// }
/// ```
public enum RetailData {
    /// The environment variable that overrides the search with the path of a `fakk` folder.
    public static let environmentKey = "SWIFTFAKK2_DATA"

    /// The path, below a folder above the project, of the retail `fakk` folder.
    public static let besideProjectPath = "Heavy Metal - FAKK 2/fakk"

    /// The `fakk` folder, or `nil` when none can be found.
    ///
    /// It is found once, on first use, by searching upward from this source file.
    public static let directory: URL? = locateDirectory(
        environment: ProcessInfo.processInfo.environment,
        searchingUpwardFrom: URL(filePath: #filePath).deletingLastPathComponent()
    )

    /// The release the data holds, or `nil` when none was found.
    public static var release: RetailRelease? { directory.flatMap(RetailRelease.identify) }

    /// A Boolean value that indicates whether the data was found.
    public static var isAvailable: Bool { directory != nil }

    /// The trait that skips a test when the data is absent.
    public static var enabled: ConditionTrait { condition(for: directory) }

    /// Returns the trait that skips a test unless a `fakk` folder was found.
    ///
    /// ```swift
    /// let trait = RetailData.condition(for: nil)  // skips
    /// ```
    ///
    /// - Parameter directory: The folder found, or `nil` when none was.
    /// - Returns: A condition that holds only when `directory` is not `nil`.
    public static func condition(for directory: URL?) -> ConditionTrait {
        .enabled(if: directory != nil, "No retail F.A.K.K.2 data: set \(environmentKey) to a fakk folder")
    }

    /// Returns the location of an archive in the retail data.
    ///
    /// ```swift
    /// let firstArchive = try #require(RetailData.archive(named: "pak0.pk3"))
    /// ```
    ///
    /// - Parameter name: The archive's path in the `fakk` folder. It is not checked for.
    /// - Returns: The archive's URL, or `nil` when there is no retail data.
    public static func archive(named name: String) -> URL? {
        directory?.appending(path: name)
    }

    /// Returns the `fakk` folder to test with, by the search described on ``RetailData``.
    ///
    /// ```swift
    /// let found = RetailData.locateDirectory(environment: [:], searchingUpwardFrom: projectFolder)
    /// ```
    ///
    /// - Parameters:
    ///   - environment: The environment variables, of which only ``environmentKey`` is read.
    ///   - start: The folder where the upward search begins.
    /// - Returns: The `fakk` folder, or `nil` when the override is bad or no folder holds the data.
    public static func locateDirectory(
        environment: [String: String],
        searchingUpwardFrom start: URL
    ) -> URL? {
        if let override = environment[environmentKey] {
            let directory = URL(filePath: override, directoryHint: .isDirectory)
            return holdsGame(directory) ? directory : nil
        }
        var ancestor = start.standardizedFileURL
        while ancestor.pathComponents.count > 1 {
            let candidate = ancestor.appending(path: besideProjectPath, directoryHint: .isDirectory)
            if holdsGame(candidate) { return candidate }
            ancestor.deleteLastPathComponent()
        }
        return nil
    }

    /// Returns `true` if a folder holds the Windows or the Mac release; otherwise, `false`.
    ///
    /// The archives' contents are checked from Phase 2, when the port can read them.
    ///
    /// - Parameter directory: The folder to look in.
    /// - Returns: `true` if ``RetailRelease/identify(_:)`` recognises the folder; otherwise, `false`.
    private static func holdsGame(_ directory: URL) -> Bool {
        RetailRelease.identify(directory) != nil
    }
}
