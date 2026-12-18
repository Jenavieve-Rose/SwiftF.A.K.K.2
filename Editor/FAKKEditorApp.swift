// SPDX-License-Identifier: GPL-2.0-or-later
import SwiftUI

/// The editor app's entry point: for now a single window that names it.
///
/// The map editor, the compiler, the TIKI viewer and the lip-sync tool become its windows in their tracks
/// (design doc decision D9, Tracks C, V, L and E). Its menus are SwiftUI (D6, D13).
@main
struct FAKKEditorApp: App {
    /// The editor's one window.
    var body: some Scene {
        Window("FAKKEditor", id: "editor") {
            VStack(alignment: .leading, spacing: 12) {
                Text("FAKKEditor").font(.largeTitle.bold())
                Text("Map editor and authoring tools for SwiftF.A.K.K.². Nothing to edit yet.")
                    .foregroundStyle(.secondary)
            }
            .padding(24)
            .frame(width: 480, alignment: .leading)
        }
        .windowResizability(.contentSize)
    }
}
