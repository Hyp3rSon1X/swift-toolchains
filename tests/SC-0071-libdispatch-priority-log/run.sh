#!/bin/bash
# Runs inside a throwaway container of the official image. Usage: run.sh <overlay-dir>
# SC-0071: libdispatch on Linux logged "Failed to set thread priority for worker thread" for every worker thread above the
# default QoS of an unprivileged process (thousands of lines a day on an idle server). Runs as nobody with RLIMIT_NICE 0.
# Stock is expected to log many lines (informational); patched must log exactly one and finish.
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"; overlay="$1"
swiftc -O "$here/main.swift" "$here/sleep.swift" -o /tmp/prio || exit 1
chmod 755 /tmp/prio
run() { LIBDISPATCH_LOG=stderr setpriv --reuid 65534 --regid 65534 --clear-groups --inh-caps=-all --bounding-set=-all bash -c 'ulimit -e 0; exec timeout 60 /tmp/prio' > /tmp/prio.txt 2>&1; rc=$?; lines=$(grep -c 'Failed to set thread priority' /tmp/prio.txt); echo "$1: exit $rc, $lines log lines: $(grep -m1 'Failed to set' /tmp/prio.txt)"; }
run stock; stock=$lines
[ "$stock" -gt 1 ] || echo "::warning::stock logged only $stock line(s); the test proves less on this runner"
cp "$overlay/usr/lib/swift/linux/libdispatch.so" /usr/lib/swift/linux/libdispatch.so || exit 1
bad=0
for i in 1 2 3; do run "patched $i"; { [ "$rc" = 0 ] && [ "$lines" = 1 ] && grep -q '^done$' /tmp/prio.txt; } || bad=$((bad+1)); done
echo "SUMMARY stock_log_lines=$stock patched_failed_runs=$bad/3 (exactly one line per process when patched)"
[ "$bad" = 0 ]
