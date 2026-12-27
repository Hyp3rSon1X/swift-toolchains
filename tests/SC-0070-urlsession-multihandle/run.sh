#!/bin/bash
# Runs inside a throwaway container of the official image. Usage: run.sh <overlay-dir>
# SC-0070: releasing a URLSession that made an HTTPS request aborts the process with libcurl 8.11 or newer
# (curl_multi_cleanup calls back into an object that is being deinitialized). The image has libcurl 8.5.0, which does not
# do that, so the test builds curl 8.14.1 (Debian 13's version) and runs shared and -static-stdlib binaries with both.
# Stock must crash with 8.14.1 (otherwise the test proves nothing), patched must pass every mode with both.
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"; overlay="$1"
export DEBIAN_FRONTEND=noninteractive SWIFT_BACKTRACE=enable=no
apt-get update -qq && apt-get install -y -qq curl make xz-utils gcc openssl libssl-dev zlib1g-dev python3 ca-certificates >/dev/null || exit 1
ulimit -c 0

C=/tmp/curl-new
( cd /tmp && rm -rf curl-8.14.1 $C && curl -fsSL --retry 3 -o curl.tar.xz https://curl.se/download/curl-8.14.1.tar.xz \
  && echo "f4619a1e2474c4bbfedc88a7c2191209c8334b48fa1f4e53fd584cc12e9120dd  curl.tar.xz" | sha256sum -c - && tar xf curl.tar.xz && cd curl-8.14.1 \
  && CC=gcc ./configure --prefix=$C --with-openssl --enable-versioned-symbols --without-libpsl --without-brotli --without-zstd --without-nghttp2 --without-libidn2 \
       --disable-static --disable-ldap --disable-docs --disable-manual >/tmp/curl-configure.log 2>&1 \
  && make -j"$(nproc)" >/tmp/curl-make.log 2>&1 && make install >>/tmp/curl-make.log 2>&1 ) \
  || { echo "::error::could not build curl"; tail -5 /tmp/curl-configure.log /tmp/curl-make.log; exit 1; }
"$here/start-server.sh" || exit 1

swiftc -O "$here/main.swift" -o /tmp/t-shared && swiftc -O -static-stdlib "$here/main.swift" -o /tmp/t-static 2>/tmp/link.log || { cat /tmp/link.log; exit 1; }
LD_LIBRARY_PATH=$C/lib ldd /tmp/t-static 2>/dev/null | grep libcurl

# one <label> <binary> <library path> <mode> <iterations>
one() {
  LD_LIBRARY_PATH="$3" timeout 90 "$2" "$4" https://127.0.0.1:8443 "$5" > /tmp/one.txt 2>&1; rc=$?
  echo "$1 $4: exit $rc $(grep -v 'no version information' /tmp/one.txt | tail -1 | cut -c1-160)"
  [ "$rc" = 0 ] || grep -aE "request failed|unexpected result|never completed|Fatal|deallocated" /tmp/one.txt | sort | uniq -c | head -5 | cut -c1-400
  case "$(cat /tmp/one.txt)" in *"not found (required by"*) echo "::error::the binary did not start"; exit 1 ;; esac
  [ "$rc" = 0 ]
}

stock_crashes=0
for b in shared static; do for m in handler close delegate; do
  one "stock $b curl-8.14.1" /tmp/t-$b $C/lib $m 20; [ "$rc" -ge 128 ] && stock_crashes=$((stock_crashes+1))
done; done
one "stock shared curl-system" /tmp/t-shared "" handler 20

# libdispatch too, when the release patches it: with the stock one a request can get stuck until its timeout, or the process
# crashes (SC-0001, the server closes the connection), in about 1 of 1000 parallel runs. That is not what this test checks.
for l in libFoundationNetworking libdispatch; do
  [ "$l" = libdispatch ] && [ ! -e "$overlay/usr/lib/swift/linux/$l.so" ] && { echo "NOTE: stock libdispatch"; continue; }
  cp "$overlay/usr/lib/swift/linux/$l.so" /usr/lib/swift/linux/ || exit 1
  cp "$overlay/usr/lib/swift_static/linux/$l.a" /usr/lib/swift_static/linux/ || exit 1
done
swiftc -O -static-stdlib "$here/main.swift" -o /tmp/t-static 2>/tmp/link.log || { cat /tmp/link.log; exit 1; }
patched_runs=0; patched_fail=0
for b in shared static; do for l in "$C/lib" ""; do for m in handler close delegate parallel cancel; do for i in 1 2 3; do
  patched_runs=$((patched_runs+1))
  one "patched $b curl-$([ -n "$l" ] && echo 8.14.1 || echo system) $i" /tmp/t-$b "$l" $m 20 || patched_fail=$((patched_fail+1))
done; done; done; done
echo "SUMMARY stock_crashes=$stock_crashes/6 patched_failures=$patched_fail/$patched_runs"
[ "$stock_crashes" -gt 0 ] || { echo "::error::stock did not crash, the test proves nothing"; exit 1; }
[ "$patched_fail" = 0 ]
