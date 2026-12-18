<!-- SPDX-License-Identifier: GPL-2.0-or-later -->
# Phase 0 audit: project foundation

Run on 18 December 2026 against the working tree that becomes the commit `Phase 0: project foundation`
(122 files with this record: 54 of source, scripts and docs, and the README's 68 images). Checklist: design doc 7.5 (S1–S10) and Phase 0's own items (A0.1, A0.2).

Tools: macOS 27.3, Xcode 27.3 (its Swift is 6.4.4), the `swift` on the path is 6.4.3, cmake 4.5.1, ninja 1.13.2.
`swift build` and `swift test` compile the package with 6.4.3 and `xcodebuild` compiles the apps with 6.4.4; both
run in `Scripts/verify.sh`.

## Result

**Clean, after three fixes.** Every check passes and no test is deferred. `Scripts/verify.sh` exits 0 in 52 seconds
of wall time, from nothing, against the gate's two minutes. `Scripts/parity.sh --phase 0` builds the reference in
7 seconds the first time and gives identical captures.

## Standard audit

| Id | Result | Evidence |
| --- | --- | --- |
| S1 | Pass | `verify.sh` exits 0 with no `warning:` line in any build log. Debug and Release builds of both apps and the release `fakktool` are `arm64` only (`lipo -archs`). `swiftLanguageModes: [.v6]` in the package, `SWIFT_VERSION = 6.0` in the Xcode targets |
| S2 | Pass | `swift format lint --strict --recursive` over the package manifest, `Engine/Sources`, `Engine/Tests`, `App` and `Editor` prints nothing |
| S3 | Pass | No `try!`, `fatalError`, `preconditionFailure`, `as!`, force unwrap, `@unchecked Sendable`, `nonisolated(unsafe)` or `unsafe` expression anywhere in `Engine`, `App` or `Editor` |
| S4 | Pass | No C idioms: a data folder that fails is `nil` with the reason in the skip message, not a flag or sentinel; the one magic number, the ZIP signature `PK\x03\x04`, is named in `RetailData`. No globals |
| S5 | Pass | Names read at the call site: `RetailData.locateDirectory(environment:searchingUpwardFrom:applicationSupport:)`, `RetailData.condition(for:)`, `LongTests.isEnabled(environment:)`, `TemporaryWorkspace.makeGameFolder(_:release:)`, `RetailRelease.identify(_:)`, `ZipBuilder.crc32(of:)` |
| S6 | Pass | Longest Swift file `ZipBuilder.swift`, 158 lines; longest script `check-upstream.sh`, 161 lines. Longest function `ZipBuilder.data`, 29 lines; longest script function `check` in `check-upstream.sh`, 35 lines, after fix F-1 |
| S7 | Pass | The one decoder is `ZipProbe`, which tells the releases apart by reading `pak0.pk3`'s central directory. It reads the end record only where 22 bytes remain, and refuses a central directory that is empty or lies outside the file; tests cover a short, an unterminated and an out-of-range archive. It answers yes or no rather than throwing, and `parity.py`'s refusal says what is missing. The full reader comes in Phase 2 |
| S8 | Pass | 17 tests in 4 suites, all pass, none deferred, all proving Phase 0 chunks (0.7: test support). Success paths (both data locations are found), bad input (bad override; damaged, empty and missing `pak0.pk3`; no menus anywhere; `pak1.pk3` without `pak0.pk3`; a damaged `pak1.pk3`), boundaries (empty CRC input, the opt-in switch only on exactly `1`, archives too short or cut before their end record). Both releases are covered: Windows installed and as on its disc, and Mac. The scripts prove themselves with fixture self-tests run by `verify.sh` (T0.2–T0.4). The deferred-test ledger is empty |
| S9 | Pass | Every `.swift`, `.sh`, `.py`, `.yml` and `.md` file git would commit carries the SPDX line. None of the files is game data. The only binaries are the README's 68 images in `Docs/readme` (JPEG and PNG press art, concept art and frames, 7.6 MB, the largest 780 KB); the largest text file is the design doc snapshot. `.gitignore` blocks the retail types (`.pk3`, `.bsp`, `.tik`, `.cik`, `.skb`, `.ska`, `.tan`, `.ftx`, `.scr`, `.urc`, `.mp3`, `.wav`, `.lip`), Ritual's binaries and installers (`.dll`, `.exe`, `.msi`, `.cab`), `fakk/` folders, the reference build and its captures |
| S10 | Pass | `check-imports.sh` passes and its self-test rejects a planted `import SDL3`, naming file and line. AudioToolbox is on the allow-list (D14). No Swift comment yet cites a Ritual or id file: none describes game behaviour |

## Phase 0 items

| Id | Result | Evidence |
| --- | --- | --- |
| A0.1 | Pass | No file is a retail type (list in S9). No file has the same SHA-256 as any of the 153 files of the unpacked GDK (`FAKK2_Mac/UberTools-GDK-1.0.0`). None of the 35,782 distinct lines of 30 or more characters in Ritual's SDK game source occurs in the repository. The reference's output (`Reference/build`, `Reference/captures`) is git-ignored and absent from `git ls-files` |
| A0.2 | Pass | `Docs/UPSTREAM.md` lists 20 files taken from SwiftQuake3 at `4fb5502`, 3 verbatim and 17 adapted, each saying what changed. `check-upstream.sh` confirms the verbatim ones are byte-identical, finds no unlisted file sharing five or more lines of 30 characters with SwiftQuake3 (it caught `README.md`'s badge lines before its row was added), and reports no drift. It runs in `verify.sh` |
| S0 | Pass | This record |

## Tests

| Id | Result | Evidence |
| --- | --- | --- |
| T0.1 | Pass | The package of 16 empty modules, `fakktool` and the test support builds Debug and Release with `--build-tests`, from nothing, with no warning. A verbose build shows all 19 compiled modules with `-swift-version 6`, the four upcoming features, `-strict-memory-safety`, `-warnings-as-errors` and `-target arm64-apple-macos27.0`. Both apps build in Debug (Release with `--all`, also clean) |
| T0.2 | Pass | `phase-tests.sh --self-test`, run by `verify.sh`: in a fixture repository, before a `Phase N:` commit every test file counts (`ATests BTests`); right after it none; after a committed change to A, a new C and a change to a helper with no tests, exactly `ATests CTests` |
| T0.3 | Pass | `check-imports.sh --self-test`: a planted `import SDL3` is rejected as `Bad.swift:3: disallowed import of SDL3` |
| T0.4 | Pass | `check-upstream.sh --self-test`: an edited verbatim file is reported by name; an unlisted copy under a `FAKK` name is reported; upstream drift is reported and is an error only with `--strict` |
| T0.5 | Pass | `RetailDataTests.skipsWithoutData`: with no data folder the `.retailData` condition evaluates false, so the test is skipped, never passed. With `SWIFTFAKK2_DATA=/nowhere` the run reports the retail test skipped |
| T0.6 | Pass | `parity.sh --phase 0`: `fakkded` built at `f9855bd` with `-ffp-contract=off` (no fused multiply-add in `fgame`) runs `training` twice for 120 frames with `sv_manualframes 1` and `sv_seed 1`; both `statehash verbose` captures are 653 identical lines, ending `statehash fa52a143 entities 371 time 6150` |

## Found and fixed

| Id | What | Fix |
| --- | --- | --- |
| F-3 | The repository named the owner's private proof of concept (owner's review); the README also needed the game's history and pictures | The README follows the earlier project's structure and reuses its 68 images, captioned without naming it. `RetailData` no longer looks in its Application Support folder (one test removed); the reference source is `SWIFTFAKK2_REFERENCE` or `reference` beside the project, pinned in `Reference/reference.commit`; the design doc copy calls it "the reference" and is a read-only page |
| F-2 | The data check took any folder with a `pak0.pk3` (owner's review): the Windows release also needs `pak1.pk3`, which holds its menus, while the Mac release's `pak0.pk3` holds them itself | `RetailRelease` and `ZipProbe` apply the releases' layout: `pak0.pk3`, plus `pak1.pk3` in `fakk` or a language folder, or a `pak0.pk3` naming `ui/main.urc`. `RetailData`, `TemporaryWorkspace` and `parity.py` use it; 6 tests added |
| F-1 | `check-upstream.sh`'s `self_test` was 45 lines, over the limit of about 40 | Fixture setup moved to `make_fixture`; a conditional expression bracketed for clarity |

## Notes for the owner

- **Module names.** The doc's §6 table names modules `Foundation`, `Tiki` and so on; they are `FAKKFoundation`,
  `FAKKTiki`, … because a module named `Foundation` would hide Apple's.
- **No patches yet.** Chunk 0.8 expected fixed-clock and seed patches, but the reference already has
  `sv_manualframes`, `sv_seed`, `runframes` and `statehash`. `Reference/patches` is empty; `build.py` applies
  whatever it holds, in order, and its stamp covers them.
- **`fakktool` in Xcode.** It is a package product, not a `project.yml` target (as `q3tool` in SwiftQuake3);
  Xcode lists it with the package, and `verify.sh` builds and runs it.
- **Data location.** The retail tests and the capture used a `Heavy Metal - FAKK 2` folder above the project
  that links to the owner's modified copy of the game. It is the Windows release (`pak1.pk3` in `fakk` holds `ui/main.urc`; `pak0.pk3` does not). Phase 0 only
  needs the release recognised and the training map to load.

## Carried forward

None.
