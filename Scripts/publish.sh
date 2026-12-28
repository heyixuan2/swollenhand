#!/bin/sh
# Pushes main, and with it the branch zh: the same files, but the home page of the repository is in Chinese.
# GitHub shows README.md and cannot switch languages, so each language has a branch to be shown on.
#
# zh is always one commit on top of main and is made anew every time. Never commit to it.
set -e
cd "$(dirname "$0")/.."
GIT_INDEX_FILE="$(mktemp -d)/index"
export GIT_INDEX_FILE
git read-tree main
git update-index --cacheinfo "100644,$(git rev-parse main:README.zh-CN.md),README.md"
git update-index --force-remove README.zh-CN.md
zh=$(git commit-tree "$(git write-tree)" -p main -m "Show the README in Chinese")
git push origin main "+$zh:refs/heads/zh"
