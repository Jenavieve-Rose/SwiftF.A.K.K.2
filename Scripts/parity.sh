#!/bin/zsh
# SPDX-License-Identifier: GPL-2.0-or-later
#
# The comparison harness's one command (design doc chunk 0.8): builds the reference at the
# pinned commit with Reference/patches, then runs and checks only the given phase's captures (decision D17).
# Needs cmake, ninja, the reference source (SWIFTFAKK2_REFERENCE, or "reference" beside the project) and the
# retail data (SWIFTFAKK2_DATA, or "Heavy Metal - FAKK 2/fakk" above the project).
#
#   Scripts/parity.sh --phase N             build the reference, then phase N's captures and checks
#   Scripts/parity.sh --phase N --no-build  the same with the reference already built
set -euo pipefail
root=${0:A:h:h}
python3 "$root/Reference/parity.py" "$@"
