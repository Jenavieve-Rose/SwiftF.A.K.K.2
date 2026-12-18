// SPDX-License-Identifier: GPL-2.0-or-later
public import Foundation

/// A throwaway directory tree for one test.
///
/// A test creates one and fills it; every path is relative to ``root``. It is a class so that the tree is
/// removed when the last reference to it goes away.
///
/// ```swift
/// let workspace = try TemporaryWorkspace()
/// try workspace.write(Data("set name julie\n".utf8), to: "data/fakk/autoexec.cfg")
/// let fakk = try workspace.makeGameFolder("Heavy Metal - FAKK 2/fakk")
/// ```
public final class TemporaryWorkspace: Sendable {
    /// The top of the tree, a uniquely named folder in the temporary directory.
    public let root: URL

    /// Creates a workspace with an empty ``root``.
    ///
    /// - Throws: The file system's error when the folder can't be created.
    public init() throws {
        root = FileManager.default.temporaryDirectory.appending(
            path: "swiftfakk2-\(UUID().uuidString)", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    }

    /// Removes ``root`` and everything in it, ignoring any failure.
    deinit {
        try? FileManager.default.removeItem(at: root)
    }

    /// Creates a directory, with any missing parents, and returns its location.
    ///
    /// ```swift
    /// let saved = try workspace.makeDirectory("home")
    /// ```
    ///
    /// - Parameter relativePath: The directory's path below ``root``.
    /// - Returns: The directory's URL.
    /// - Throws: The file system's error when the directory can't be created.
    @discardableResult
    public func makeDirectory(_ relativePath: String) throws -> URL {
        let directory = root.appending(path: relativePath, directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory
    }

    /// Writes a file, with any missing folders on the way, and returns its location.
    ///
    /// ```swift
    /// let archive = try workspace.write(builder.data, to: "data/fakk/pak0.pk3")
    /// ```
    ///
    /// - Parameters:
    ///   - contents: The file's contents.
    ///   - relativePath: The file's path below ``root``.
    /// - Returns: The file's URL.
    /// - Throws: The file system's error when the file can't be written.
    @discardableResult
    public func write(_ contents: Data, to relativePath: String) throws -> URL {
        let file = root.appending(path: relativePath)
        try FileManager.default.createDirectory(
            at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try contents.write(to: file)
        return file
    }

    /// Creates a small game folder laid out as a retail release, and returns its location.
    ///
    /// The Windows layout has a `pak0.pk3` holding `default.cfg` and a `pak1.pk3` holding the menu file; the Mac
    /// layout has one `pak0.pk3` holding both. Either passes ``RetailData``'s check without retail bytes.
    ///
    /// ```swift
    /// let fakk = try workspace.makeGameFolder("Heavy Metal - FAKK 2/fakk", release: .mac)
    /// ```
    ///
    /// - Parameters:
    ///   - relativePath: The folder's path below ``root``, usually ending in `fakk`.
    ///   - release: The layout to copy; Windows unless given.
    /// - Returns: The folder's URL.
    /// - Throws: The file system's error when a directory or file can't be created.
    @discardableResult
    public func makeGameFolder(_ relativePath: String, release: RetailRelease = .windows) throws -> URL {
        var base = ZipBuilder()
        base.add("default.cfg", "unbindall\n")
        var menus = ZipBuilder()
        menus.add(RetailRelease.menuFile, "menu main\n")
        switch release {
        case .windows:
            try write(menus.data, to: "\(relativePath)/\(RetailRelease.menuArchiveName)")
        case .mac:
            base.add(RetailRelease.menuFile, "menu main\n")
        }
        try write(base.data, to: "\(relativePath)/\(RetailRelease.baseArchiveName)")
        return root.appending(path: relativePath, directoryHint: .isDirectory)
    }
}
