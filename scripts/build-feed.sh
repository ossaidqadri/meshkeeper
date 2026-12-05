#!/bin/sh
# Turns the release's per-CPU apks into one signed apk repo per CPU. Needs apk-tools v3 (Alpine edge).
# Usage: scripts/build-feed.sh <dist> <out> <private-key> <public-key>
#   <dist> holds one folder per CPU, meshkeeper-<arch>/, each with meshkeeper-<ver>-r1-<arch>.apk and,
#   in the x86_64 one, the architecture independent luci-app-meshkeeper apk.
# Result: <out>/<arch>/{*.apk,packages.adb,meshkeeper.rsa.pub}, served as <feed>/<arch>/packages.adb.
set -eu
dist=$1 out=$2 key=$3 pub=$4
keys=$(mktemp -d)
cp "$pub" "$keys/meshkeeper.pub"
luci=$(find "$dist" -name 'luci-app-meshkeeper-*.apk' | head -n 1)
for d in "$dist"/meshkeeper-*/; do
	arch=$(basename "$d"); arch=${arch#meshkeeper-}
	mkdir -p "$out/$arch"
	for f in "$d"meshkeeper-*.apk; do
		cp "$f" "$out/$arch/$(basename "$f" ".apk" | sed "s/-$arch\$//").apk"
	done
	[ -z "$luci" ] || cp "$luci" "$out/$arch/"
	for f in "$out/$arch"/*.apk; do apk adbsign --allow-untrusted --sign-key "$key" "$f"; done
	apk --keys-dir "$keys" mkndx --sign-key "$key" --description "meshkeeper" -o "$out/$arch/packages.adb" "$out/$arch"/*.apk
	apk --keys-dir "$keys" verify "$out/$arch"/*.apk
	cp "$pub" "$out/$arch/meshkeeper.rsa.pub"
done
touch "$out/.nojekyll"
