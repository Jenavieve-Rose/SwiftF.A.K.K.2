// SPDX-License-Identifier: GPL-2.0-or-later

/// The command-line companion to the apps, for inspection, conversion and the parity captures.
///
/// Subcommands arrive with the phases and tracks that need them (`game-tables` in Phase 8, `compile` in
/// Track C). Without one it identifies the port, and `Scripts/verify.sh` checks the line it prints.
///
/// ```
/// fakktool
/// ```
@main
enum FAKKTool {
    /// The line the tool prints with no subcommand.
    static let banner = "SwiftF.A.K.K.2 0.1.0"

    /// Prints the banner.
    static func main() {
        print(banner)
    }
}
