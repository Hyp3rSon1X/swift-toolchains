#!/bin/bash
# Runs inside a throwaway container of the official image. Usage: run.sh <patched swift-package>
# SC-0080: the swift build process itself grew by hundreds of MiB, because every module that was still being built kept the declarations of all
# modules it imports (needed only to write the records for the next incremental build), and glibc kept most of what the process freed.
# A generated package: one module with many declarations and 100 modules which import it. The patched process must stay below half of stock's peak, and
# the next builds must compile exactly the same files as stock's: nothing without a change, and after a change only the files which use the changed type.
set -uo pipefail
patched_spm="$(realpath "$1")"; bad=0; W=${SC0080_WORK:-/tmp/sc0080}; mkdir -p "$W"; MODULES=100
fail() { echo "::error::$1"; bad=1; }
generate() {
  local p=$1 i j k; rm -rf "$p"; mkdir -p "$p/Sources/Big"
  { echo '// swift-tools-version:6.0'; echo 'import PackageDescription'; echo 'let package = Package(name: "Memory", targets: [ .target(name: "Big"),'
    for ((i = 1; i <= MODULES; i++)); do echo "  .target(name: \"User$i\", dependencies: [\"Big\"]),"; done; echo '])'; } > "$p/Package.swift"
  for ((i = 1; i <= 10; i++)); do
    for ((j = 1; j <= 150; j++)); do
      echo "public struct Type${i}x$j: Sendable {"; echo "  public init() {}"
      for ((k = 1; k <= 20; k++)); do echo "  public func member${i}x${j}x$k() -> Int { $k }"; done; echo "}"
    done > "$p/Sources/Big/Big$i.swift"
  done
  for ((i = 1; i <= MODULES; i++)); do
    mkdir -p "$p/Sources/User$i"
    for j in 1 2 3; do printf 'import Big\npublic func use%dx%d() -> Int { Type%dx%d().member%dx%dx1() }\n' $i $j $((i % 10 + 1)) $j $((i % 10 + 1)) $j > "$p/Sources/User$i/File${i}x$j.swift"; done
  done
}
# build <label> <step>: sets rc, peak (MiB, memory of the build process itself) and compiled (object files written)
build() {
  local p=$W/pkg log=$W/$1-$2.log pid a s=$SECONDS; touch "$W/stamp"; sleep 1.1; peak=0
  swift build --package-path "$p" --jobs 4 > "$log" 2>&1 & pid=$!
  while kill -0 $pid 2> /dev/null; do a=$(awk '/^Anonymous:/{a=$2} /^Swap:/{s=$2} END{print int((a+s)/1024)}' /proc/$pid/smaps_rollup 2> /dev/null); [ "${a:-0}" -gt "$peak" ] && peak=$a; sleep 0.1; done
  wait $pid; rc=$?
  compiled=$(find -L "$p/.build/" -path '*Objects-normal*' -name '*.o' -newer "$W/stamp" | sed 's#.*/##' | sort -V | tr '\n' ' ')
  echo "$1 $2: exit $rc, $((SECONDS-s)) s, peak $peak MiB, $(wc -w <<< "$compiled") files compiled"
  [ $rc = 0 ] || { tail -20 "$log"; fail "$1 $2: the build failed"; }
}
series() {
  generate "$W/pkg"
  build "$1" clean; eval "$1_peak=$peak"
  build "$1" null; eval "$1_null=\$compiled"
  # a new stored property: only files which use this type are affected (File<i>x2 of the modules with i % 10 == 4)
  sed -i 's/^public struct Type5x2: Sendable {/&\n  public var added = 1/' "$W/pkg/Sources/Big/Big5.swift"
  build "$1" change; eval "$1_change=\$compiled"
}
series stock
install -m 0755 "$patched_spm" /usr/bin/swift-package && [ "$(realpath "$(command -v swift-build)")" = /usr/bin/swift-package ] && cmp -s /usr/bin/swift-package "$patched_spm" || { echo "::error::swift build does not use the patched swift-package"; exit 1; }
series patched
files() { tr ' ' '\n' <<< "$1" | grep -E '^(File|Big[0-9])' | sort -V | tr '\n' ' '; }
want="Big5.o File4x2.o File14x2.o File24x2.o File34x2.o File44x2.o File54x2.o File64x2.o File74x2.o File84x2.o File94x2.o "
[ $((patched_peak * 2)) -lt "$stock_peak" ] || fail "the patched process needs $patched_peak MiB, stock $stock_peak MiB"
[ -z "$(files "$stock_null")" ] && [ -z "$(files "$patched_null")" ] || fail "a build without changes compiled: stock [$stock_null] patched [$patched_null]"
[ "$(files "$stock_change")" = "$want" ] || fail "stock compiled [$(files "$stock_change")] instead of [$want]: the test proves nothing"
[ "$(files "$patched_change")" = "$want" ] || fail "patched compiled [$(files "$patched_change")] instead of [$want]"
if [ $bad = 0 ]; then echo "SUMMARY SC-0080 PASS: peak $stock_peak -> $patched_peak MiB, the same files compiled after a change"; else echo "SUMMARY SC-0080 FAIL"; exit 1; fi
