#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-or-later
"""Build the comparison reference for arm64 (design doc chunk 0.8).

The pinned commit of the reference source (Reference/reference.commit) is exported with `git archive` into
Reference/build/source, patched with Reference/patches/*.patch in name order, and built with CMake and
Ninja: the headless engine `fakkded` and Ritual's game module `fgame`, both compiled with
-ffp-contract=off so fused multiply-add cannot hide floating-point differences (decision D11).

The reference repository is only read: nothing is written to it, and the patches are never committed
there. Nothing built here is linked into, or copied into, the port.

    python3 Reference/build.py            build, or do nothing if the build is current
    python3 Reference/build.py --clean    remove Reference/build first
"""
import hashlib
import os
from pathlib import Path
import shutil
import subprocess
import sys

HERE = Path(__file__).resolve().parent
BUILD = HERE / 'build'
SOURCE = BUILD / 'source'
CMAKE_BUILD = BUILD / 'cmake'
STAMP = BUILD / 'source.stamp'
TARGETS = ['fakkded', 'fgame']
CMAKE_OPTIONS = {
    'CMAKE_BUILD_TYPE': 'Release',
    'CMAKE_OSX_ARCHITECTURES': 'arm64',
    'CMAKE_C_FLAGS': '-ffp-contract=off',
    'CMAKE_CXX_FLAGS': '-ffp-contract=off',
    'FAKK2_BUILD_TESTS': 'OFF',   # the oracle's own suites never run here (owner's rule)
    'FAKK2_BUILD_SDL': 'OFF',     # fakkded needs no window, input or audio device
    'FAKK2_BUILD_PHASE': 'OFF',
}
FUSED_MULTIPLY_ADD = ('fmadd', 'fmsub', 'fnmadd', 'fnmsub')


def reference_repository():
    """The reference source's git repository: SWIFTFAKK2_REFERENCE, or `reference` beside this project."""
    override = os.environ.get('SWIFTFAKK2_REFERENCE')
    return Path(override).resolve() if override else HERE.parents[1] / 'reference'


def pinned_commit():
    """The full hash of the commit the reference is built from."""
    return (HERE / 'reference.commit').read_text().strip()


def patches():
    """The reference-only patches, in the order they are applied."""
    return sorted((HERE / 'patches').glob('*.patch'))


def source_stamp():
    """One SHA-256 over the pinned commit and every patch, so a change to either rebuilds the source."""
    digest = hashlib.sha256(pinned_commit().encode())
    for patch in patches():
        digest.update(patch.name.encode() + b'\0' + patch.read_bytes())
    return digest.hexdigest()


def export_source():
    """Exports the pinned commit into Reference/build/source and applies the patches."""
    repository = reference_repository()
    if not (repository / '.git').exists():
        sys.exit(f'build.py: no reference repository at {repository} (set SWIFTFAKK2_REFERENCE)')
    shutil.rmtree(BUILD, ignore_errors=True)
    SOURCE.mkdir(parents=True)
    archive = subprocess.run(['git', '-C', str(repository), 'archive', '--format=tar', pinned_commit()],
                             check=True, capture_output=True).stdout
    subprocess.run(['tar', '-x', '-C', str(SOURCE)], input=archive, check=True)
    for patch in patches():
        print(f'build.py: applying {patch.name}')
        subprocess.run(['git', 'apply', '--unsafe-paths', f'--directory={SOURCE}', str(patch)], check=True,
                       cwd=SOURCE)
    STAMP.write_text(source_stamp() + '\n')


def build():
    """Configures and builds the reference targets with CMake and Ninja."""
    options = [f'-D{key}={value}' for key, value in CMAKE_OPTIONS.items()]
    subprocess.run(['cmake', '-S', str(SOURCE), '-B', str(CMAKE_BUILD), '-G', 'Ninja', *options], check=True,
                   stdout=subprocess.DEVNULL)
    subprocess.run(['cmake', '--build', str(CMAKE_BUILD), '--target', *TARGETS], check=True)


def binaries():
    """The built engine and game module."""
    return CMAKE_BUILD / 'fakkded', CMAKE_BUILD / 'fgame.dylib'


def check_no_fused_multiply_add():
    """Fails if the game module contains a fused multiply-add instruction (-ffp-contract=off must hold)."""
    _, game = binaries()
    listing = subprocess.run(['otool', '-tV', str(game)], check=True, capture_output=True, text=True).stdout
    fused = [line for line in listing.splitlines() if any(f'\t{op}\t' in line for op in FUSED_MULTIPLY_ADD)]
    if fused:
        sys.exit(f'build.py: {game.name} has {len(fused)} fused multiply-add instructions, first: {fused[0]}')
    print(f'build.py: {game.name} has no fused multiply-add instructions')


def main(arguments):
    if '--clean' in arguments:
        shutil.rmtree(BUILD, ignore_errors=True)
    if not STAMP.exists() or STAMP.read_text().strip() != source_stamp():
        export_source()
    build()
    check_no_fused_multiply_add()
    for binary in binaries():
        if not binary.exists():
            sys.exit(f'build.py: {binary} was not built')
    print(f'build.py: reference built from {pinned_commit()[:7]} with {len(patches())} patches')


if __name__ == '__main__':
    main(sys.argv[1:])
