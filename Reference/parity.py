#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-or-later
"""The comparison harness for one phase (design doc chunk 0.8, decision D17).

`Scripts/parity.sh --phase N` builds the reference (Reference/build.py) and runs only phase N's
captures and checks. Each phase adds a function to PHASES; nothing runs another phase's captures.

Phase 0 proves the reference is deterministic: `fakkded` plays the training map twice for 120 frames with the
clock stopped (sv_manualframes 1) and a fixed seed (sv_seed 1), and the two `statehash verbose` captures must be
identical byte for byte.

    python3 Reference/parity.py --phase 0 [--no-build]
"""
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import zipfile

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import build  # noqa: E402  (Reference/build.py, beside this file)

CAPTURES = HERE / 'captures'
LANGUAGES = ('enu', 'deu', 'fra', 'ita', 'esp', 'rus')
CAPTURED_PREFIXES = ('statehash ', 'stateentity ', 'stateplayer ', 'playerbytes ')


def release(fakk):
    """'windows', 'mac' or None, as FAKKTestSupport's RetailRelease decides.

    Both releases have pak0.pk3. Windows keeps the menus in pak1.pk3, in fakk or a language folder; the Mac
    release's one pak0.pk3 holds them (ui/main.urc).
    """
    if not zipfile.is_zipfile(fakk / 'pak0.pk3'):
        return None
    menus = [fakk / 'pak1.pk3'] + [fakk / language / 'pak1.pk3' for language in LANGUAGES]
    if any(zipfile.is_zipfile(pak) for pak in menus if pak.exists()):
        return 'windows'
    with zipfile.ZipFile(fakk / 'pak0.pk3') as pak0:
        return 'mac' if 'ui/main.urc' in pak0.namelist() else None


def game_folder():
    """The retail `fakk` folder, found as FAKKTestSupport's RetailData finds it."""
    override = os.environ.get('SWIFTFAKK2_DATA')
    if override:
        return Path(override)
    for ancestor in HERE.parents:
        candidate = ancestor / 'Heavy Metal - FAKK 2' / 'fakk'
        if (candidate / 'pak0.pk3').exists() and release(candidate):
            return candidate
    return HERE.parents[1] / 'Heavy Metal - FAKK 2' / 'fakk'


def run_reference(commands):
    """Runs fakkded with a fresh home folder and returns the captured lines of its output."""
    fakk = game_folder()
    if not (fakk / 'pak0.pk3').exists() or not release(fakk):
        sys.exit(f'parity.py: no Windows or Mac retail data at {fakk} (set SWIFTFAKK2_DATA to a fakk folder): '
                 'it needs pak0.pk3, and pak1.pk3 in fakk or a language folder unless pak0.pk3 holds the menus')
    engine, _ = build.binaries()
    with tempfile.TemporaryDirectory(prefix='swiftfakk2-parity-') as home:
        arguments = [str(engine), '+set', 'developer', '1', '+set', 'dedicated', '1',
                     '+set', 'fs_basepath', str(fakk.parent), '+set', 'fs_homepath', home, *commands, '+quit']
        output = subprocess.run(arguments, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, timeout=120,
                                cwd=home)
    if output.returncode != 0:
        sys.exit(f'parity.py: fakkded exited with status {output.returncode}:\n{output.stdout[-2000:]}')
    return [line for line in output.stdout.splitlines() if line.startswith(CAPTURED_PREFIXES)]


def phase_0():
    """T0.6: the same short session, run twice, gives identical captures."""
    session = ['+set', 'sv_manualframes', '1', '+set', 'sv_seed', '1', '+map', 'training',
               '+runframes', '120', '+statehash', 'verbose']
    folder = CAPTURES / 'phase0'
    shutil.rmtree(folder, ignore_errors=True)
    folder.mkdir(parents=True)
    runs = [run_reference(session) for _ in range(2)]
    for number, lines in enumerate(runs, start=1):
        (folder / f'run{number}.txt').write_text('\n'.join(lines) + '\n')
    if not runs[0] or not runs[0][-1].startswith('statehash '):
        sys.exit('parity.py: phase 0: the run printed no state hash')
    if runs[0] != runs[1]:
        differing = next(i for i, (a, b) in enumerate(zip(runs[0], runs[1])) if a != b)
        sys.exit(f'parity.py: phase 0: the two runs differ at line {differing + 1}: see {folder}')
    print(f'parity.py: phase 0 ({release(game_folder())} release): two runs gave identical captures, '
          f'{len(runs[0])} lines; {runs[0][-1]}')


PHASES = {0: phase_0}


def main(arguments):
    if '--phase' not in arguments:
        sys.exit(f'usage: parity.py --phase N [--no-build]; phases with captures: {sorted(PHASES)}')
    phase = int(arguments[arguments.index('--phase') + 1])
    if phase not in PHASES:
        sys.exit(f'parity.py: phase {phase} has no captures yet; phases with captures: {sorted(PHASES)}')
    if '--no-build' not in arguments:
        build.main([])
    PHASES[phase]()


if __name__ == '__main__':
    main(sys.argv[1:])
