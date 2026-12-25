#!/usr/bin/env bash
# Print the Git tree ID of the working tree as it is now, including staged,
# unstaged and untracked files. The index, files and refs are left alone.
#
#   snapshot.sh [directory]
#
# Compare two snapshots with: git diff <before> <after> [-- <paths>]
# Unlike `git status`, this shows further edits to a file that was already dirty.
# Ignored files are not covered. The snapshot is stored as unreferenced objects in
# the local repository, which Git eventually prunes.

set -euo pipefail

root=$(git -C "${1:-.}" rev-parse --show-toplevel)
cd "$root"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

index=$(git rev-parse --git-path index)
[ ! -f "$index" ] || cp "$index" "$tmp/index"
export GIT_INDEX_FILE="$tmp/index"
git add -A
git write-tree
