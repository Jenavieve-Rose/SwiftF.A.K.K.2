<!-- SPDX-License-Identifier: GPL-2.0-or-later -->
# The comparison reference

The reference is a build of Ritual's F.A.K.K.2 game code on a C++ engine: SwiftF.A.K.K.²'s oracle (design doc
§8). This folder builds it and captures what it does, for the port's tests to compare with. Its source is kept
outside this repository.

- `reference.commit`: the pinned commit of the reference source.
- `build.py`: exports that commit with `git archive` into `build/source` (the reference repository is only
  read), applies `patches/*.patch` in name order, and builds the headless engine `fakkded` and Ritual's game
  module `fgame` for arm64 with CMake and Ninja, with `-ffp-contract=off` (decision D11). It fails if `fgame`
  contains a fused multiply-add. The reference's own test suites are not built.
- `patches/`: reference-only changes (fixed clocks and seeds, capture hooks). Phase 0 needs none: the reference
  already has `sv_manualframes`, `sv_seed`, `runframes` and `statehash`.
- `parity.py`: one function per phase. `Scripts/parity.sh --phase N` runs only phase N's (decision D17).
  Captures go to `captures/phaseN/` (git-ignored); a capture a Swift test reads becomes a fixture in that test's
  `Fixtures` folder.

Phase 0's check (T0.6): `fakkded` plays `training` twice for 120 frames with the clock stopped and seed 1, and the
two `statehash verbose` captures must be identical.

Needs: cmake, ninja, the Xcode command-line tools, the reference source (`SWIFTFAKK2_REFERENCE`, or a `reference`
git repository beside this project), and the retail data, Windows (`pak0.pk3`, and `pak1.pk3` in `fakk` or a
language folder) or Mac (one `pak0.pk3` holding the menus): `SWIFTFAKK2_DATA` (a `fakk` folder), or
`Heavy Metal - FAKK 2/fakk` above the project.
