// SPDX-License-Identifier: GPL-2.0-or-later
public import Foundation

/// The retail release of *Heavy Metal: F.A.K.K.2* a `fakk` folder holds.
///
/// Both releases have `pak0.pk3`. They differ in where the menus are (`ui/main.urc`):
///
/// - **Windows** keeps them in `pak1.pk3`, which the installer copies into `fakk` and the disc keeps in a
///   language folder (`enu`, `deu`, `fra`, `ita`, `esp`, `rus`).
/// - **Mac** has no `pak1.pk3`: its one `pak0.pk3` holds the menus too.
///
/// The rule follows what the two releases install: the base archive, then the menus in `fakk`, in a language
/// folder, or inside the base archive.
///
/// ```swift
/// if RetailRelease.identify(fakkFolder) == .mac { print("One pak0.pk3 holds everything") }
/// ```
public enum RetailRelease: Sendable, Equatable {
    /// The Windows release: `pak0.pk3`, and `pak1.pk3` in `fakk` or in a language folder.
    case windows

    /// The Mac release: one `pak0.pk3` that holds the menus as well.
    case mac

    /// The archive both releases have.
    public static let baseArchiveName = "pak0.pk3"

    /// The archive that holds the Windows release's menus.
    public static let menuArchiveName = "pak1.pk3"

    /// The language folders of the Windows release, each holding its own `pak1.pk3`.
    public static let languageFolders = ["enu", "deu", "fra", "ita", "esp", "rus"]

    /// The file that holds the main menu, in the Windows `pak1.pk3` or the Mac `pak0.pk3`.
    public static let menuFile = "ui/main.urc"

    /// Returns the release a folder holds, or `nil` when it holds neither.
    ///
    /// `pak0.pk3` must start like a ZIP archive. A folder with it is the Windows release when a `pak1.pk3` that
    /// starts like a ZIP archive is in the folder or a language folder; otherwise it is the Mac release when
    /// `pak0.pk3`'s central directory names ``menuFile``.
    ///
    /// ```swift
    /// let release = RetailRelease.identify(URL(filePath: "/Games/FAKK2/fakk"))
    /// ```
    ///
    /// - Parameter directory: The `fakk` folder to look in.
    /// - Returns: The release, or `nil` when `pak0.pk3` is missing or damaged, or the menus are nowhere.
    public static func identify(_ directory: URL) -> RetailRelease? {
        let base = directory.appending(path: baseArchiveName)
        guard ZipProbe.startsLikeArchive(base) else { return nil }
        let menuArchives =
            [directory.appending(path: menuArchiveName)]
            + languageFolders.map { directory.appending(path: "\($0)/\(menuArchiveName)") }
        if menuArchives.contains(where: ZipProbe.startsLikeArchive) { return .windows }
        return ZipProbe.archive(base, names: menuFile) ? .mac : nil
    }
}

/// Reads just enough of a ZIP archive to recognise it, without the port's archive reader (Phase 2).
enum ZipProbe {
    /// The local file header's signature, `PK\3\4`, that every non-empty ZIP archive starts with.
    static let localHeaderSignature: [UInt8] = [0x50, 0x4B, 0x03, 0x04]

    /// The end of central directory record's signature, `PK\5\6`.
    static let endRecordSignature: [UInt8] = [0x50, 0x4B, 0x05, 0x06]

    /// The size of the end of central directory record without its comment.
    static let endRecordSize = 22

    /// The longest comment a ZIP archive can end with.
    static let longestComment = 65_535

    /// Returns `true` if a file starts with ``localHeaderSignature``; otherwise, `false`.
    ///
    /// - Parameter file: The file to read.
    /// - Returns: `false` too when the file is missing or can't be read.
    static func startsLikeArchive(_ file: URL) -> Bool {
        guard let handle = try? FileHandle(forReadingFrom: file) else { return false }
        defer { try? handle.close() }
        return (try? handle.read(upToCount: 4)).map { [UInt8]($0) } == localHeaderSignature
    }

    /// Returns `true` if an archive's central directory holds a name; otherwise, `false`.
    ///
    /// The name is looked for as bytes anywhere in the central directory, so it also matches inside a longer
    /// name.
    ///
    /// - Parameters:
    ///   - file: The archive to read.
    ///   - name: The stored name to look for, such as `ui/main.urc`.
    /// - Returns: `false` too when the file can't be read, has no end record, or its directory lies outside it.
    static func archive(_ file: URL, names name: String) -> Bool {
        guard let handle = try? FileHandle(forReadingFrom: file) else { return false }
        defer { try? handle.close() }
        guard let directory = try? centralDirectory(of: handle) else { return false }
        return directory.range(of: Data(name.utf8)) != nil
    }

    /// Returns the bytes of an archive's central directory, or `nil` when it has none that fits in the file.
    ///
    /// - Parameter handle: The open archive.
    /// - Returns: The central directory, or `nil` when the end record is missing or points outside the file.
    /// - Throws: The file's error when it can't be read.
    private static func centralDirectory(of handle: FileHandle) throws -> Data? {
        let size = try handle.seekToEnd()
        let tailLength = min(size, UInt64(endRecordSize + longestComment))
        try handle.seek(toOffset: size - tailLength)
        let tail = [UInt8](try handle.read(upToCount: Int(tailLength)) ?? Data())
        guard let end = endRecordStart(in: tail) else { return nil }
        let directorySize = UInt64(littleEndian(tail, at: end + 12))
        let directoryOffset = UInt64(littleEndian(tail, at: end + 16))
        guard directorySize > 0, directoryOffset + directorySize <= size else { return nil }
        try handle.seek(toOffset: directoryOffset)
        return try handle.read(upToCount: Int(directorySize))
    }

    /// Returns the offset of the last end of central directory record in a file's tail, or `nil` if it has none.
    ///
    /// - Parameter tail: The last bytes of the file, at most ``endRecordSize`` plus ``longestComment``.
    /// - Returns: The offset in `tail` of a whole record.
    static func endRecordStart(in tail: [UInt8]) -> Int? {
        guard tail.count >= endRecordSize else { return nil }
        return (0...(tail.count - endRecordSize)).reversed().first { start in
            Array(tail[start..<start + 4]) == endRecordSignature
        }
    }

    /// Returns the little-endian 32-bit value at an offset, which the caller has checked is in range.
    ///
    /// - Parameters:
    ///   - bytes: The bytes to read.
    ///   - offset: The first of the four bytes.
    /// - Returns: The value.
    private static func littleEndian(_ bytes: [UInt8], at offset: Int) -> UInt32 {
        bytes[offset..<offset + 4].reversed().reduce(0) { $0 << 8 | UInt32($1) }
    }
}
