#!/bin/bash
# Runs inside a throwaway container of the official image. Usage: run.sh <patched swift-package>
# Cross-compiling with Swift Build and a Swift SDK for the host's own platform but another architecture (Linux with glibc).
# SC-0075: with the Swift resources outside the sysroot (layout "split"), linking looked for swiftrt.o below the sysroot.
# SC-0074: macros, build tools and the libraries they use were compiled for the host, but against the Swift SDK.
# Package "plain" is one executable, package "tools" has a macro, a build tool plugin, and a library used by those and by the app.
# The stock swift-package must fail in exactly these ways, the patched one must build programs that run (qemu) and print what they should.
# Ubuntu 24.04's qemu 8.2 for arm64 stops with an internal error on every x86_64 program. There the test looks at what was built instead of running it.
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd); patched_spm="$(realpath "$1")"; bad=0
fail() { echo "::error::$1"; bad=1; }
case "$(uname -m)" in x86_64) host=x86_64; target=aarch64; code=arm64;; aarch64) host=arm64; target=x86_64; code=x86_64;; *) echo "::error::unknown host"; exit 1;; esac
W=${SC0074_WORK:-/tmp/sc0074}; mkdir -p "$W"
export DEBIAN_FRONTEND=noninteractive
(apt-get -qq update && apt-get -qq install -y curl qemu-user) > "$W/apt.log" 2>&1 || { tail -5 "$W/apt.log"; echo "::error::apt"; exit 1; }
[ -f "$W/sdk/cross.artifactbundle/info.json" ] || bash "$here/setup-sdk.sh" "$W" "$target" > "$W/sdk.log" 2>&1 || { tail -20 "$W/sdk.log"; echo "::error::could not set up the Swift SDK"; exit 1; }
B=$W/sdk/cross.artifactbundle
arch_of() { case "$(readelf -h "$1" 2>/dev/null)" in *X86-64*) echo x86_64;; *AArch64*) echo arm64;; *) echo "?";; esac; }
# The C library is a program too: it prints its version.
canrun=0; if [ -z "${SC0074_NO_RUN:-}" ] && "qemu-$target" -L "$B/split/sysroot" "$B/split/sysroot/usr/lib/$target-linux-gnu/libc.so.6" 2>&1 | grep '^GNU C Library'; then canrun=1; fi
[ $canrun = 1 ] || echo "qemu-$target can not run a program here: looking at the files instead"
[ $canrun = 1 ] || [ "$host" = arm64 ] || [ -n "${SC0074_NO_RUN:-}" ] || { echo "::error::qemu-$target does not work"; exit 1; }
# build <label> <package> <layout> <configuration>: sets rc, out (what the program prints) and log
build() {
  local p=$W/$1-$2-$3-$4 s=$SECONDS app sys lib; log=$p.log; rm -rf "$p"; cp -a "$here/$2" "$p"
  timeout 1500 swift build --package-path "$p" -c "$4" --swift-sdks-path "$W/sdk" --swift-sdk "cross-$3" --build-tests --disable-experimental-prebuilts > "$log" 2>&1; rc=$?
  out="-"
  app=$(find "$p/.build/out/Products" -maxdepth 2 -type f \( -name App -o -name Plain \) 2>/dev/null | head -1)
  if [ "$rc" = 0 ] && [ -n "$app" ]; then
    sys=$B/$3/sysroot; lib=$sys/usr/lib/swift/linux; [ "$3" = merged ] || lib=$B/split/swift-usr/lib/swift/linux
    if [ $canrun = 1 ]; then out=$("qemu-$target" -L "$sys" -E "LD_LIBRARY_PATH=$lib:$(dirname "$app")" "$app" 2>&1 | tail -1)
    elif [ "$2" = plain ]; then out="$2 code=$(arch_of "$app")"
    else out="macro=$(arch_of "$(find "$p/.build/out/Products" -maxdepth 2 -type f -name M)") tool=$(sed -n 's/.*generatedOn = "\(.*\)"/\1/p' "$(find "$p/.build" -name Generated.swift | head -1)") code=$(arch_of "$app")"; fi
  fi
  echo "$1 $2 $3 $4: exit $rc, $((SECONDS-s)) s, $([ $canrun = 1 ] && echo prints || echo built) [$out]"
  rm -rf "$p/.build"
}
# expect_failure <what the log must contain> <issue>
expect_failure() { [ "$rc" != 0 ] && grep -aq "$1" "$log" || { tail -20 "$log"; fail "stock did not fail as expected ($2): the test proves nothing"; }; }
expect_output() { [ "$rc" = 0 ] && [ "$out" = "$1" ] || { grep -a 'error:' "$log" | sort -u | head -10; tail -5 "$log"; fail "patched: expected [$1]"; }; }
plain="plain code=$code fields=2 decoded=two"; tools="macro=$host tool=$host code=$code"; [ $canrun = 1 ] || plain="plain code=$code"

build stock plain merged debug; [ "$rc" = 0 ] && [ "$out" = "$plain" ] || { tail -20 "$log"; fail "the Swift SDK does not work with stock"; }
build stock plain split debug;  expect_failure "split/sysroot/usr/lib/swift/linux/$target/swiftrt.o" SC-0075
build stock tools merged debug; expect_failure "could not find module 'Swift' for target '$(uname -m)-unknown-linux-gnu'" SC-0074

install -m 0755 "$patched_spm" /usr/bin/swift-package && [ "$(realpath "$(command -v swift-build)")" = /usr/bin/swift-package ] && cmp -s /usr/bin/swift-package "$patched_spm" || { echo "::error::swift build does not use the patched swift-package"; exit 1; }
build patched plain merged debug;   expect_output "$plain"
build patched plain split debug;    expect_output "$plain"
build patched plain split release;  expect_output "$plain"
build patched tools merged debug;   expect_output "$tools"
build patched tools split debug;    expect_output "$tools"
if [ $bad = 0 ]; then echo "SUMMARY SC-0074 SC-0075 PASS"; else echo "SUMMARY SC-0074 SC-0075 FAIL"; exit 1; fi
