#!/bin/bash
# Runs inside a throwaway container of the official image. Usage: run.sh <overlay-dir>
# SC-0077: with -O, casting a caught error back to its concrete type after an early exit copied the error and never released the copy
# on the early exit. Mostly the compiler stopped with "Found a leak due to a consuming post-dominance failure"; in some forms it
# compiled and the program leaked the error's payload.
#   crash.swift  guard let ... = boxed as? Failure    leak.swift  the cast goes into an Any argument    task.swift  swiftlang/swift#94770
# Fix: backport of upstream ea991e72f57 (main only). "live" counts payload objects and must stay 0. STOCK_ONLY=1 skips the swap.
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"; overlay="${1:-}"; FE=/usr/bin/swift-frontend
export SWIFT_BACKTRACE=enable=no; out=$(mktemp -d)
t="closed by the other side, long enough for the heap live 0|early exit live 0|"; want="$t$t"
all() { # <label>; sets bad
  bad=0; local c m o log
  for c in crash leak task; do for m in -Onone -O; do log="$out/$1-$c$m"; kind="-o $log.exe"; [ $c = task ] && kind="-emit-object -o $log.o"
    if timeout 300 swiftc $m -wmo -swift-version 6 -parse-as-library -module-name Sample "$here/$c.swift" $kind >"$log.log" 2>&1; then
      o=$want; [ $c = task ] || o=$(timeout 60 "$log.exe" 2>&1 | tr '\n' '|')
      if [ "$o" = "$want" ]; then echo "$1 $c $m: pass"; else echo "$1 $c $m: FAIL printed $o"; bad=$((bad+1)); fi
    else echo "$1 $c $m: FAIL build: $(grep -m1 -oE 'Found a leak.*|Found over consume.*|error: .*' "$log.log" | cut -c1-120)"; bad=$((bad+1)); fi
  done; done
}
all stock; stock_bad=$bad
if [ "${STOCK_ONLY:-0}" = 1 ]; then echo "SUMMARY stock_failures=$stock_bad/6 patched=skipped"; exit 0; fi
install -m 0755 "$overlay/usr/bin/swift-frontend" "$FE"
all patched
echo "SUMMARY stock_failures=$stock_bad/6 patched_failures=$bad/6"
[ "$bad" = 0 ] && [ "$stock_bad" -gt 0 ]
