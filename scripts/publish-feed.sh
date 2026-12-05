#!/bin/sh
# Usage: scripts/publish-feed.sh <tag>   e.g. v0.2.4
# Signs a release's apks on this machine and force-pushes the feed to gh-pages (one repo per CPU:
# <feed>/<arch>/packages.adb). Key: $MESHKEEPER_SIGNING_KEY or ~/.config/meshkeeper/apk-signing.rsa.
# Runs apk-tools v3 in Alpine edge with Apple `container` (or MESHKEEPER_CONTAINER=docker|podman).
set -eu
cd "$(dirname "$0")/.."
tag=${1:?usage: scripts/publish-feed.sh vX.Y.Z}
key=${MESHKEEPER_SIGNING_KEY:-$HOME/.config/meshkeeper/apk-signing.rsa}
ctr=${MESHKEEPER_CONTAINER:-container}
[ -f "$key" ] || { echo "signing key not found: $key" >&2; exit 1; }
work=$(mktemp -d)
trap 'rm -rf "$work"; [ "$ctr" != container ] || { container builder stop; container system stop; } >/dev/null 2>&1 || true' EXIT
[ "$ctr" != container ] || container system start
# A folder per CPU, as the release job lays them out; the LuCI apk rides along in x86_64.
repo=$(git remote get-url origin | sed 's#.*github.com[:/]##; s#\.git$##')
gh release view "$tag" -R "$repo" --json assets --jq '.assets[].name' | while read -r a; do
	case $a in
		luci-app-*) d=meshkeeper-x86_64 ;;
		meshkeeper-*-r1-*.apk) d=meshkeeper-${a#meshkeeper-*-r1-}; d=${d%.apk} ;;
		*) continue ;;
	esac
	mkdir -p "$work/dist/$d"
	gh release download "$tag" -R "$repo" -p "$a" -D "$work/dist/$d"
done
mkdir "$work/keys"
cp "$key" "$work/keys/k.key"
"$ctr" run --rm -v "$PWD/scripts:/s:ro" -v "$PWD/feed:/f:ro" -v "$work:/w" alpine:edge sh -ec \
	'apk add --no-cache apk-tools >/dev/null && sh /s/build-feed.sh /w/dist /w/out /w/keys/k.key /f/meshkeeper.rsa.pub'
rm -f "$work/keys/k.key"
git -C "$work/out" init -q -b gh-pages
git -C "$work/out" add -A
git -C "$work/out" -c user.name="$(git config user.name)" -c user.email="$(git config user.email)" commit -qm "feed $tag"
git -C "$work/out" push -qf "$(git remote get-url origin)" gh-pages
echo "published feed for $tag"
