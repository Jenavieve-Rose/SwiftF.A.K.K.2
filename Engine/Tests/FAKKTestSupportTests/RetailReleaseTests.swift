import Foundation
import Testing

// SPDX-License-Identifier: GPL-2.0-or-later
@testable import FAKKTestSupport

/// Tests of telling the two retail releases apart (chunk 0.7), by the archives each one installs.
///
/// Each test lays out its own folders in a ``TemporaryWorkspace``, so none needs the real data.
@Suite("RetailRelease")
struct RetailReleaseTests {
    @Test("An installed Windows release, with pak1.pk3 in fakk, is Windows")
    func identifiesInstalledWindows() throws {
        let workspace = try TemporaryWorkspace()
        let fakk = try workspace.makeGameFolder("Windows/fakk", release: .windows)

        #expect(RetailRelease.identify(fakk) == .windows)
    }

    @Test("The Windows disc's fakk folder, with pak1.pk3 only in a language folder, is Windows")
    func identifiesWindowsDisc() throws {
        let workspace = try TemporaryWorkspace()
        let fakk = try workspace.makeGameFolder("Disc/fakk", release: .windows)
        let installed = fakk.appending(path: RetailRelease.menuArchiveName)
        try FileManager.default.createDirectory(
            at: fakk.appending(path: "deu"), withIntermediateDirectories: true)
        try FileManager.default.moveItem(at: installed, to: fakk.appending(path: "deu/pak1.pk3"))

        #expect(RetailRelease.identify(fakk) == .windows)
    }

    @Test("The Mac release's one pak0.pk3, holding the menus, is Mac")
    func identifiesMac() throws {
        let workspace = try TemporaryWorkspace()
        let fakk = try workspace.makeGameFolder("Mac/fakk", release: .mac)

        #expect(RetailRelease.identify(fakk) == .mac)
    }

    @Test("A pak0.pk3 with no menus and no pak1.pk3 is neither release")
    func rejectsMissingMenus() throws {
        let workspace = try TemporaryWorkspace()
        let fakk = try workspace.makeGameFolder("Partial/fakk", release: .windows)
        try FileManager.default.removeItem(at: fakk.appending(path: RetailRelease.menuArchiveName))

        #expect(RetailRelease.identify(fakk) == nil)
    }

    @Test("A pak1.pk3 without pak0.pk3, or a damaged pak1.pk3, does not make a release")
    func rejectsMissingBaseOrDamagedMenus() throws {
        let workspace = try TemporaryWorkspace()
        let noBase = try workspace.makeGameFolder("NoBase/fakk", release: .windows)
        try FileManager.default.removeItem(at: noBase.appending(path: RetailRelease.baseArchiveName))
        let damaged = try workspace.makeGameFolder("Damaged/fakk", release: .windows)
        try Data("not an archive".utf8).write(to: damaged.appending(path: RetailRelease.menuArchiveName))

        #expect(RetailRelease.identify(noBase) == nil)
        #expect(RetailRelease.identify(damaged) == nil)
    }

    @Test("The central directory probe handles short, unterminated and out-of-range archives")
    func probeBoundaries() throws {
        let workspace = try TemporaryWorkspace()
        var builder = ZipBuilder()
        builder.add(RetailRelease.menuFile, "menu main\n")
        let whole = builder.data
        let short = try workspace.write(whole.prefix(21), to: "short.pk3")
        let unterminated = try workspace.write(whole.dropLast(22), to: "unterminated.pk3")
        var pointingOut = [UInt8](whole)
        pointingOut[pointingOut.count - 6] = 0xFF  // the central directory offset's low byte, now past the end
        let outOfRange = try workspace.write(Data(pointingOut), to: "out.pk3")
        let good = try workspace.write(whole, to: "good.pk3")

        #expect(ZipProbe.archive(good, names: RetailRelease.menuFile))
        #expect(!ZipProbe.archive(good, names: "ui/other.urc"))
        for file in [short, unterminated, outOfRange] {
            #expect(!ZipProbe.archive(file, names: RetailRelease.menuFile), "\(file.lastPathComponent)")
        }
        #expect(ZipProbe.endRecordStart(in: [UInt8](repeating: 0, count: 21)) == nil)
    }
}
