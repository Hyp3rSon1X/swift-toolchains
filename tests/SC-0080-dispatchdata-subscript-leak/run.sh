#!/bin/bash
# Runs inside a throwaway container of the official image. Usage: run.sh <overlay-dir>
# SC-0080: DispatchData's subscript never gave its buffer back on Linux (swift-build's own process grew by the size of every message).
# Dynamically and statically linked; stock must leak, patched must not. The stock program must also run clean with the patched library.
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"; overlay="$1"; bad=0
swiftc -O -swift-version 6 "$here/main.swift" -o /tmp/leak-dyn && swiftc -O -swift-version 6 -static-stdlib "$here/main.swift" -o /tmp/leak-static-stock || exit 1
run() { timeout 60 "$2" > /tmp/leak.txt 2>&1; rc=$?; leaks=$(sed -n 's/^RESULT leaks=//p' /tmp/leak.txt); echo "$1: exit $rc, ${leaks:-no result} of $(grep -cE '^(ok  |LEAK) ' /tmp/leak.txt) cases leak"; }
run "stock dynamic" /tmp/leak-dyn;          [ "$rc" = 1 ] && [ "${leaks:-0}" = 7 ] || { cat /tmp/leak.txt; bad=1; }
run "stock static" /tmp/leak-static-stock;  [ "$rc" = 1 ] && [ "${leaks:-0}" = 7 ] || { cat /tmp/leak.txt; bad=1; }
for f in usr/lib/swift/linux/libdispatch.so usr/lib/swift/linux/libswiftDispatch.so usr/lib/swift_static/linux/libdispatch.a usr/lib/swift_static/linux/libswiftDispatch.a; do
  cp "$overlay/$f" "/$f" || exit 1
done
swiftc -O -swift-version 6 -static-stdlib "$here/main.swift" -o /tmp/leak-static-patched || exit 1
run "patched dynamic" /tmp/leak-dyn;        [ "$rc" = 0 ] && [ "${leaks:-1}" = 0 ] || { cat /tmp/leak.txt; bad=1; }
run "patched static" /tmp/leak-static-patched; [ "$rc" = 0 ] && [ "${leaks:-1}" = 0 ] || { cat /tmp/leak.txt; bad=1; }
echo "SUMMARY SC-0080: $([ "$bad" = 0 ] && echo "stock leaks, patched frees every buffer" || echo FAILED)"
[ "$bad" = 0 ]
