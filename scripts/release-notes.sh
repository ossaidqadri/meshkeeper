#!/bin/sh
# Usage: scripts/release-notes.sh <tag> [install-line]   -> release notes on stdout
# Built from the commit subjects since the previous tag, grouped by conventional-commit type.
# GitHub's own notes list only PRs, and this repo pushes straight to main, so they come out empty.
set -eu
tag=$1
prev=$(git describe --tags --abbrev=0 --match 'v*' "$tag^" 2>/dev/null || true)
range=${prev:+$prev..}$tag
repo=$(git remote get-url origin | sed 's#.*github.com[:/]##; s#\.git$##')

section() { # title, type-regex
	git log --no-merges --format=%s "$range" | grep -E "^($2)(\([^)]*\))?(\[[^]]*\])?!?: " \
		| sed -E 's/^[a-z]+(\([^)]*\))?(\[[^]]*\])?!?: //' | awk -v t="$1" 'NR==1{print "### " t "\n"} {print "- " toupper(substr($0,1,1)) substr($0,2)} END{if(NR) print ""}'
}
section "New" "feat"
section "Fixed" "fix"
section "Faster and smaller" "perf"
[ -z "${2:-}" ] || printf '%s\n\n' "$2"
[ -z "$prev" ] || printf '**Full changelog:** https://github.com/%s/compare/%s...%s\n' "$repo" "$prev" "$tag"
