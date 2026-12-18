// SPDX-License-Identifier: GPL-2.0-or-later
import Foundation
public import Testing

extension Tag {
    /// The tag for tests that need the player's own F.A.K.K.2 data.
    ///
    /// The tag only labels a test. Add ``RetailData/enabled`` so that it is skipped when the data is absent.
    @Tag public static var retailData: Self

    /// The tag for tests that compare Swift output with a capture from the reference build.
    @Tag public static var parity: Self

    /// The tag for tests that need a Metal device.
    @Tag public static var gpu: Self

    /// The tag for tests that take more than a few seconds: campaign walks, soaks, fly-throughs, all-map sweeps.
    ///
    /// The tag only labels a test. Add ``LongTests/enabled`` so that it runs only when the owner asks, with
    /// `Scripts/verify.sh --long` (design doc decision D17).
    @Tag public static var long: Self
}

/// The switch for tests tagged `.long`, which run only when the owner asks for them.
///
/// `Scripts/verify.sh --long` sets ``environmentKey`` to `1`; otherwise every long test is skipped, so a gate
/// stays short (decision D17).
///
/// ```swift
/// @Test("Every level reaches its exit", .tags(.long), LongTests.enabled)
/// func campaignWalk() async throws { … }
/// ```
public enum LongTests {
    /// The environment variable that turns long tests on when it is `1`.
    public static let environmentKey = "SWIFTFAKK2_LONG"

    /// A Boolean value that indicates whether long tests run in this process.
    public static let areEnabled = isEnabled(environment: ProcessInfo.processInfo.environment)

    /// The trait that skips a test unless long tests are on.
    public static var enabled: ConditionTrait {
        .enabled(if: areEnabled, "A long test: run Scripts/verify.sh --long to include it")
    }

    /// Returns `true` if an environment turns long tests on; otherwise, `false`.
    ///
    /// - Parameter environment: The environment variables, of which only ``environmentKey`` is read.
    /// - Returns: `true` if ``environmentKey`` is exactly `1`; otherwise, `false`.
    public static func isEnabled(environment: [String: String]) -> Bool {
        environment[environmentKey] == "1"
    }
}
