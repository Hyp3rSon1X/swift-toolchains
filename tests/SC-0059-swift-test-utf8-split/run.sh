#!/bin/bash
# Runs inside a throwaway container of the official image. Usage: run.sh <patched swift-package>
# SC-0059: swift test decoded each read (up to 4096 bytes) of the test process's output on its own and dropped any read
# that was not valid UTF-8 by itself, so a multi-byte character split across two reads lost both reads, up to 8 KB,
# with no warning (swiftlang/swift-package-manager#10636; fixed on main by #10647, not in any 6.4 release).
# pkg/ prints 2000 "line N ◇◇..." lines (20 × "◇", 3 bytes each), so nearly every read boundary splits a character.
# Stock swift-package is informational (it should lose lines); with the patched swift-package every "line N" must
# arrive once, with all 40000 "◇" and no U+FFFD (Swift Testing is disabled: its own output contains "◇").
set -uo pipefail
here="$(cd "$(dirname "$0")" && pwd)"; patched_spm="$(realpath "$1")"
expected=2000; glyphs=$((expected * 20))
run() { # <label>; prints "<swift test exit code> <distinct 'line N' count> <'◇' count> <U+FFFD count>"
  rm -rf /tmp/pkg; cp -r "$here/pkg" /tmp/pkg
  ( cd /tmp/pkg && timeout 900 swift test --disable-swift-testing ) > "/tmp/$1.log" 2>&1
  local rc=$? f="/tmp/$1.log"
  echo "$rc $(grep -oE 'line [0-9]+ ' "$f" | sort -u | wc -l) $(grep -o '◇' "$f" | wc -l) $(grep -o $'\xef\xbf\xbd' "$f" | wc -l)"
}
runner() { realpath "$(command -v swift-test)"; }
read -r rc lines marks bad < <(run stock)
echo "stock: swift-test is $(runner)"
if [ "$rc" = 0 ] && [ "$lines" -lt "$expected" ]; then echo "stock: lost $((expected - lines)) of $expected lines (exit 0), as expected"
elif [ "$rc" = 0 ]; then echo "::warning::stock: all $expected lines arrived; the test proves less with this SwiftPM"
else echo "stock: exit $rc, other error"; tail -5 /tmp/stock.log; fi
install -m 0755 "$patched_spm" /usr/bin/swift-package || { echo "::error::could not install the patched swift-package"; echo "SUMMARY SC-0059 FAIL"; exit 1; }
[ "$(runner)" = /usr/bin/swift-package ] && cmp -s /usr/bin/swift-package "$patched_spm" \
  || { echo "::error::swift-test does not run the patched swift-package ($(runner))"; echo "SUMMARY SC-0059 FAIL"; exit 1; }
read -r rc lines marks bad < <(run patched)
if [ "$rc" = 0 ] && [ "$lines" = "$expected" ] && [ "$marks" = "$glyphs" ] && [ "$bad" = 0 ]; then
  echo "patched: all $expected lines, $glyphs characters, no U+FFFD"; echo "SUMMARY SC-0059 PASS"
else echo "::error::patched: exit $rc, $lines of $expected lines, $marks of $glyphs characters, $bad U+FFFD"; tail -20 /tmp/patched.log; echo "SUMMARY SC-0059 FAIL"; exit 1; fi
