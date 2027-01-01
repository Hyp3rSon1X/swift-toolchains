#!/bin/bash
# Runs the static reproducers built by build-repros.sh. Usage: run-repros.sh <dir> [official-attempts]
# Official-SDK binaries are informational (SC-0001 should crash with 139); patched-SDK binaries must all pass.
set -uo pipefail
D="$1"; N="${2:-6}"
[ -x /bin/echo ] && [ -x /bin/true ] && [ -x /bin/ls ] || { echo "need /bin/echo, /bin/true, /bin/ls"; exit 1; }
off_crash=0
for i in $(seq 1 "$N"); do
  timeout 60 "$D/sc0001-official" 20 16 /bin/echo dispatchio >/dev/null 2>&1; rc=$?
  echo "sc0001 official run $i: exit $rc"; [ "$rc" = 139 ] && { off_crash=$((off_crash+1)); break; }
done
pat_fail=0
for i in 1 2 3 4 5; do
  timeout 120 "$D/sc0001-patched" 30 16 /bin/echo dispatchio > /tmp/out.txt 2>&1; rc=$?
  echo "sc0001 patched run $i: exit $rc $(tail -1 /tmp/out.txt)"; [ "$rc" = 0 ] || pat_fail=$((pat_fail+1))
done
off2=0; pat2=0
for i in 1 2 3; do
  timeout 120 "$D/sc0002-official" 4000 3000 8 50 > /tmp/out.txt 2>&1; rc=$?
  echo "sc0002 official run $i: exit $rc $(tail -1 /tmp/out.txt)"; [ "$rc" = 0 ] || off2=$((off2+1))
  timeout 120 "$D/sc0002-patched" 4000 3000 8 50 > /tmp/out.txt 2>&1; rc=$?
  echo "sc0002 patched run $i: exit $rc $(tail -1 /tmp/out.txt)"; [ "$rc" = 0 ] || pat2=$((pat2+1))
done
# SC-0057 binaries exist only for releases that rebuild libFoundationEssentials.a. The official one is informational
# (should print WRONG LENGTH), the patched one must print OK.
pat57="n/a"
# KEEP_FOUNDATION_ESSENTIALS=1 (passed in by the workflow) means the release must have them.
if [ "${KEEP_FOUNDATION_ESSENTIALS:-}" = 1 ] && { [ ! -x "$D/sc0057-patched" ] || [ ! -x "$D/sc0057-official" ]; }; then
  echo "sc0057 binaries missing although libFoundationEssentials.a is rebuilt"; pat57=1
elif [ -x "$D/sc0057-patched" ]; then
  A57="$(head -c 6000 /dev/zero | tr '\0' x)"
  "$D/sc0057-official" "$A57" > /tmp/out.txt 2>&1; echo "sc0057 official: exit $? $(tail -1 /tmp/out.txt)"
  "$D/sc0057-patched" "$A57" > /tmp/out.txt 2>&1; rc=$?
  echo "sc0057 patched: exit $rc $(tail -1 /tmp/out.txt)"
  grep '^maps' /tmp/out.txt | sed 's/^/sc0057 patched /'
  if [ "$rc" = 0 ] && [ "$(tail -1 /tmp/out.txt)" = OK ]; then pat57=0; else pat57=1; fi
fi
# SC-0070: the SDK contains libcurl 8.15, so releasing a URLSession after an HTTPS request aborts with the official SDK
# (it must crash in at least one mode, otherwise the test proves nothing and fails) and must work with the patched one.
off70="n/a"; pat70="n/a"
if [ "${KEEP_FOUNDATION_NETWORKING:-}" = 1 ] || [ -x "$D/sc0070-patched" ]; then
  off70=0; pat70=0
  if [ ! -x "$D/sc0070-patched" ] || [ ! -x "$D/sc0070-official" ]; then echo "sc0070 binaries missing although libFoundationNetworking.a is rebuilt"; pat70=1
  elif ! { apt-get update -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq openssl python3 ca-certificates >/dev/null; } || ! "$(dirname "$0")/../SC-0070-urlsession-multihandle/start-server.sh"; then echo "sc0070: no test server"; pat70=1
  else
    for m in handler close delegate; do
      timeout 90 "$D/sc0070-official" $m https://127.0.0.1:8443 20 > /tmp/out.txt 2>&1; rc=$?
      echo "sc0070 official $m: exit $rc $(tail -1 /tmp/out.txt | cut -c1-160)"; [ "$rc" -lt 128 ] || off70=$((off70+1))
    done
    for m in handler close delegate parallel cancel; do for i in 1 2 3; do
      timeout 90 "$D/sc0070-patched" $m https://127.0.0.1:8443 20 > /tmp/out.txt 2>&1; rc=$?
      echo "sc0070 patched $m run $i: exit $rc $(tail -1 /tmp/out.txt | cut -c1-160)"; [ "$rc" = 0 ] || pat70=$((pat70+1))
    done; done
    [ "$off70" -gt 0 ] || { echo "sc0070: the official SDK did not crash, the test proves nothing"; pat70=$((pat70+1)); }
  fi
fi
# SC-0083: with the official SDK some of the 20000 sources must never fire (in one of three runs at least), with the patched one all must.
off83="n/a"; pat83="n/a"
if [ "${TEST_SC0083:-}" = 1 ]; then
  off83=0; pat83=0
  if [ ! -x "$D/sc0083-patched" ] || [ ! -x "$D/sc0083-official" ]; then echo "sc0083 binaries missing"; pat83=1
  elif ! { command -v python3 >/dev/null || { apt-get update -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq python3 >/dev/null; }; } || ! "$(dirname "$0")/../SC-0083-urlsession-resolver-pipe/start-server.sh"; then echo "sc0083: no test server"; pat83=1
  else
    for i in 1 2 3; do
      timeout 300 "$D/sc0083-official" sources http://sc0083.test:8083/ 20000 > /tmp/out.txt 2>&1; rc=$?
      echo "sc0083 official run $i: exit $rc $(tail -1 /tmp/out.txt | cut -c1-160)"
      if grep -q ' [1-9][0-9]* of 20000 sources never fired' /tmp/out.txt; then off83=1; break; fi
    done
    [ "$off83" = 1 ] || { echo "sc0083: the official SDK lost no source, the test proves nothing"; pat83=1; }
    for a in "sources 20000" "sources 20000" "descriptors 600"; do set -- $a
      timeout 300 "$D/sc0083-patched" $1 http://sc0083.test:8083/ $2 > /tmp/out.txt 2>&1; rc=$?
      echo "sc0083 patched $1: exit $rc $(tail -1 /tmp/out.txt | cut -c1-240)"; [ "$rc" = 0 ] || { head -5 /tmp/out.txt; pat83=$((pat83+1)); }
    done
  fi
fi
# SC-0078: the official SDK's program must crash at least once (a race, about 1 to 3 of 100 runs), the patched one never.
off78="n/a"; pat78="n/a"
if [ -n "${STDLIB_CHANGED_OBJECTS:-}" ] || [ -x "$D/sc0078-patched" ]; then
  if [ ! -x "$D/sc0078-patched" ] || [ ! -x "$D/sc0078-official" ]; then echo "sc0078 binaries missing although libswiftCore.a is rebuilt"; pat78=1
  else
    . "$(dirname "$0")/../SC-0078-null-superclass-race/loop.sh"
    loop "sc0078 official" 1 1500 "$D/sc0078-official"; off78=$crashes/$runs; pat78=0
    { [ "$crashes" -gt 0 ] && [ "$other" = 0 ]; } || { echo "sc0078: the official SDK did not crash as expected, the test proves nothing"; pat78=1; }
    loop "sc0078 patched" 0 1500 "$D/sc0078-patched"; pat78=$((pat78+crashes+other))
  fi
fi
# SC-0080: with the official SDK the 7 cases that read through DispatchData's subscript must leak, with the patched one none.
off80="n/a"; pat80="n/a"
if [ -n "${DISPATCH_SWIFT_CHANGED_OBJECTS:-}" ] || [ -x "$D/sc0080-patched" ]; then
  pat80=0
  for t in official patched; do
    timeout 60 "$D/sc0080-$t" > /tmp/out.txt 2>&1; rc=$?; leaks=$(sed -n 's/^RESULT leaks=//p' /tmp/out.txt)
    echo "sc0080 $t: exit $rc, ${leaks:-no result} cases leak"
    if [ $t = official ]; then off80=${leaks:-none}; [ "$rc" = 1 ] && [ "$leaks" = 7 ] || { cat /tmp/out.txt; echo "sc0080: the official SDK did not leak as expected, the test proves nothing"; pat80=1; }
    else [ "$rc" = 0 ] && [ "$leaks" = 0 ] || { cat /tmp/out.txt; pat80=1; }; fi
  done
fi
echo "SUMMARY $(uname -m) sc0001_official_crashes=$off_crash sc0001_patched_failures=$pat_fail/5 sc0002_official_failures=$off2/3 sc0002_patched_failures=$pat2/3 sc0057_patched_failures=$pat57 sc0070_official_crashes=$off70 sc0070_patched_failures=$pat70 sc0083_official_loses_sources=$off83 sc0083_patched_failures=$pat83 sc0078_official_crashes=$off78 sc0078_patched_failures=$pat78 sc0080_official_leaks=$off80 sc0080_patched_failures=$pat80"
[ "$pat_fail" = 0 ] && [ "$pat2" = 0 ] && [ "$pat57" != 1 ] && { [ "$pat70" = 0 ] || [ "$pat70" = n/a ]; } && { [ "$pat83" = 0 ] || [ "$pat83" = n/a ]; } && { [ "$pat78" = 0 ] || [ "$pat78" = n/a ]; } && { [ "$pat80" = 0 ] || [ "$pat80" = n/a ]; }
