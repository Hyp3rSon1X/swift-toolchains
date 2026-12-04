#!/bin/bash
# Usage: fetch.sh <workspace> <swift-repo> <swift-ref> <upstream-tag> [<llvm-project-repo> <llvm-project-ref>]
# Shallow checkouts of the trees swift-frontend is built from: the patched swift tree at <swift-ref> and the
# unmodified <upstream-tag> revisions of everything else (the release tags are the same name in every repo).
# With <llvm-project-ref>, llvm-project comes from <llvm-project-repo> at that commit instead (a fork with LLVM fixes).
set -euo pipefail
WS="$1"; SWIFT_REPO="$2"; SWIFT_REF="$3"; TAG="$4"; LLVM_REPO="${5:-}"; LLVM_REF="${6:-}"
[ -z "$LLVM_REF" ] || [ -n "$LLVM_REPO" ] || { echo "::error::llvm-project ref without repo"; exit 1; }
mkdir -p "$WS"; cd "$WS"
clone() { git clone -q --depth 1 --branch "$TAG" "https://github.com/$1.git" "$2" 2>&1 | grep -v '^Note: switching\|^You are in\|^changes\|^state\|^do so\|^$\|^ *git switch\|^Or undo\|^Turn off\|^If you want' || true; }
fetch_ref() { mkdir "$2" && git -C "$2" init -q && git -C "$2" fetch -q --depth 1 "https://github.com/$1.git" "$3" && git -C "$2" checkout -q FETCH_HEAD; }
if [ -n "$LLVM_REF" ]; then fetch_ref "$LLVM_REPO" llvm-project "$LLVM_REF" & else clone swiftlang/llvm-project llvm-project & fi
clone swiftlang/swift-cmark cmark &
clone swiftlang/swift-syntax swift-syntax &
clone swiftlang/swift-experimental-string-processing swift-experimental-string-processing &
fetch_ref "$SWIFT_REPO" swift "$SWIFT_REF" &
wait
for d in swift llvm-project cmark swift-syntax swift-experimental-string-processing; do
  [ -e "$d/.git" ] || { echo "::error::checkout of $d failed"; exit 1; }
  echo "$d $(git -C "$d" rev-parse HEAD)"
done
[ "$(git -C swift rev-parse HEAD)" = "$SWIFT_REF" ] || { echo "::error::swift is not at $SWIFT_REF"; exit 1; }
[ -z "$LLVM_REF" ] || [ "$(git -C llvm-project rev-parse HEAD)" = "$LLVM_REF" ] || { echo "::error::llvm-project is not at $LLVM_REF"; exit 1; }
