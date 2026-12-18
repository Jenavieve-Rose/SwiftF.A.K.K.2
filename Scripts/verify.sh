#!/bin/zsh
# SPDX-License-Identifier: GPL-2.0-or-later
#
# The phase gate's one command (design doc chunk 0.5): lint, check imports against the Apple-only allow-list,
# check the forks against SwiftQuake3, check that no target skips tests, check the Xcode project is current,
# build Debug and Release for arm64 from nothing with no warnings, then test the phase's work only: the suites
# in the test files added or changed since the last `Phase N:` commit (Scripts/phase-tests.sh), once optimised
# with Metal validation and once under Thread Sanitizer. Any failure stops the script with a non-zero status.
#
#   Scripts/verify.sh               the phase's tests (decision D17: each phase tests only what it completed)
#   Scripts/verify.sh --since REV   the tests changed since REV instead of the last phase commit
#   Scripts/verify.sh --all         every test, and the apps' Release builds; only when the owner asks
#   Scripts/verify.sh --long        also run tests tagged .long; only when the owner asks
#
# Retail-data tests run when SWIFTFAKK2_DATA or "Heavy Metal - FAKK 2/fakk" above the project holds the Windows
# release (pak0.pk3, and pak1.pk3 in fakk or a language folder) or the Mac release (one pak0.pk3 holding the
# menus); otherwise they are skipped, which the summary reports.
set -euo pipefail

root=${0:A:h:h}
cd "$root"
build_root="$root/build/verify"
derived_data="$build_root/DerivedData"
destination='platform=macOS,arch=arm64'
# Always from nothing: an incremental build doesn't repeat the warnings of files it doesn't compile again.
rm -rf "$build_root"
mkdir -p "$build_root"

scope=phase
since=()
long=0
while (( $# )); do
    case $1 in
        --all) scope=all ;;
        --long) long=1 ;;
        --since) since=(--since "$2"); shift ;;
        *) print "verify.sh: unknown option $1" >&2; exit 2 ;;
    esac
    shift
done
(( long )) && export SWIFTFAKK2_LONG=1 || unset SWIFTFAKK2_LONG

step() { print -P "\n%B==> $1%b" }

# Runs a build and fails if it prints a warning. Some Swift diagnostics stay warnings even when the
# package treats all of them as errors.
build() {
    "$@" 2>&1 | tee "$build_root/build.log"
    if grep -q 'warning: ' "$build_root/build.log"; then
        print "The build has warnings." >&2
        exit 1
    fi
}

step "Lint (swift-format --strict)"
swift format lint --strict --recursive Engine/Package.swift Engine/Sources Engine/Tests App Editor

step "Imports are Apple frameworks only"
Scripts/check-imports.sh --self-test
Scripts/check-imports.sh

step "Forked files match Docs/UPSTREAM.md"
Scripts/check-upstream.sh --self-test
Scripts/check-upstream.sh

step "No target skips tests"
Scripts/check-test-targets.sh

step "Xcode project matches project.yml"
# XcodeGen writes paths relative to the project, so regenerate in place against a saved copy.
committed="$build_root/committed-project"
rm -rf "$committed" && cp -R SwiftFAKK2.xcodeproj "$committed"
xcodegen generate --quiet --spec project.yml
if ! diff -r -q "$committed" SwiftFAKK2.xcodeproj -x xcuserdata -x project.xcworkspace; then
    rm -rf SwiftFAKK2.xcodeproj && mv "$committed" SwiftFAKK2.xcodeproj
    print "SwiftFAKK2.xcodeproj is stale: run 'xcodegen generate' and commit the result." >&2
    exit 1
fi

step "The phase's tests"
Scripts/phase-tests.sh --self-test
filter=()
if [[ $scope == phase ]]; then
    suites=(${(f)"$(Scripts/phase-tests.sh $since)"})
    if (( ${#suites} == 0 )); then
        print "No test file changed since the last phase commit: only the checks and builds run."
    else
        filter=(--filter "\\.(${(j:|:)suites})/")
        print "Phase tests: ${(j:, :)suites}"
    fi
fi

step "Engine package build and tests (debug, arm64)"
build swift build --package-path Engine --arch arm64 --build-tests --scratch-path "$build_root/swiftpm-debug"

step "Engine package build and tests (release, arm64)"
# -enable-testing lets the optimised tests reach internal declarations; the same build gives fakktool.
build swift build --package-path Engine --configuration release --arch arm64 -Xswiftc -enable-testing --build-tests \
    --scratch-path "$build_root/swiftpm-release"

step "fakktool runs"
tool_directory=$(swift build --package-path Engine --configuration release --arch arm64 -Xswiftc -enable-testing \
    --scratch-path "$build_root/swiftpm-release" --show-bin-path)
tool_banner=$("$tool_directory/fakktool")
print "$tool_banner"
[[ $tool_banner == "SwiftF.A.K.K.2 0.1.0" ]]

configurations=(Debug)
[[ $scope == all ]] && configurations+=(Release)
for configuration in $configurations; do
    for scheme in SwiftFAKK2 FAKKEditor; do
        step "$scheme app build ($configuration, arm64)"
        build xcodebuild -quiet -project SwiftFAKK2.xcodeproj -scheme "$scheme" -configuration "$configuration" \
            -destination "$destination" -derivedDataPath "$derived_data" build
    done
done

package_log="$build_root/package-tests.log"
if [[ $scope == all || ${#filter} -gt 0 ]]; then
    step "Engine package tests, optimised, with Metal API and shader validation"
    MTL_DEBUG_LAYER=1 MTL_SHADER_VALIDATION=1 swift test --package-path Engine --configuration release --arch arm64 \
        -Xswiftc -enable-testing --scratch-path "$build_root/swiftpm-release" --skip-build $filter 2>&1 | tee "$package_log"

    step "Engine package tests under Thread Sanitizer, optimised"
    # Every phase gate runs its tests once with data-race detection (SwiftQuake3's D-11).
    swift test --package-path Engine --configuration release --arch arm64 -Xswiftc -enable-testing \
        --scratch-path "$build_root/swiftpm-thread-sanitizer" --sanitize=thread $filter
fi

step "Summary"
if [[ -f $package_log ]]; then
    grep -E 'Test run with' "$package_log" || true
    print "Skipped package tests: $(grep -c '" skipped' "$package_log" || true)"
fi
print "verify.sh ($scope${SWIFTFAKK2_LONG:+, long}): all steps passed."
