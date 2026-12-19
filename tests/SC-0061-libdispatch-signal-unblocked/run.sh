#!/bin/bash
# Runs inside a throwaway container of the official image. Usage: run.sh <overlay-dir>
# SC-0061: a signal source for SIGPIPE or SIGPROF (signals libdispatch leaves unblocked on its threads) wedged the
# manager thread at 100% CPU on Linux once the signal arrived: the source never fired and no timer ran again. Cases:
# SIGPIPE from a write to a closed pipe on a dispatch worker, SIGPIPE by kill, SIGPROF by kill (one process each).
# Stock run informational (the cases should fail); patched run must pass all three cases in 3 runs.
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"; overlay="$1"
swiftc -O "$here/sigpipe.swift" -o /tmp/sigpipe || exit 1
# Prints "<label> <case>: ..." lines; returns the number of failed cases.
run() {
  local failed=0 c rc
  for c in write kill prof; do
    timeout 30 /tmp/sigpipe "$c" > /tmp/sigpipe.out 2>&1; rc=$?
    sed "s/^/$1 /" /tmp/sigpipe.out
    [ "$rc" = 0 ] || { echo "$1 $c: exit $rc"; failed=$((failed+1)); }
  done
  return "$failed"
}
run stock; stock_failed=$?
[ "$stock_failed" -gt 0 ] || echo "::warning::stock libdispatch passed every case; the test proves less on this runner"

cp "$overlay/usr/lib/swift/linux/libdispatch.so" /usr/lib/swift/linux/libdispatch.so
ldd /tmp/sigpipe | grep libdispatch
patched_fail=0
for i in 1 2 3; do
  run "patched$i" || patched_fail=$((patched_fail+1))
done
echo "SUMMARY stock_failed_cases=$stock_failed/3 patched_failed_runs=$patched_fail/3 (every case must pass when patched)"
[ "$patched_fail" = 0 ]
