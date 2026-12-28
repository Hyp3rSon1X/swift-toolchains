#!/bin/bash
# Runs inside a throwaway container of the official image. Usage: run.sh <overlay-dir>
# SC-0076: -O stopped with "Found a leak due to a consuming post-dominance failure" (reported by CopyPropagation). SimplifyCFG had
# replaced the payload of an already known switch_enum by the operand of the enum instruction, although the enum still owned it.
# Fix: backport of swiftlang/swift#89872 (main; the 6.4 backport #89952 is still open). STOCK_ONLY=1 skips the swap.
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"; overlay="${1:-}"; FE=/usr/bin/swift-frontend
export SWIFT_BACKTRACE=enable=no; out=$(mktemp -d)
want="a the id of the first file, long enough for the heap 100644|b the id of the second file, long enough for the heap 100600|c an older id, also long enough for the heap 100755|"
all() { # <label>; sets bad
  bad=0; local m o log
  for m in -Onone -O; do log="$out/$1$m"
    if timeout 300 swiftc $m -wmo -swift-version 6 -parse-as-library -module-name Sample "$here/guard.swift" -o "$log.exe" >"$log.log" 2>&1; then
      o=$(timeout 60 "$log.exe" 2>&1 | tr '\n' '|')
      if [ "$o" = "$want" ]; then echo "$1 guard $m: pass"; else echo "$1 guard $m: FAIL printed $o"; bad=$((bad+1)); fi
    else echo "$1 guard $m: FAIL build: $(grep -m1 -oE 'Found a leak.*|Found over consume.*|error: .*' "$log.log" | cut -c1-120)"; bad=$((bad+1)); fi
  done
}
all stock; stock_bad=$bad
if [ "${STOCK_ONLY:-0}" = 1 ]; then echo "SUMMARY stock_failures=$stock_bad/2 patched=skipped"; exit 0; fi
install -m 0755 "$overlay/usr/bin/swift-frontend" "$FE"
all patched
echo "SUMMARY stock_failures=$stock_bad/2 patched_failures=$bad/2"
[ "$bad" = 0 ] && [ "$stock_bad" -gt 0 ]
