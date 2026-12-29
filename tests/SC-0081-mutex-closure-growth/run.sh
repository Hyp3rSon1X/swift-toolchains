#!/bin/bash
# Runs inside a throwaway container of the official image. Usage: run.sh <overlay-dir>
# SC-0081: every access to a closure stored directly in a Mutex (or another generic container that passes it inout) wrapped it in two
# more thunks, also when it was only read. Calls became slower and slower until the stack overflowed (swiftlang/swift#91348).
#   growth.swift     seven forms of reading, each must keep the stack depth constant
#   semantics.swift  changes must still be stored, nothing may leak
# Fix: backport of the open upstream PR swiftlang/swift#91770 and our follow-up commit. STOCK_ONLY=1 skips the swap.
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"; overlay="${1:-}"; FE=/usr/bin/swift-frontend
export SWIFT_BACKTRACE=enable=no; out=$(mktemp -d)
all() { # <label>; sets grow (forms that grow, of 14) and bad (anything else that is wrong)
  grow=0; bad=0; local m f o n
  for m in -Onone -O; do for f in growth semantics; do
    if ! swiftc $m -swift-version 6 -parse-as-library -module-name Sample ${SC0081_FLAGS:-} -Xfrontend -sil-verify-all "$here/$f.swift" -o "$out/$f" >"$out/log" 2>&1; then
      echo "$1 $f $m: FAIL build: $(grep -m1 'error:' "$out/log" | cut -c1-160)"; bad=$((bad+1)); continue; fi
    o=$(timeout 60 "$out/$f" 2>&1); rc=$?
    if [ $f = growth ]; then
      n=$(grep -c ': grows$' <<<"$o"); grow=$((grow+n)); echo "$1 growth $m: exit $rc, $n of 7 forms grow"
      [ "$rc" = 0 ] && [ "$(grep -cE ': (grows|constant)$' <<<"$o")" = 7 ] || { echo "$o"; bad=$((bad+1)); }
    elif [ "$rc" = 0 ] && [ "$o" = "semantics checked" ]; then echo "$1 semantics $m: pass"
    else echo "$1 semantics $m: FAIL exit $rc: $o"; bad=$((bad+1)); fi
  done; done
}
all stock; stock_grow=$grow; stock_bad=$bad
if [ "${STOCK_ONLY:-0}" = 1 ]; then echo "SUMMARY stock_growing_forms=$stock_grow/14 stock_failures=$stock_bad patched=skipped"; exit 0; fi
install -m 0755 "$overlay/usr/bin/swift-frontend" "$FE"
all patched
echo "SUMMARY stock_growing_forms=$stock_grow/14 stock_failures=$stock_bad patched_growing_forms=$grow/14 patched_failures=$bad"
[ "$grow" = 0 ] && [ "$bad" = 0 ] && [ "$stock_grow" -gt 0 ]
