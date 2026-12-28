#!/bin/sh
# Layout, size limits, names, tests, and whether the app builds. Scripts/check.sh --fix lays the files out first.
# Needs SwiftLint and Ruff: brew install swiftlint ruff
set -e
cd "$(dirname "$0")/.."
command -v ruff >/dev/null || ruff() { uvx ruff "$@"; }
if [ "$1" = "--fix" ]; then
    swift format --in-place --recursive Package.swift Sources Tests
    ruff format --quiet Artwork
fi
swift format lint --strict --recursive Package.swift Sources Tests
swiftlint lint --strict --quiet
ruff format --quiet --check Artwork
ruff check --quiet Artwork
swift test --quiet
# The tests go through the package manager, the app does not.
Scripts/build.sh "$(mktemp -d)" >/dev/null
echo "All checks passed"
