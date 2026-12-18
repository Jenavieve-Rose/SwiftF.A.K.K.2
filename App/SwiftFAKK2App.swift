// SPDX-License-Identifier: GPL-2.0-or-later
import SwiftUI

/// The game app's entry point: for now a single window that names the port.
///
/// The SwiftUI launcher, the choice of the player's `fakk` folder and the game view arrive with the phases that
/// can use them (design doc decision D13 and Phase 17). In-game menus stay the retail `.urc` files.
@main
struct SwiftFAKK2App: App {
    /// The game's one window.
    var body: some Scene {
        Window("SwiftF.A.K.K.²", id: "game") {
            PlaceholderView(
                title: "SwiftF.A.K.K.²",
                detail: "A Swift port of Heavy Metal: F.A.K.K.² for Apple Silicon. Nothing to play yet.")
        }
        .windowResizability(.contentSize)
    }
}

/// A window's content while its app has nothing else to show: a title and a line about the app.
struct PlaceholderView: View {
    /// The large text at the top.
    let title: String

    /// The line under the title.
    let detail: String

    /// The title above the detail, left-aligned in a fixed-width column.
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title).font(.largeTitle.bold())
            Text(detail).foregroundStyle(.secondary)
        }
        .padding(24)
        .frame(width: 480, alignment: .leading)
    }
}
