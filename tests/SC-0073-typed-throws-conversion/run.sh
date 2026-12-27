#!/bin/bash
# Runs inside a throwaway container of the official image. Usage: run.sh <overlay-dir>
# SC-0073: the compiler crashed in SILGen when a do-catch passes a typed error on as a different error type.
#   valid.swift   the error is erased to "any P" or upcast to its base class (upstream's own test, swiftlang/swift#88948)
#   mapped.swift  "catch let e as Inner" in a function that throws an unrelated type (swiftlang/swift#92215)
#   isolated.swift  guard, passes with stock too: a cast that Sema trusts but that fails at run time must still rethrow
# Fix: backport of #88948 (in 6.5, not in any 6.4 release) plus our own commit for the second case (not upstream).
# All must build and print the expected lines, at -Onone and -O. STOCK_ONLY=1 skips the swap.
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"; overlay="${1:-}"; FE=/usr/bin/swift-frontend
export SWIFT_BACKTRACE=enable=no; out=$(mktemp -d)
want() { case $1 in
  valid) echo "erased: from concrete|upcast: sub|composed: from tagged|marker: SendableConcreteError|" ;;
  isolated) echo "isolated rethrown E|isolated rethrown E|" ;;
  mapped) echo "mapped x|agent n|object 8|" ;;
esac; }
all() { # <label>; sets bad
  bad=0; local c m o log
  for c in valid mapped isolated; do for m in -Onone -O; do
    log="$out/$1-$c$m"
    if timeout 300 swiftc $m -swift-version 6 "$here/$c.swift" -o "$log.exe" >"$log.log" 2>&1; then
      o=$(timeout 60 "$log.exe" 2>&1 | tr '\n' '|')
      if [ "$o" = "$(want $c)" ]; then echo "$1 $c $m: pass"; else echo "$1 $c $m: FAIL printed $o"; bad=$((bad+1)); fi
    else echo "$1 $c $m: FAIL build: $(grep -m1 -oE 'Assertion failed.*|error: .*' "$log.log" | cut -c1-120)"; bad=$((bad+1)); fi
  done; done
}
all stock; stock_bad=$bad
if [ "${STOCK_ONLY:-0}" = 1 ]; then echo "SUMMARY stock_failures=$stock_bad/6 patched=skipped"; exit 0; fi
install -m 0755 "$overlay/usr/bin/swift-frontend" "$FE"
all patched
echo "SUMMARY stock_failures=$stock_bad/6 patched_failures=$bad/6"
[ "$bad" = 0 ] && [ "$stock_bad" -gt 0 ]
