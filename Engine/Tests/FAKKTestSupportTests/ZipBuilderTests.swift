// SPDX-License-Identifier: GPL-2.0-or-later
import FAKKTestSupport
import Foundation
import Testing

/// Tests that `ZipBuilder` writes archives another reader accepts (proving chunk 0.7).
///
/// The port reads ZIP archives only from Phase 2, so macOS's own `unzip` is the judge here.
@Suite("ZipBuilder")
struct ZipBuilderTests {
    @Test("The CRC-32 of the standard check string is 0xCBF43926")
    func checksumMatchesTheStandard() {
        #expect(ZipBuilder.crc32(of: Array("123456789".utf8)) == 0xCBF4_3926)
        #expect(ZipBuilder.crc32(of: []) == 0)
    }

    @Test("Stored and deflated files read back whole, and the archive tests clean")
    func archiveReadsBack() throws {
        let workspace = try TemporaryWorkspace()
        let text = String(repeating: "seta g_skill 1\n", count: 40)
        var builder = ZipBuilder()
        builder.add("default.cfg", text)
        builder.add("maps/training.bsp", Array(0..<200).map { UInt8($0) }, isDeflated: false)
        let archive = try workspace.write(builder.data, to: "fakk/pak0.pk3")

        #expect(builder.entries.map(\.method) == [8, 0])
        #expect(try Self.unzip(["-t", "-q", archive.path(percentEncoded: false)]).status == 0)
        let config = try Self.unzip(["-p", archive.path(percentEncoded: false), "default.cfg"])
        #expect(config.output == Data(text.utf8))
        let map = try Self.unzip(["-p", archive.path(percentEncoded: false), "maps/training.bsp"])
        #expect(Array(map.output) == Array(0..<200).map { UInt8($0) })
    }

    /// Runs macOS's `unzip` and returns its exit status and standard output.
    ///
    /// - Parameter arguments: The arguments.
    /// - Returns: The exit status and everything written to standard output.
    /// - Throws: The error from starting the process.
    private static func unzip(_ arguments: [String]) throws -> (status: Int32, output: Data) {
        let process = Process()
        process.executableURL = URL(filePath: "/usr/bin/unzip")
        process.arguments = arguments
        let pipe = Pipe()
        process.standardOutput = pipe
        try process.run()
        let output = pipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        return (process.terminationStatus, output)
    }
}
