#!/bin/bash
# Runs inside a throwaway container of the official image. Usage: run.sh <overlay-dir>
# SC-0072: two closures in the same context got the same number and so the same symbol; the later one silently ran the
# body of the earlier one, or the compiler stopped with "function type mismatch".
#   macro.swift     a closure in the arguments of #expect, then another closure of the same type (swiftlang/swift#93626)
#   mismatch.swift  the same with differently lowered function types: compile error
#   twovars.swift   "var a = x ?? 1, b = x ?? 2" at type level (swiftlang/swift#94513)
# Fix: backports of swiftlang/swift#94291 and #95145 (in 6.5, not in any 6.4 release). Every case must fail with the
# stock compiler and pass with the patched one, at -Onone and -O. STOCK_ONLY=1 skips the swap.
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"; overlay="${1:-}"
FE=/usr/bin/swift-frontend
out=$(mktemp -d)
EXTRA=(${SC0072_FLAGS:--plugin-path /usr/lib/swift/host/plugins/testing})

run() { # <label> <case> <expected line> <opt>; 0 when it builds and prints exactly the expected line
  local exe="$out/$1-$2$4"
  if ! (cd "$here" && timeout 300 swiftc "$4" "${EXTRA[@]}" "$2.swift" -o "$exe") >"$exe.log" 2>&1; then
    echo "$1 $2 $4: FAIL build: $(grep -m1 "error" "$exe.log" | sed "s/.*error: //" | cut -c1-110)"; return 1
  fi
  local o; o=$(timeout 60 "$exe" 2>/dev/null | grep -aE "^(PICK|CONTAINS|VARS) ")
  if [ "$o" = "$3" ]; then echo "$1 $2 $4: pass ($o)"; return 0; fi
  echo "$1 $2 $4: FAIL printed \"$o\", expected \"$3\""; return 1
}
all() { # <label>; sets bad
  bad=0
  for m in -Onone -O; do
    run "$1" macro "PICK 2" $m || bad=$((bad+1))
    run "$1" mismatch "CONTAINS true" $m || bad=$((bad+1))
    run "$1" twovars "VARS 1 2 one two" $m || bad=$((bad+1))
  done
}

all stock; stock_bad=$bad
[ "$stock_bad" = 6 ] || echo "::warning::the stock compiler passes $((6-stock_bad)) of 6 SC-0072 cases; check whether it shipped the fixes"
if [ "${STOCK_ONLY:-0}" = 1 ]; then echo "SUMMARY stock_failures=$stock_bad/6 patched=skipped"; exit 0; fi

echo "stock frontend:   $("$FE" -version 2>&1 | head -1)"
install -m 0755 "$overlay/usr/bin/swift-frontend" "$FE"
echo "patched sha256: $(sha256sum "$FE" | cut -c1-16)"
all patched
echo "SUMMARY stock_failures=$stock_bad/6 patched_failures=$bad/6"
[ "$bad" = 0 ] && [ "$stock_bad" -gt 0 ]
