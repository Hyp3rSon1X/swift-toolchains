#!/bin/bash
# Runs inside a throwaway container of the official image. Usage: run.sh <patched swift-package>
# SC-0059: swift test decoded each read (up to 4096 bytes) of the test process's output on its own and dropped any read
# that was not valid UTF-8 by itself, so a multi-byte character split across two reads lost both reads, up to 8 KB,
# with no warning (swiftlang/swift-package-manager#10636; fixed on main by #10647, not in any 6.4 release).
# pkg/ prints 2000 "line N ◇◇..." lines, mostly 3-byte characters, so nearly every read boundary splits one.
# Stock swift-package is informational (it should lose lines); the patched swift-package must pass all 2000 through.
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"; patched_spm="$(realpath "$1")"
expected=2000
run() { # <label>; prints "<swift test exit code> <number of 'line N' lines in its output>"
  rm -rf /tmp/pkg; cp -r "$here/pkg" /tmp/pkg
  ( cd /tmp/pkg && timeout 900 swift test ) > "/tmp/$1.log" 2>&1
  local rc=$?
  echo "$rc $(grep -c '^line [0-9]' "/tmp/$1.log")"
}
read -r rc lines < <(run stock)
if [ "$rc" = 0 ] && [ "$lines" -lt "$expected" ]; then echo "stock: lost $((expected - lines)) of $expected lines (exit 0), as expected"
elif [ "$rc" = 0 ]; then echo "::warning::stock: all $expected lines arrived; the test proves less with this SwiftPM"
else echo "stock: exit $rc, other error"; tail -5 /tmp/stock.log; fi
cp "$patched_spm" /usr/bin/swift-package; chmod 0755 /usr/bin/swift-package
read -r rc lines < <(run patched)
if [ "$rc" = 0 ] && [ "$lines" = "$expected" ]; then echo "patched: all $expected lines"; echo "SUMMARY SC-0059 PASS"
else echo "::error::patched: exit $rc, $lines of $expected lines"; tail -20 /tmp/patched.log; echo "SUMMARY SC-0059 FAIL"; exit 1; fi
