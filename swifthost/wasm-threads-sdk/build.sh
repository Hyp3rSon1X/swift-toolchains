#!/bin/bash
# swift-6.4.4-RELEASE wasm32-unknown-wasip1 + wasip1-threads stdlib packages and Swift SDK.
# Hosts: macOS arm64 (run inside build-slot) or Linux x86_64/aarch64 (a dev space; host Swift 6.4 on PATH).
# Usage: build.sh [--dry-run]
set -uo pipefail
W=${W:?set W to the build directory}
export TOOLCHAIN_VERSION=swift-6.4.4-RELEASE
export SWIFT_BUILD_ROOT=$W/build
cd $W/src
case $(uname -s) in
  Darwin)
    export PATH=/opt/homebrew/bin:$PATH
    HOST=(--llvm-targets-to-build="AArch64;WebAssembly"
      --host-target macosx-arm64 --stdlib-deployment-targets=macosx-arm64
      --swift-darwin-supported-archs arm64 --skip-ios --skip-tvos --skip-watchos --skip-xros
      --skip-early-swift-driver --swift-driver --install-swift-driver --swiftsyntax --install-swiftsyntax);;
  Linux)
    # The new driver needs Foundation; on Linux build-script builds it early with the host toolchain instead
    # (the SDK bundle contains no driver). swift-syntax for the compiler comes from the in-tree CMake build.
    # The compiler links libdispatch.so on Linux; --install-libdispatch puts it next to the installed stdlib.
    case $(uname -m) in x86_64) L=X86;; aarch64) L=AArch64;; *) echo "unsupported host $(uname -m)"; exit 2;; esac
    HOST=(--llvm-targets-to-build="$L;WebAssembly" --libdispatch --install-libdispatch);;
  *) echo "unsupported host $(uname -s)"; exit 2;;
esac
S=$(date +%s)
swift/utils/build-script --release --no-assertions --no-swift-stdlib-assertions \
  --build-subdir=wasm \
  --build-wasi-stdlib \
  "${HOST[@]}" \
  --skip-build-benchmarks --skip-test-wasi-stdlib --skip-test-swift --skip-test-cmark --skip-test-libdispatch --skip-test-foundation --skip-test-xctest \
  --no-llvm-include-tests --build-embedded-stdlib=0 --build-embedded-stdlib-cross-compiling=0 \
  --skip-build-lldb --install-llvm --llvm-install-components="llvm-ar;llvm-ranlib;llvm-nm;llvm-objdump;clang;clang-resource-headers;builtins;runtimes;clang-features-file;lld" --install-swift \
  --extra-cmake-options="-DSWIFT_TOOLCHAIN_VERSION=swift-6.4.4-RELEASE -DSWIFT_APPEND_VC_REV=OFF" \
  --jobs "${BUILD_SLOT_JOBS:-4}" "$@"
echo "build-script exit $? after $(( $(date +%s) - S ))s"
