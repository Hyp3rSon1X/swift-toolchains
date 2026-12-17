#!/bin/bash
# Run after ../fetch-src.sh: switches $W/src/swift and $W/src/llvm-project to the fork commits that carry the tail-call
# picks and the Mutex fix (branch hyp3r/wasm-sdk/6.4.4 in Hyp3rSon1X/swift and Hyp3rSon1X/llvm-project), and
# $W/src/wasi-libc to the fork commit that exports __stack_limit (branch hyp3r/wasm-sdk/6.4.2 in Hyp3rSon1X/wasi-libc:
# Swift 6.4.4 pins the same wasi-libc as 6.4.2, wasi-sdk-31), then applies build-system.patch to swift.
# Usage: W=<build dir> use-forks.sh
set -euo pipefail
W=${W:?set W to the build directory}
HERE=$(cd "$(dirname "$0")" && pwd)
SWIFT=50f35e58c260aaa6eb3d6b38edc77331fc24bde0
LLVM=890f392d18a599e63330f5264158ce4e79e4a0dd
WASI_LIBC=85613c6915f511541354e6f285e6d6a59900581d
sw() { # repo-dir fork-url commit branch
  git -C "$W/src/$1" fetch --quiet "$2" "$3" 2>/dev/null || git -C "$W/src/$1" fetch --quiet "$2" "$4"
  git -C "$W/src/$1" checkout --quiet --detach "$3"
  test "$(git -C "$W/src/$1" rev-parse HEAD)" = "$3"
}
sw swift https://github.com/Hyp3rSon1X/swift.git $SWIFT hyp3r/wasm-sdk/6.4.4
sw llvm-project https://github.com/Hyp3rSon1X/llvm-project.git $LLVM hyp3r/wasm-sdk/6.4.4
sw wasi-libc https://github.com/Hyp3rSon1X/wasi-libc.git $WASI_LIBC hyp3r/wasm-sdk/6.4.2
git -C "$W/src/swift" apply "$HERE/build-system.patch"
echo "swift $(git -C "$W/src/swift" rev-parse --short=12 HEAD) + build-system.patch, llvm-project $(git -C "$W/src/llvm-project" rev-parse --short=12 HEAD), wasi-libc $(git -C "$W/src/wasi-libc" rev-parse --short=12 HEAD)"
