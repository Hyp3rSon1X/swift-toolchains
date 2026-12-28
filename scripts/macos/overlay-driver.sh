#!/bin/bash
# Usage: overlay-driver.sh <full .xctoolchain from assemble-toolchain.sh> <swift-driver executable> <SDK version it was built with>
#   Run after assemble-toolchain.sh and before package-toolchain.sh.
# Replaces usr/bin/swift-driver (swift and swiftc are symlinks to it) with a build of our swift-driver fork
# (`swift build -c release --product swift-driver`, swift-driver's dependencies linked in). swift.org's copy is a small program
# that uses usr/lib/swift/macosx/libSwiftDriver*.dylib; those libraries stay, swift-build-sdk-interfaces uses them.
# SC-0066: the driver passes the SDK to clang as -isysroot instead of --sysroot, so linked programs record the SDK they were
# built with instead of the deployment target.
set -euo pipefail
[ $# -eq 3 ] || { sed -n '2,3p' "$0"; exit 2; }
TC="$(cd "$1" && pwd)"; NEW="$2"; SDKV="$3"; D="$TC/usr/bin/swift-driver"; HERE="$(cd "$(dirname "$0")" && pwd)"
[ -f "$TC/Info.plist" ] && [ -f "$D" ] && [ ! -L "$D" ] || { echo "error: $TC has no usr/bin/swift-driver" >&2; exit 1; }
[ -x "$NEW" ] || { echo "error: no $NEW" >&2; exit 1; }
for l in swift swiftc; do [ "$(readlink "$TC/usr/bin/$l")" = swift-driver ] || { echo "error: $l is not a link to swift-driver" >&2; exit 1; }; done
if otool -L "$NEW" | sed 1d | grep -vE '^[[:space:]]+(/usr/lib/|/System/Library/)' | grep -v ':$' | grep -q .; then
  echo "error: $NEW needs libraries outside the system:" >&2; otool -L "$NEW" >&2; exit 1
fi
SDK=$(xcrun --sdk macosx --show-sdk-path)
version_before=$("$TC/usr/bin/swiftc" --version 2>&1)
describe() { echo "$1: $(lipo -archs "$D"), minos $(vtool -show-build -arch arm64 "$D" | awk '$1=="minos"{print $2}'), $(codesign -dv "$D" 2>&1 | grep -oE 'flags=[^ ]*')"; }
describe before

rm -f "$D"; cp "$NEW" "$D"; chmod 755 "$D"; strip -S "$D" 2>/dev/null
# Only system libraries are used, so /usr/lib/swift is the only rpath it needs.
for rp in $(otool -l "$D" | awk '/LC_RPATH/{r=1} r&&/path /{print $2; r=0}' | grep -vx /usr/lib/swift || true); do
  install_name_tool -delete_rpath "$rp" "$D" 2>/dev/null
done
bash "$HERE/stamp-sdk.sh" "$SDKV" "$D"
describe after

[ "$("$TC/usr/bin/swiftc" --version 2>&1)" = "$version_before" ] || { echo "error: swiftc --version changed" >&2; exit 1; }
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT; echo 'print("ok")' > "$W/main.swift"
jobs=$(cd "$W" && "$TC/usr/bin/swiftc" -sdk "$SDK" -target arm64-apple-macosx14.0 main.swift -o a -driver-print-jobs)
grep -q -- " -isysroot $SDK" <<<"$jobs" && ! grep -q -- '--sysroot' <<<"$jobs" || { echo "error: the link job does not use -isysroot" >&2; exit 1; }
codesign -f -s - "$TC"; codesign --verify --strict "$TC"
echo "swift-driver replaced: $(shasum -a 256 "$D" | cut -d' ' -f1)"
