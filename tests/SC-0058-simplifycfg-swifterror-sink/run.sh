#!/bin/bash
# Runs inside a throwaway container of the official image. Usage: run.sh <overlay-dir>
# SC-0058: -O builds crashed in CoroSplit (SIGSEGV in emitSetAndGetSwiftErrorValueAround) after LLVM SimplifyCFG sank two
# stores, one of them to a swifterror slot, into one store through a phi over the slot: canSinkInstructions asked
# canReplaceOperandWithVariable only for the first candidate, so whether the phi was formed depended on the predecessor order.
# Fix: upstream llvm/llvm-project#217372 (b89551b079ae), cherry-picked onto our llvm-project fork and linked into
# swift-frontend. repro.ll is the LLVM IR of an async throws Swift Testing test right before the SimplifyCFG run that forms
# the phi (from an arm64 macOS build; the uselistorder line pins the predecessor order that triggers it). swift-frontend
# compiles IR input with its full -O LLVM pipeline, so no SDK or Testing install is needed, and the Apple triple works on
# Linux hosts too (every toolchain has the AArch64 backend). Stock is informational (expected: the CoroSplit crash); the
# patched frontend must compile it. STOCK_ONLY=1 skips the swap (macOS toolchain checks put the toolchain on PATH).
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"; overlay="${1:-}"
FE=/usr/bin/swift-frontend
out=/tmp/sc0058; mkdir -p "$out"

compile() { # <label> <swift-frontend>; prints "<exit code> <crash marker found: yes|no>"
  rm -f "$out/$1.o"
  timeout -k 30 600 "$2" -frontend -c "$here/repro.ll" -O -target arm64-apple-macos26.0 -o "$out/$1.o" >"$out/$1.log" 2>&1
  local rc=$? crash=no
  # swift.org's macOS frontend is stripped (no symbol names in the stack dump); its pass trace still names the coroutine
  grep -q -e emitSetAndGetSwiftErrorValueAround -e 'While splitting coroutine' "$out/$1.log" && crash=yes
  echo "$rc $crash"
}

stock_fe=$(command -v swift-frontend) || { echo "FAIL: no swift-frontend on PATH"; exit 1; }
read -r stock_rc stock_crash < <(compile stock "$stock_fe")
echo "stock compile: exit $stock_rc, CoroSplit crash: $stock_crash ($stock_fe)"
[ "$stock_crash" = yes ] || echo "::warning::the stock frontend does not crash on the SC-0058 IR; check whether its LLVM has llvm/llvm-project#217372"
if [ "${STOCK_ONLY:-0}" = 1 ]; then echo "SUMMARY stock_exit=$stock_rc stock_crash=$stock_crash patched=skipped"; exit 0; fi

echo "stock frontend:   $("$FE" -version 2>&1 | head -1)"
install -m 0755 "$overlay/usr/bin/swift-frontend" "$FE" || { echo "FAIL: could not install the patched frontend from '$overlay'"; exit 1; }
echo "patched frontend: $("$FE" -version 2>&1 | head -1)"
echo "patched sha256: $(sha256sum "$FE" | cut -c1-16)"

ok=1
read -r patched_rc patched_crash < <(compile patched "$FE")
echo "patched compile: exit $patched_rc, CoroSplit crash: $patched_crash"
if [ "$patched_rc" = 0 ] && [ -s "$out/patched.o" ]; then echo "patched object: $(wc -c < "$out/patched.o") bytes"
else echo "FAIL: the patched frontend does not compile the SC-0058 IR"; tail -20 "$out/patched.log"; ok=0; fi
echo "SUMMARY stock_exit=$stock_rc stock_crash=$stock_crash patched_exit=$patched_rc patched_ok=$ok"
[ "$ok" = 1 ]
