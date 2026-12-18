<!-- SPDX-License-Identifier: GPL-2.0-or-later -->
# Files forked from SwiftQuake3

SwiftF.A.K.K.² was forked from [SwiftQuake3](https://github.com/Jenavieve-Rose/SwiftQuake3) at `4fb5502` on
18 December 2026 (design doc decision D3, chunk 0.2). Every file copied from it has a row here.
`Scripts/check-upstream.sh` reads this table and, in `verify.sh`:

- fails if a `verbatim` file was edited here, if a row names a missing file, or if a file that looks copied from
  SwiftQuake3 has no row (audit A0.2);
- reports drift: SwiftQuake3 changed the file after the row's commit. Port the change if it applies here, then
  move the row's commit forward (or keep it and say why in the last column).

Kinds: `verbatim` is byte-identical to SwiftQuake3's file at the commit; `adapted` was changed here, as the last
column says. Later phases add rows as they carry over SwiftQuake3 code (Phase 1's `Foundation`, Phase 2's ZIP
reader, Phase 6's bit stream, Phase 12's Metal device, Phase 15's `AudioActor`).

| File here | SwiftQuake3 file | Commit | Kind | What changed |
| --- | --- | --- | --- | --- |
| `.swift-format` | `.swift-format` | `4fb5502` | verbatim | Nothing |
| `LICENSE` | `COPYING` | `4fb5502` | verbatim | Renamed, as the design doc names it |
| `NOTICE` | `NOTICE` | `4fb5502` | adapted | Rewritten for F.A.K.K.²: Ritual's SDK, its licence risk (D12), trademarks |
| `README.md` | `README.md` | `4fb5502` | adapted | Rewritten for F.A.K.K.²: the game's history and the images in `Docs/readme`, with the port's own sections |
| `.gitignore` | `.gitignore` | `4fb5502` | adapted | F.A.K.K.² data types, Ritual binaries and the GDK's installers instead of Quake III's; no translated bytecode |
| `project.yml` | `project.yml` | `4fb5502` | adapted | Two apps, `SwiftFAKK2` and `FAKKEditor` (D9); no package products until modules have code; no app test target or icon yet |
| `Engine/Package.swift` | `Engine/Package.swift` | `4fb5502` | adapted | The F.A.K.K.² module table of design doc §6 with `FAKK` names; no bytecode targets; `fakktool`; `FAKKTestSupport` |
| `Scripts/verify.sh` | `Scripts/verify.sh` | `4fb5502` | adapted | Selection moved to `phase-tests.sh`; `--long` (D17); upstream check; both apps; no bytecode or VM steps |
| `Scripts/phase-tests.sh` | `Scripts/verify.sh` | `4fb5502` | adapted | verify.sh's test selection on its own, with a fixture self-test (T0.2) and every file counting before the first phase commit |
| `Scripts/check-imports.sh` | `Scripts/check-imports.sh` | `4fb5502` | adapted | AudioToolbox allowed (D14); each bad import named by file and line (T0.3); `Editor` checked |
| `Scripts/check-test-targets.sh` | `Scripts/check-test-targets.sh` | `4fb5502` | adapted | `fakktool` and the `SwiftFAKK2Engine` package names |
| `Scripts/parity.sh` | `Scripts/parity.sh` | `4fb5502` | adapted | Rewritten: builds the reference and runs one phase's captures (`--phase N`) |
| `Reference/build.py` | `Reference/build.py` | `4fb5502` | adapted | Builds the reference from `git archive` of a pinned commit with ordered patches, instead of ioquake3 from a digested tree |
| `Engine/Tests/FAKKTestSupport/ByteBuilder.swift` | `Engine/Tests/Quake3TestSupport/ByteBuilder.swift` | `4fb5502` | verbatim | Nothing |
| `Engine/Tests/FAKKTestSupport/ZipBuilder.swift` | `Engine/Tests/Quake3TestSupport/ZipBuilder.swift` | `4fb5502` | adapted | Its own bitwise CRC-32 and game-text bytes, because `FAKKFoundation` is empty until Phase 1; F.A.K.K.² examples |
| `Engine/Tests/FAKKTestSupport/Tags.swift` | `Engine/Tests/Quake3TestSupport/Tags.swift` | `4fb5502` | adapted | `.long` and `LongTests` added (D17); `.audioDevice` dropped until Phase 15 needs it |
| `Engine/Tests/FAKKTestSupport/TemporaryWorkspace.swift` | `Engine/Tests/Quake3TestSupport/TemporaryWorkspace.swift` | `4fb5502` | adapted | `makeGameFolder(_:release:)`, laid out as the Windows or Mac release, instead of the `baseq3` helpers, which need the file system module |
| `Engine/Tests/FAKKTestSupport/RetailData.swift` | `Engine/Tests/Quake3TestSupport/RetailData.swift` | `4fb5502` | adapted | A `fakk` folder: `SWIFTFAKK2_DATA`, then `Heavy Metal - FAKK 2/fakk` above the project; the Windows or Mac release recognised (`RetailRelease`, new) instead of id's checksums; a `ConditionTrait` to skip with |
| `Engine/Tests/FAKKTestSupportTests/ByteBuilderTests.swift` | `Engine/Tests/Quake3TestSupportTests/ByteBuilderTests.swift` | `4fb5502` | adapted | The module it imports |
| `Engine/Tests/FAKKTestSupportTests/RetailDataTests.swift` | `Engine/Tests/Quake3TestSupportTests/RetailDataTests.swift` | `4fb5502` | adapted | The F.A.K.K.² search; T0.5 evaluates the skip condition; long-test switch |
