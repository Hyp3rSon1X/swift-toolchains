#!/bin/bash
# Runs inside a throwaway container of the official image. Usage: run.sh <overlay-dir>
# SC-0063: every WebAssembly object carried a 16-byte hash that depends on the -o path, and the linker kept it, so the
# same sources gave different modules in different folders. Fix: backport of swiftlang/swift#94880 (main).
# Compiles one Embedded Wasm file into two folders and compares the objects: stock differs in the 16 hash bytes, patched
# must give identical objects without the hash. Host objects must keep theirs (incremental builds use it).
# STOCK_ONLY=1 skips the swap.
set -uo pipefail
overlay="${1:-}"; FE=/usr/bin/swift-frontend
out=$(mktemp -d); cd "$out" || exit 1
cat > x.swift <<'SWIFT'
public struct P { public var a: Int32; public var b: Int32 }
public func add(_ p: P) -> Int32 { p.a &+ p.b }
public let table: [Int32] = [1, 2, 3]
SWIFT
check() { # <label>; sets diff (bytes that differ, -1 = no build), hash (objects with a hash), host (1 = host object has one)
  local d; diff=-1; hash=0; host=0
  for d in one two; do
    mkdir -p "$1/$d"
    timeout 300 swiftc -target wasm32-unknown-none-wasm -enable-experimental-feature Embedded -wmo -parse-as-library \
      -module-name M -c x.swift -o "$1/$d/x.o" >"$1.log" 2>&1 || { echo "$1: compile failed"; head -5 "$1.log"; return; }
    [ "$(grep -ac swift_modhash "$1/$d/x.o")" = 0 ] || hash=$((hash+1))
  done
  diff=$(cmp -l "$1/one/x.o" "$1/two/x.o" | wc -l | tr -d ' ')
  timeout 300 swiftc -parse-as-library -module-name M -c x.swift -o "$1/host.o" >>"$1.log" 2>&1
  [ "$(grep -ac swift_modhash "$1/host.o")" = 0 ] || host=1
  echo "$1: $diff bytes differ, $hash of 2 Wasm objects have the hash, host object has it: $host"
}
check stock; sd=$diff
if [ "${STOCK_ONLY:-0}" = 1 ]; then echo "SUMMARY stock_diff=$sd patched=skipped"; exit 0; fi
install -m 0755 "$overlay/usr/bin/swift-frontend" "$FE"
check patched
echo "SUMMARY stock_diff=$sd patched_diff=$diff patched_hash=$hash host_hash=$host"
[ "$sd" -gt 0 ] && [ "$diff" = 0 ] && [ "$hash" = 0 ] && [ "$host" = 1 ]
