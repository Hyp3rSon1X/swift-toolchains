#!/bin/bash
# Runs inside a throwaway container of the official image. Usage: run.sh <overlay-dir>
# SC-0062: the move-only checker counted the fields of a large ~Copyable struct again for every field and block, so
# compile time grew with the square of the field count. Fix: backport of swiftlang/swift#92103 (in 6.5, not in 6.4).
# Generates a struct with 3 x 96 fields and one getter-like method with 6 branches, then compares the time to emit SIL
# (best of 3) and the SIL itself: the patched compiler must need less than half the time and produce the same SIL.
# (-module-name: without it the module is named after the output file, and the SIL differs in every symbol.)
# STOCK_ONLY=1 skips the swap.
set -uo pipefail
overlay="${1:-}"; FE=/usr/bin/swift-frontend; N=${SC0062_N:-96}
out=$(mktemp -d); cd "$out" || exit 1
fields() { local i; for ((i = 0; i < N; i++)); do echo "  var $1$i: Int = $i"; done; }
{
  echo "struct Inner {"; fields i; echo "}"
  echo "struct Mid {"; fields m; echo "  var inner = Inner()"; echo "}"
  echo "struct Outer: ~Copyable {"; fields o; echo "  var mid = Mid()"
  echo "  func probe(_ k: Int) -> Int {"; echo "    var r = 0"
  for ((b = 0; b < 6; b++)); do echo "    if k > $b { r += o$b + mid.m$b + mid.inner.i$b }"; done
  echo "    return r"; echo "  }"; echo "}"
  echo "let o = Outer()"; echo "print(o.probe(3))"
} > big.swift
now() { # milliseconds; bash 3.2 (macOS) has no EPOCHREALTIME
  if [ -n "${EPOCHREALTIME:-}" ]; then echo $(( ${EPOCHREALTIME/[.,]/} / 1000 )); else perl -MTime::HiRes=time -e 'print int(time*1000)'; fi
}
best() { # <label>: best time of three in ms, SIL in <label>.sil
  local b=999999 s e t
  for _ in 1 2 3; do
    s=$(now)
    timeout 120 swiftc -module-name big -Onone -emit-sil big.swift -o "$1.sil" >"$1.log" 2>&1 || { echo "$1: compile failed" >&2; head -5 "$1.log" >&2; echo 999999; return; }
    e=$(now); t=$((e-s)); [ "$t" -lt "$b" ] && b=$t
  done; echo "$b"
}
st=$(best stock); echo "stock: ${st} ms"
if [ "${STOCK_ONLY:-0}" = 1 ]; then echo "SUMMARY stock_ms=$st patched=skipped"; exit 0; fi
install -m 0755 "$overlay/usr/bin/swift-frontend" "$FE"
pt=$(best patched); echo "patched: ${pt} ms"
same=no; cmp -s stock.sil patched.sil && same=yes
[ "$same" = yes ] || diff stock.sil patched.sil | head -10 | cut -c1-300
echo "SUMMARY stock_ms=$st patched_ms=$pt same_sil=$same"
[ "$same" = yes ] && [ $((pt*2)) -lt "$st" ]
