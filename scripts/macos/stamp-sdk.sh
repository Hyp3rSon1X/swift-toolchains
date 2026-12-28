#!/bin/bash
# Usage: stamp-sdk.sh <SDK version> <Mach-O>...   e.g. stamp-sdk.sh 27.3 usr/bin/swift-package
# Records the macOS SDK the programs were built with in LC_BUILD_VERSION (minos stays), drops machine-specific rpaths and
# signs ad hoc. Pass the version of the SDK used for that build, not simply the one installed now.
# Why (SC-0066): `swift build` with an unpatched driver writes the deployment target as the SDK version. macOS picks its
# compatibility behaviour by that number, and swiftpm-testing-helper is the main program of every `swift test` run.
set -euo pipefail
[ $# -ge 2 ] || { sed -n '2,6p' "$0"; exit 2; }
SDKV=$1; shift
[[ $SDKV =~ ^[0-9]+(\.[0-9]+)+$ ]] || { echo "error: '$SDKV' is not an SDK version" >&2; exit 2; }
for f in "$@"; do
  [ -f "$f" ] && [ ! -L "$f" ] || { echo "error: $f is not a regular file" >&2; exit 1; }
  before=$(vtool -show-build "$f" | awk '$1=="minos"{m=$2} $1=="sdk"{print m" "$2; exit}'); minos=${before% *}
  vtool -set-build-version macos "$minos" "$SDKV" -replace -output "$f.tmp" "$f" 2>/dev/null
  chmod 755 "$f.tmp"; mv "$f.tmp" "$f"
  for rp in $(otool -l "$f" | awk '/LC_RPATH/{r=1} r&&/path /{print $2; r=0}' | grep -E 'MetalToolchain|^/Users/|/Volumes/|/private/' || true); do
    install_name_tool -delete_rpath "$rp" "$f" 2>/dev/null
  done
  codesign -f -s - -i "$(basename "$f")" "$f" 2>/dev/null
  codesign --verify --strict "$f"
  after=$(vtool -show-build "$f" | awk '$1=="minos"{m=$2} $1=="sdk"{print m" "$2; exit}')
  [ "$after" = "$minos $SDKV" ] || { echo "error: wrong build version in $f: $after" >&2; exit 1; }
  echo "$(basename "$f"): minos $minos, sdk ${before#* } -> $SDKV"
done
