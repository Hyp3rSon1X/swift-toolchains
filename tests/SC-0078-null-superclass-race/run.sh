#!/bin/bash
# Runs inside a throwaway container of the official image. Usage: run.sh <overlay-dir>
# SC-0078 (swiftlang/swift#95174): a program crashes at address 0 when two threads use the same generic class without a
# superclass for the first time. generate.sh prints a program with 400 such classes, each first used by four threads at once.
# About 1 to 4 of 100 runs crash with the official libswiftCore on 4 cores (measured 2026-12-28), so stock runs until it has
# crashed (at most 1500 runs; no crash at all fails the test, because it would prove nothing) and patched has to pass 1500 runs.
# Both libraries are tested: libswiftCore.so and, linked with -static-stdlib, libswiftCore.a.
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"; overlay="$1"; N="${SC0078_RUNS:-1500}"
W=$(mktemp -d); export SWIFT_BACKTRACE=enable=no
bash "$here/generate.sh" 400 > "$W/main.swift"
. "$here/loop.sh"
build() { swiftc -Onone $2 "$W/main.swift" -o "$W/$1" || { echo "build of $1 failed"; exit 1; }; }
bad=0
build dynamic ""; build static-stock -static-stdlib
loop "stock dynamic" 1 "$N" "$W/dynamic"; [ "$crashes" -gt 0 ] && [ "$other" = 0 ] || bad=1; s1=$crashes/$runs
loop "stock static" 1 "$N" "$W/static-stock"; [ "$crashes" -gt 0 ] && [ "$other" = 0 ] || bad=1; s2=$crashes/$runs
for f in usr/lib/swift/linux/libswiftCore.so usr/lib/swift_static/linux/libswiftCore.a; do
  cmp -s "$overlay/$f" "/$f" && { echo "$f is the stock library"; bad=1; }
  cp "$overlay/$f" "/$f" || exit 1
done
build static-patched -static-stdlib
loop "patched dynamic" 0 "$N" "$W/dynamic"; [ "$crashes" = 0 ] && [ "$other" = 0 ] || bad=1; p1=$crashes/$runs
loop "patched static" 0 "$N" "$W/static-patched"; [ "$crashes" = 0 ] && [ "$other" = 0 ] || bad=1; p2=$crashes/$runs
echo "SUMMARY $(uname -m) crashed runs: stock dynamic $s1, stock static $s2 (each must crash), patched dynamic $p1, patched static $p2 (must be 0)"
[ "$bad" = 0 ]
