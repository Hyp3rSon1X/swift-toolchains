#!/bin/bash
# Usage: fetch.sh <workspace> <swift-repo> <swift-ref> <upstream-tag> [<llvm-project-repo> <llvm-project-ref>]
# Shallow checkouts of the trees swift-frontend is built from: the patched swift tree at <swift-ref> and the
# unmodified <upstream-tag> revisions of everything else (the release tags are the same name in every repo).
# With <llvm-project-ref>, llvm-project comes from <llvm-project-repo> at that commit instead (a fork with LLVM fixes).
# <swift-ref> and <llvm-project-ref> are full commit SHAs (the checked-out HEAD must equal them).
set -euo pipefail
WS="$1"; SWIFT_REPO="$2"; SWIFT_REF="$3"; TAG="$4"; LLVM_REPO="${5:-}"; LLVM_REF="${6:-}"
[ -z "$LLVM_REF" ] || [ -n "$LLVM_REPO" ] || { echo "::error::llvm-project ref without repo"; exit 1; }
mkdir -p "$WS"; cd "$WS"
clone() { git clone -q --depth 1 --branch "$TAG" "https://github.com/$1.git" "$2" 2>&1 | grep -v '^Note: switching\|^You are in\|^changes\|^state\|^do so\|^$\|^ *git switch\|^Or undo\|^Turn off\|^If you want' || true; }
fetch_ref() { mkdir "$2" && git -C "$2" init -q && git -C "$2" fetch -q --depth 1 "https://github.com/$1.git" "$3" && git -C "$2" checkout -q FETCH_HEAD; }
pids=()
if [ -n "$LLVM_REF" ]; then fetch_ref "$LLVM_REPO" llvm-project "$LLVM_REF" & else clone swiftlang/llvm-project llvm-project & fi; pids+=($!)
clone swiftlang/swift-cmark cmark & pids+=($!)
clone swiftlang/swift-syntax swift-syntax & pids+=($!)
clone swiftlang/swift-experimental-string-processing swift-experimental-string-processing & pids+=($!)
fetch_ref "$SWIFT_REPO" swift "$SWIFT_REF" & pids+=($!)
failed=0; for p in "${pids[@]}"; do wait "$p" || failed=1; done   # clone() masks its own errors; the checks below catch those
[ "$failed" = 0 ] || { echo "::error::a source fetch failed"; exit 1; }
for d in swift llvm-project cmark swift-syntax swift-experimental-string-processing; do
  [ -e "$d/.git" ] || { echo "::error::checkout of $d failed"; exit 1; }
  h=$(git -C "$d" rev-parse --verify -q HEAD) || { echo "::error::$d has no checked-out commit"; exit 1; }
  echo "$d $h"
done
[ "$(git -C swift rev-parse HEAD)" = "$SWIFT_REF" ] || { echo "::error::swift is not at $SWIFT_REF"; exit 1; }
[ -z "$LLVM_REF" ] || [ "$(git -C llvm-project rev-parse HEAD)" = "$LLVM_REF" ] || { echo "::error::llvm-project is not at $LLVM_REF"; exit 1; }
