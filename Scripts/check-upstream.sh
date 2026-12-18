#!/bin/zsh
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Design doc chunk 0.6 and audit A0.2 (decision D3): the files forked from SwiftQuake3 are tracked in
# Docs/UPSTREAM.md, one table row each: | `file here` | `SwiftQuake3 file` | `commit` | kind | what changed |.
# The kind is `verbatim` (must equal SwiftQuake3's file at that commit) or `adapted` (changed here). Checks:
#
#   1. Every row names a file that exists here and in SwiftQuake3 at its commit.
#   2. A `verbatim` file has not been edited here.
#   3. A file that looks copied from SwiftQuake3 (five or more shared lines of 30 characters, at the same
#      path with FAKK read as Quake3) has a row.
#   4. Drift: SwiftQuake3 changed the file after the row's commit. Reported for review, and an error only
#      with --strict: port the change if it applies, then move the row's commit forward.
#
#   Scripts/check-upstream.sh [--strict] [--upstream DIR]   check; SwiftQuake3 is SWIFTQUAKE3_REPO, or
#                                                           Quake3_Mac/SwiftQuake3 beside this project
#   Scripts/check-upstream.sh --self-test                   prove the checks on a fixture (test T0.4)
set -euo pipefail
export CHECK_UPSTREAM_ROOT=${0:A:h:h}
exec python3 -I - "$@" <<'PYTHON'
import os, re, shutil, subprocess, sys, tempfile
from pathlib import Path

ROW = re.compile(r'^\|\s*`([^`]+)`\s*\|\s*`([^`]+)`\s*\|\s*`([0-9a-f]{7,40})`\s*\|\s*(verbatim|adapted)\s*\|')
EXCLUDED = ('.xcodeproj/', 'Docs/', 'Reference/build/', 'build/')
SHARED_LINES_FOR_A_FORK = 5


def git(repository, *arguments, binary=False):
    result = subprocess.run(['git', '-C', str(repository), *arguments], capture_output=True)
    if result.returncode != 0:
        return None
    return result.stdout if binary else result.stdout.decode()


def rows(root):
    """The table rows of Docs/UPSTREAM.md as (here, upstream path, commit, kind)."""
    table = root / 'Docs' / 'UPSTREAM.md'
    if not table.exists():
        return []
    return [match.groups() for match in map(ROW.match, table.read_text().splitlines()) if match]


def files_here(root):
    listed = git(root, 'ls-files', '-co', '--exclude-standard')
    names = listed.splitlines() if listed is not None else [
        str(path.relative_to(root)) for path in root.rglob('*') if path.is_file()]
    return [name for name in names if not any(part in name for part in EXCLUDED)]


def long_lines(data):
    return {line.strip() for line in data.decode(errors='replace').splitlines() if len(line.strip()) >= 30}


def check(root, upstream, strict):
    """Returns the problems found, as (is_error, message)."""
    problems = []
    table = rows(root)
    if git(upstream, 'rev-parse', '--git-dir') is None:
        return [(True, f'no SwiftQuake3 repository at {upstream} (set SWIFTQUAKE3_REPO)')]
    for here, there, commit, kind in table:
        mine = root / here
        original = git(upstream, 'show', f'{commit}:{there}', binary=True)
        if not mine.exists():
            problems.append((True, f'{here}: has a row but does not exist here'))
            continue
        if original is None:
            problems.append((True, f'{here}: its row names {there} at {commit}, which SwiftQuake3 does not have'))
            continue
        if kind == 'verbatim' and mine.read_bytes() != original:
            problems.append((True, f'{here}: edited here, but its row says verbatim (make it adapted and say what changed)'))
        current = git(upstream, 'show', f'HEAD:{there}', binary=True)
        if current != original:
            problems.append((strict, f'{here}: SwiftQuake3 changed {there} after {commit}: review, port, move the commit'))
    listed = {here for here, *_ in table}
    commits = sorted({commit for *_, commit, _ in table}) or [git(upstream, 'rev-parse', 'HEAD').strip()]
    for name in files_here(root):
        if name in listed:
            continue
        candidate = name.replace('SwiftFAKK2', 'SwiftQuake3').replace('FAKK', 'Quake3')
        mine = long_lines((root / name).read_bytes())
        for commit in commits:
            original = git(upstream, 'show', f'{commit}:{candidate}', binary=True)
            if original is not None and len(mine & long_lines(original)) >= SHARED_LINES_FOR_A_FORK:
                problems.append((True, f'{name}: looks forked from SwiftQuake3 {candidate} but has no UPSTREAM.md row'))
                break
    return problems


def report(problems):
    for is_error, message in problems:
        print(f'check-upstream.sh: {"error" if is_error else "drift"}: {message}', file=sys.stderr)
    return any(is_error for is_error, _ in problems)


def make_fixture(work):
    """Builds an upstream repository with two files and a fork that copies one of them, listed as verbatim."""
    upstream, fork = work / 'upstream', work / 'fork'
    lines = ''.join(f'echo "line {i} of a script long enough to count as shared"\n' for i in range(8))
    for path, text in [('Scripts/tool.sh', lines), ('Engine/Quake3Thing.swift', '// ' + lines)]:
        (upstream / path).parent.mkdir(parents=True, exist_ok=True)
        (upstream / path).write_text(text)
    subprocess.run(['git', 'init', '-q', str(upstream)], check=True)
    git(upstream, '-c', 'user.name=f', '-c', 'user.email=f@example.invalid', 'add', '-A')
    git(upstream, '-c', 'user.name=f', '-c', 'user.email=f@example.invalid', 'commit', '-qm', 'base')
    commit = git(upstream, 'rev-parse', '--short', 'HEAD').strip()
    (fork / 'Docs').mkdir(parents=True)
    (fork / 'Scripts').mkdir()
    shutil.copy(upstream / 'Scripts/tool.sh', fork / 'Scripts/tool.sh')
    (fork / 'Docs/UPSTREAM.md').write_text(f'| `Scripts/tool.sh` | `Scripts/tool.sh` | `{commit}` | verbatim | Nothing |\n')
    return upstream, fork


def self_test():
    """T0.4: an edited verbatim file, an unlisted copy and upstream drift are each reported."""
    work = Path(tempfile.mkdtemp())
    try:
        upstream, fork = make_fixture(work)

        def expect(found, wanted, what):
            messages = [message for _, message in found]
            if (not any(wanted in message for message in messages)) if wanted else messages:
                sys.exit(f'self-test: {what}: expected {wanted or "nothing"}, found {messages}')

        expect(check(fork, upstream, False), None, 'a clean fork')
        with open(fork / 'Scripts/tool.sh', 'a') as edited:
            edited.write('echo edited\n')
        found = check(fork, upstream, False)
        expect(found, 'Scripts/tool.sh: edited here', 'an edited verbatim file')
        edited_report = [message for _, message in found][0]
        shutil.copy(upstream / 'Scripts/tool.sh', fork / 'Scripts/tool.sh')
        (fork / 'Engine').mkdir()
        shutil.copy(upstream / 'Engine/Quake3Thing.swift', fork / 'Engine/FAKKThing.swift')
        expect(check(fork, upstream, False), 'Engine/FAKKThing.swift: looks forked', 'an unlisted copy')
        (fork / 'Engine/FAKKThing.swift').unlink()
        with open(upstream / 'Scripts/tool.sh', 'a') as changed:
            changed.write('echo fixed upstream\n')
        git(upstream, '-c', 'user.name=f', '-c', 'user.email=f@example.invalid', 'commit', '-qam', 'fix')
        drift = check(fork, upstream, False)
        expect(drift, 'SwiftQuake3 changed Scripts/tool.sh', 'upstream drift')
        if any(is_error for is_error, _ in drift) or not all(e for e, _ in check(fork, upstream, True)):
            sys.exit('self-test: drift must be an error only with --strict')
        print(f'check-upstream.sh: self-test passed (T0.4): {edited_report}')
    finally:
        shutil.rmtree(work)


arguments = sys.argv[1:]
if '--self-test' in arguments:
    self_test()
    sys.exit(0)
root = Path(os.environ['CHECK_UPSTREAM_ROOT'])
upstream = Path(os.environ.get('SWIFTQUAKE3_REPO', root.parents[1] / 'Quake3_Mac' / 'SwiftQuake3'))
if '--upstream' in arguments:
    upstream = Path(arguments[arguments.index('--upstream') + 1])
problems = check(root, upstream, '--strict' in arguments)
if report(problems):
    sys.exit(1)
print(f'check-upstream.sh: {len(rows(root))} forked files tracked, '
      f'{sum(1 for e, _ in problems if not e)} changed upstream since their commit.')
PYTHON
