#!/bin/bash
# Runs inside a throwaway container of the official image. Usage: run.sh <overlay-dir>
# SC-0083: libcurl closes the pipe of its resolver thread while dispatch still watches it. dispatch then stops watching
# whatever file got the number, and that file's dispatch source (a signal, a pipe, a socket) never fires again.
# Stock must lose sources and remove wrong file descriptors from epoll (otherwise the test proves nothing), patched must
# not, with shared and -static-stdlib binaries, and it must not leave file descriptors open.
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"; overlay="$1"; url=http://sc0083.test:8083/
export DEBIAN_FRONTEND=noninteractive SWIFT_BACKTRACE=enable=no
apt-get update -qq && apt-get install -y -qq python3 strace >/dev/null || exit 1
ulimit -c 0
"$here/start-server.sh" || exit 1

build() {  # build <suffix>
  swiftc -O -swift-version 6 "$here/main.swift" -o /tmp/t-shared-$1 && swiftc -O -swift-version 6 -static-stdlib "$here/main.swift" -o /tmp/t-static-$1 2>/tmp/link.log \
    || { cat /tmp/link.log; exit 1; }
}
# one <label> <binary> <mode> <count>
one() {
  timeout 300 "$2" "$3" "$url" "$4" > /tmp/one.txt 2>&1; rc=$?
  echo "$1 $3: exit $rc $(tail -1 /tmp/one.txt | cut -c1-240)"
  [ "$rc" = 0 ] || grep -aE "request failed|never completed|Fatal" /tmp/one.txt | sort | uniq -c | head -5 | cut -c1-300
  [ "$rc" = 0 ]
}
# 400 processes that make a signal source while they make requests: signals <label> <binary>. Stock misses the signal in
# about 1 of 100 processes; that is too rare to require it here.
signals() {
  seq 400 | URL="$url" B="$2" xargs -P 4 -I{} sh -c 'timeout 60 "$B" signal "$URL" 4 > /tmp/signal.{} 2>&1 || tail -1 /tmp/signal.{}' > /tmp/signals.txt
  missed=$(wc -l < /tmp/signals.txt); echo "$1 signal: $missed of 400 processes failed"; sort /tmp/signals.txt | uniq -c | head -5
}
# Removals from epoll that name a closed file descriptor or one that epoll does not know: wrong_removals <label> <binary>
wrong_removals() {
  rm -f /tmp/strace.txt
  strace -f -e trace=epoll_ctl -o /tmp/strace.txt timeout 120 "$2" sources "$url" 400 > /tmp/one.txt 2>&1
  removals=$(grep -c EPOLL_CTL_DEL /tmp/strace.txt || true); wrong=$(grep -cE 'epoll_ctl.*= -1 (EBADF|ENOENT)' /tmp/strace.txt || true)
  echo "$1 strace: $wrong of $removals epoll removals name a closed or foreign file descriptor; $(tail -1 /tmp/one.txt | cut -c1-200)"
  [ "$removals" -gt 100 ] || { echo "::error::the trace is too short"; exit 1; }
}

build stock
stock_lost=0
for i in 1 2 3; do for b in shared static; do
  one "stock $b $i" /tmp/t-$b-stock sources 20000 || { grep -q ' [1-9][0-9]* of 20000 sources never fired' /tmp/one.txt && stock_lost=$((stock_lost+1)); }
done; [ "$stock_lost" = 0 ] || break; done
wrong_removals "stock shared" /tmp/t-shared-stock; stock_wrong=$wrong
signals "stock shared" /tmp/t-shared-stock; stock_signals=$missed

# libdispatch too, when the release patches it (see tests/SC-0070-urlsession-multihandle/run.sh).
for l in libFoundationNetworking libdispatch; do
  [ "$l" = libdispatch ] && [ ! -e "$overlay/usr/lib/swift/linux/$l.so" ] && { echo "NOTE: stock libdispatch"; continue; }
  cp "$overlay/usr/lib/swift/linux/$l.so" /usr/lib/swift/linux/ || exit 1
  cp "$overlay/usr/lib/swift_static/linux/$l.a" /usr/lib/swift_static/linux/ || exit 1
done
build patched
runs=0; fail=0; patched_wrong=0
for b in shared static; do
  for i in 1 2; do runs=$((runs+1)); one "patched $b $i" /tmp/t-$b-patched sources 20000 || fail=$((fail+1)); done
  runs=$((runs+1)); one "patched $b" /tmp/t-$b-patched descriptors 600 || fail=$((fail+1))
  runs=$((runs+1)); signals "patched $b" /tmp/t-$b-patched; [ "$missed" = 0 ] || fail=$((fail+1))
  wrong_removals "patched $b" /tmp/t-$b-patched; patched_wrong=$((patched_wrong+wrong))
done
echo "SUMMARY stock_runs_with_lost_sources=$stock_lost stock_wrong_removals=$stock_wrong stock_missed_signals=$stock_signals/400 patched_failures=$fail/$runs patched_wrong_removals=$patched_wrong"
{ [ "$stock_lost" -gt 0 ] && [ "$stock_wrong" -gt 0 ]; } || { echo "::error::stock did not fail, the test proves nothing"; exit 1; }
[ "$fail" = 0 ] && [ "$patched_wrong" = 0 ]
