#!/bin/sh
# Layout, size limits and tests. ./check.sh --fix lays the files out first.
# Needs SwiftLint: brew install swiftlint
set -e
cd "$(dirname "$0")"
[ "$1" = "--fix" ] && swift format --in-place --recursive Package.swift Sources Tests
swift format lint --strict --recursive Package.swift Sources Tests
swiftlint lint --strict --quiet
swift test --quiet
echo "All checks passed"
