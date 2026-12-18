// SPDX-License-Identifier: GPL-2.0-or-later
import FAKKTestSupport
import Foundation
import Testing

/// Tests of the search for the player's retail data (design doc test T0.5, proving chunk 0.7).
///
/// Each test lays out its own folders in a ``TemporaryWorkspace``, so none needs the real data.
@Suite("RetailData")
struct RetailDataTests {
    @Test("With no data folder anywhere, a retail-data test is skipped, never passed (T0.5)")
    func skipsWithoutData() async throws {
        let workspace = try TemporaryWorkspace()
        let start = try workspace.makeDirectory("Developer/SwiftFAKK2_Mac/SwiftF.A.K.K.2/Engine/Tests")

        let found = RetailData.locateDirectory(environment: [:], searchingUpwardFrom: start)

        #expect(found == nil)
        #expect(try await RetailData.condition(for: found).evaluate() == false)
    }

    @Test("A fakk folder beside the project is found, and enables retail-data tests")
    func findsDataBesideTheProject() async throws {
        let workspace = try TemporaryWorkspace()
        let fakk = try workspace.makeGameFolder("Developer/FAKK2_Mac/\(RetailData.besideProjectPath)")
        let start = try workspace.makeDirectory("Developer/FAKK2_Mac/SwiftF.A.K.K.2/Engine/Tests")

        let found = RetailData.locateDirectory(environment: [:], searchingUpwardFrom: start)

        #expect(found?.standardizedFileURL == fakk.standardizedFileURL)
        #expect(try await RetailData.condition(for: found).evaluate())
    }

    @Test("The environment override wins, and a bad override finds nothing rather than falling back")
    func honoursTheEnvironmentOverride() throws {
        let workspace = try TemporaryWorkspace()
        try workspace.makeGameFolder(RetailData.besideProjectPath)
        let elsewhere = try workspace.makeGameFolder("Elsewhere/fakk")
        let start = try workspace.makeDirectory("SwiftF.A.K.K.2")

        let overridden = RetailData.locateDirectory(
            environment: [RetailData.environmentKey: elsewhere.path(percentEncoded: false)],
            searchingUpwardFrom: start)
        let missing = RetailData.locateDirectory(
            environment: [RetailData.environmentKey: workspace.root.appending(path: "nowhere").path],
            searchingUpwardFrom: start)

        #expect(overridden?.standardizedFileURL == elsewhere.standardizedFileURL)
        #expect(missing == nil)
    }

    @Test("A pak0.pk3 that is not a ZIP archive, or an empty one, does not count as data")
    func rejectsAFolderWithoutAnArchive() throws {
        let workspace = try TemporaryWorkspace()
        try workspace.makeGameFolder("Damaged/fakk")
        try workspace.makeGameFolder("Empty/fakk")
        try workspace.write(Data("not an archive".utf8), to: "Damaged/fakk/\(RetailRelease.baseArchiveName)")
        try workspace.write(Data(), to: "Empty/fakk/\(RetailRelease.baseArchiveName)")
        let start = try workspace.makeDirectory("SwiftF.A.K.K.2")

        for folder in ["Damaged/fakk", "Empty/fakk", "Absent/fakk"] {
            let path = workspace.root.appending(path: folder).path(percentEncoded: false)
            let found = RetailData.locateDirectory(
                environment: [RetailData.environmentKey: path], searchingUpwardFrom: start)
            #expect(found == nil, "\(folder)")
        }
    }

    @Test("Long tests run only when SWIFTFAKK2_LONG is 1")
    func longTestsAreOptIn() {
        #expect(!LongTests.isEnabled(environment: [:]))
        #expect(!LongTests.isEnabled(environment: [LongTests.environmentKey: "0"]))
        #expect(LongTests.isEnabled(environment: [LongTests.environmentKey: "1"]))
    }

    @Test("The player's own data is the Windows or the Mac release", .tags(.retailData), RetailData.enabled)
    func retailDataIsARelease() throws {
        let archive = try #require(RetailData.archive(named: RetailRelease.baseArchiveName))
        let handle = try FileHandle(forReadingFrom: archive)
        defer { try? handle.close() }

        #expect(try handle.read(upToCount: 4) == Data([0x50, 0x4B, 0x03, 0x04]))
        #expect(RetailData.release != nil)
    }
}
