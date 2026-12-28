#!/bin/bash
# SC-0066 (macOS): a program linked by `swift build` or swiftc must record the SDK it was built with, not the deployment
# target; the main program of `swift test` too (Swift Testing: swiftpm-testing-helper; XCTest: Xcode's xctest, a control).
# Usage: PATH=<toolchain>/usr/bin:$PATH run.sh   (checks the swift on PATH)
set -uo pipefail
unset SDKROOT TOOLCHAINS   # with SDKROOT set, clang finds the SDK version by itself and hides the bug
H=$(cd "$(dirname "$0")" && pwd); W=$(mktemp -d); trap 'rm -rf "$W"' EXIT; cp -R "$H/pkg" "$W/pkg"; cd "$W/pkg" || exit 2
SDK=$(xcrun --sdk macosx --show-sdk-path); WANT=$(xcrun --sdk macosx --show-sdk-version); fails=0; checks=0
case "$WANT" in ""|14.0) echo "SDK version '$WANT': cannot tell it from the deployment target 14.0"; exit 2;; esac
check() { checks=$((checks + 1)); if [ "$2" = "$WANT" ]; then echo "ok   $1: sdk $2"; else echo "FAIL $1: sdk ${2:-none} (want $WANT)"; fails=$((fails + 1)); fi; }
sdk_of() { vtool -show-build "$1" 2>/dev/null | awk '$1=="sdk"{print $2; exit}'; }
for c in debug release; do
  swift build -j 2 -c $c > "$W/build.log" 2>&1 || { echo "build failed"; tail -20 "$W/build.log"; exit 2; }
  P=$(swift build -c $c --show-bin-path)/App
  check "swift build -c $c, file" "$(sdk_of "$P")"
  check "swift build -c $c, running" "$("$P" | sed -n 's/^program sdk //p')"
done
swiftc -sdk "$SDK" -target arm64-apple-macos14.0 Sources/App/main.swift -o "$W/a" && check "swiftc -sdk" "$(sdk_of "$W/a")"
swiftc -sdk "$SDK" -target arm64-apple-macos14.0 -emit-library -parse-as-library -module-name L lib.swift -o "$W/l.dylib" 2>/dev/null && check "swiftc -emit-library" "$(sdk_of "$W/l.dylib")"
if IOS=$(xcrun --sdk iphoneos --show-sdk-path 2>/dev/null); then   # SDKROOT names another SDK than -sdk: -sdk must win
  checks=$((checks + 1)); SDKROOT=$IOS swiftc -sdk "$SDK" -target arm64-apple-macos14.0 Sources/App/main.swift -o "$W/b" > "$W/b.log" 2>&1; rc=$?
  if [ $rc = 0 ] && ! grep -q "using sysroot" "$W/b.log"; then echo "ok   swiftc -sdk macosx with SDKROOT=iphoneos: links against macosx"
  else echo "FAIL swiftc -sdk macosx with SDKROOT=iphoneos (exit $rc): $(grep -m1 "sysroot" "$W/b.log")"; fails=$((fails + 1)); fi
fi
swift test -j 2 > "$W/test.log" 2>&1 || { echo "swift test failed"; tail -20 "$W/test.log"; exit 2; }
# this one checks the SDK version of the toolchain's prebuilt swiftpm-testing-helper, not the driver
check "swift test, Swift Testing" "$(sed -n 's/^.*swift-testing sdk //p' "$W/test.log" | head -1)"
echo "     (control) XCTest runs in Xcode's xctest: sdk $(sed -n 's/^.*xctest sdk //p' "$W/test.log" | head -1)"
[ "$checks" -ge 7 ] || { echo "only $checks checks ran"; exit 2; }
echo "SUMMARY SC-0066: $fails of $checks fail"
[ "$fails" = 0 ]
