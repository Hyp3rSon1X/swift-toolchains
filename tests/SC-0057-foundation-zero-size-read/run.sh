#!/bin/bash
# Runs inside a throwaway container of the official image. Usage: run.sh <overlay-dir>
# SC-0057: on Linux, swift-foundation's readBytesFromFile mis-reads files that report st_size 0 (/proc): a file longer
# than 4 KB came back with a count larger than its buffer, and a file delivered in short reads was cut off. The
# reproducer reads /proc/self/cmdline (6012 bytes with the long argument) and /proc/self/maps through Data(contentsOf:)
# and FileHandle.readToEnd(). The stock libraries must print WRONG LENGTH; if they print OK the image is no longer
# affected and this test fails loudly so the overlay can be reconsidered. The patched libraries (shared and static
# link) must print OK, and the two /proc/self/maps counts must agree (the file changes a little between two reads,
# so within 10%: the stock truncation is off by a factor of 2 or more).
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"; overlay="$1"
export DEBIAN_FRONTEND=noninteractive
arg="$(head -c 6000 /dev/zero | tr '\0' x)"
swiftc -O "$here/main.swift" -o /tmp/repro || exit 1
swiftc -O -static-stdlib "$here/main.swift" -o /tmp/repro-static || exit 1   # links /usr/lib/swift_static/linux/*.a

verdict() {  # verdict <label> <binary>: prints the output lines, sets v_ok (last line OK) and v_maps (maps counts agree)
  timeout 60 "$2" "$arg" > /tmp/out.txt 2>&1; v_rc=$?
  echo "$1: exit $v_rc"; sed "s/^/$1: /" /tmp/out.txt
  v_ok=0; [ "$(tail -1 /tmp/out.txt)" = OK ] && v_ok=1
  read -r h d < <(sed -n 's/^maps FileHandle \([0-9]*\) Data(contentsOf:) \([0-9]*\)$/\1 \2/p' /tmp/out.txt)
  v_maps=0
  if [ -n "${h:-}" ] && [ -n "${d:-}" ]; then
    big=$(( h > d ? h : d )); diff=$(( h > d ? h - d : d - h ))
    [ $(( diff * 10 )) -le "$big" ] && v_maps=1
  fi
}

stock_fail=0
verdict "stock" /tmp/repro
[ "$v_ok" = 0 ] || { echo "::error::stock libraries print OK: the image is no longer affected by SC-0057 (reconsider the overlay)"; stock_fail=1; }
verdict "stock static" /tmp/repro-static
[ "$v_ok" = 0 ] || { echo "::error::stock static libraries print OK: no longer affected"; stock_fail=1; }

cp "$overlay/usr/lib/swift/linux/libFoundationEssentials.so" /usr/lib/swift/linux/libFoundationEssentials.so
cp "$overlay/usr/lib/swift/linux/libFoundation.so" /usr/lib/swift/linux/libFoundation.so
cp "$overlay/usr/lib/swift_static/linux/libFoundationEssentials.a" /usr/lib/swift_static/linux/libFoundationEssentials.a
cp "$overlay/usr/lib/swift_static/linux/libFoundation.a" /usr/lib/swift_static/linux/libFoundation.a
swiftc -O -static-stdlib "$here/main.swift" -o /tmp/repro-static || exit 1
ldd /tmp/repro | grep -E 'libFoundation(Essentials)?\.so'
sha256sum /usr/lib/swift/linux/libFoundationEssentials.so "$overlay/usr/lib/swift/linux/libFoundationEssentials.so"

patched_fail=0
verdict "patched" /tmp/repro
{ [ "$v_ok" = 1 ] && [ "$v_maps" = 1 ]; } || { echo "::error::patched shared run not OK"; patched_fail=$((patched_fail+1)); }
verdict "patched static" /tmp/repro-static
{ [ "$v_ok" = 1 ] && [ "$v_maps" = 1 ]; } || { echo "::error::patched static run not OK"; patched_fail=$((patched_fail+1)); }

echo "SUMMARY sc0057 stock_unaffected=$stock_fail patched_failures=$patched_fail/2"
[ "$patched_fail" = 0 ] && [ "$stock_fail" = 0 ]
