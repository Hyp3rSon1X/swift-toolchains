#!/bin/bash
# Runs inside a throwaway container of the official image. Usage: source-compat.sh <overlay-dir> <repo> <ref> <test|build>
# Builds a public Swift package with the patched swift-frontend: debug with tests, then release; "test" also runs the
# tests. When a step fails, the same step runs with the official compiler: only a step that passes there and fails with
# the patched compiler counts. Used by .github/workflows/source-compat.yml.
set -uo pipefail
overlay="$1"; repo="$2"; ref="$3"; mode="$4"
FE=/usr/bin/swift-frontend
cp "$FE" /tmp/stock-frontend
(apt-get update -qq && apt-get install -y -qq libsqlite3-dev libncurses-dev zip) >/tmp/apt.log 2>&1 || { tail -5 /tmp/apt.log; exit 1; }
git -c advice.detachedHead=false clone -q --depth 1 --branch "$ref" "https://github.com/$repo" /tmp/src || exit 1
cd /tmp/src || exit 1
echo "package: $repo $ref $(git rev-parse HEAD)"

step() { # <label> <name>: runs one step, log in /tmp/<label>-<name>.log
  local log="/tmp/$1-$2.log" s=$SECONDS r
  case "$2" in
    debug)   timeout 5400 swift build --build-tests >"$log" 2>&1 ;;
    test)    timeout 2400 swift test --skip-build >"$log" 2>&1 ;;
    release) timeout 5400 swift build -c release >"$log" 2>&1 ;;
  esac; r=$?
  echo "$1 $2: exit $r, $((SECONDS-s)) s"
  return $r
}
errors() { grep -nE "error:|multiple definitions|Stack dump|recorded an issue|failed after" "/tmp/$1-$2.log" | grep -vE "Test case passing" | cut -c1-400 | sed "s/^/$1 $2 log: /" | head -20; }
use() { install -m 0755 "$1" "$FE"; rm -rf .build; echo "frontend: $(sha256sum "$FE" | cut -c1-16)"; }

steps=(debug); [ "$mode" = test ] && steps+=(test); steps+=(release)
use "$overlay/usr/bin/swift-frontend"
failed=()
for s in "${steps[@]}"; do
  step patched "$s" && continue
  failed+=("$s"); errors patched "$s"; tail -15 "/tmp/patched-$s.log"
done
if [ ${#failed[@]} = 0 ]; then echo "SUMMARY $repo $ref: patched passes ${steps[*]}"; exit 0; fi

use /tmp/stock-frontend; new=()
for s in "${steps[@]}"; do
  if step stock "$s"; then case " ${failed[*]} " in *" $s "*) new+=("$s");; esac; else errors stock "$s"; fi
done
echo "SUMMARY $repo $ref: patched fails ${failed[*]}; new with the patched compiler: ${new[*]:-none}"
[ ${#new[@]} = 0 ]
