#!/bin/bash
# Packages one target with swift-sdk-generator (6.4.4 tag) the way wasiswiftsdk.py does, using the host's swift
# (Xcode's on macOS, the one on PATH on Linux; the just-built toolchain has no swift-run since swiftpm is not built).
# Usage: gen-sdk.sh wasm32-unknown-wasip1[-threads]
set -euo pipefail
W=${W:?set W to the build directory}
T=$1
M=${T#wasm32-unknown-}; M=wasm32-$M
case $(uname -s) in
  Darwin) SWIFT=(xcrun swift); H=macosx-arm64;;
  Linux) SWIFT=(swift); H=linux-$(uname -m);;
esac
P=$W/build/wasm/wasiswiftsdk-$H
export SWIFTCI_USE_LOCAL_DEPS=1 TOOLCHAIN_VERSION=swift-6.4.4-RELEASE
mkdir -p "$W/dist/gen"; cd "$W/dist/gen"
"${SWIFT[@]}" run --package-path $W/src/swift-sdk-generator --build-path $P \
  swift-sdk-generator make-wasm-sdk --swift-version swift-6.4.4-RELEASE --target $T \
  --target-swift-package-path $P/Toolchains/$T \
  --wasi-sysroot $W/build/wasm/wasi-sysroot/$M/sysroot
