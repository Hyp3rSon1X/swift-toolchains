# Swift 6.4.4 SDK for WebAssembly with threads

Builds a Swift SDK artifact bundle (`swift-6.4.4-RELEASE_wasm-threads`) for the target `wasm32-unknown-wasip1-threads`
from the `swift-6.4.4-RELEASE` sources. For 6.4.2 this directory alone built `swifthost-sdk-wasip1-threads-6.4.2-1`.

The releases since then come from [`tailcall/`](tailcall/README.md) (`swift-6.4.4-RELEASE_wasm-threads-tailcall`,
releases `swifthost-sdk-wasip1-threads-6.4.4-1`, and `-6.4.2-2` to `-8` before): the same target with WebAssembly tail
calls for async code, from swift, llvm-project and wasi-libc sources with fixes picked. It uses the scripts here with a
few extra steps.

Upstream already builds this target. `wasiswiftsdk.py` builds the threads stdlib, Foundation, swift-testing and XCTest,
but packages only `wasm32-unknown-wasip1` (`build_sdk=False` for threads). This recipe runs upstream's build and then
packages the threads target with the same swift-sdk-generator command.

## Steps

macOS arm64 (Xcode 27.3, cmake and ninja on PATH), or Linux x86_64/aarch64 (a Swift 6.4 toolchain on PATH with its
clang, cmake, ninja, python3, git, zip):

```
export W=<empty build directory>
./fetch-src.sh          # swift-6.4.4-RELEASE scheme refs; LOCAL_CHECKOUT=<update-checkout tree> makes worktrees instead of clones
./build.sh              # upstream build-script --build-wasi-stdlib
./gen-sdk.sh wasm32-unknown-wasip1-threads   # swift-sdk-generator 6.4.4, run with the host's swift
./package.sh            # drops the Embedded variant (none is built for this triple), deterministic zip
```

`build.sh` picks its options by host:
- macOS: LLVM targets AArch64 and WebAssembly; macOS arm64 is the only host stdlib; the new driver and swift-syntax are
  built and installed. About 1 h at 4 jobs on an M-class Mac.
- Linux: LLVM targets the host's (X86 or AArch64) and WebAssembly. The new driver is built early with the host
  toolchain (it needs Foundation), and libdispatch is built and installed next to the stdlib, because the compiler links
  `libdispatch.so` on Linux. If the host toolchain is installed under `/usr`, move `/usr/include/swift` aside first:
  its headers collide with the in-tree `SwiftBridging` module.

Differences from upstream's own build:
- swiftpm is not built, so the generator runs with the host `swift`. Its arguments are the same as in `wasiswiftsdk.py`.
- LLVM builds only the targets above.
- No tests are run, and wasmkit is not built: upstream uses it only to run the wasm stdlib tests.
- The threads bundle has no Embedded Swift variant.

`SWIFT_TOOLCHAIN_VERSION=swift-6.4.4-RELEASE` is set, so the modules record "Swift version 6.4.4
(swift-6.4.4-RELEASE)". `SWIFT_COMPILER_VERSION` stays empty, as in swift.org builds. The serialization revision check
applies only to compilers that set it.

## Tests (`test/`)

The probes are:
- `p1`: a TaskGroup of 100 tasks;
- `p2`: four pthreads adding to a Synchronization `Atomic<Int>`;
- `p3`: a `Mutex` shared by four pthreads;
- `p4`: Foundation (`Date`, `JSONEncoder`).

Scripts:
- `run-swiftorg.sh <label> <bundle-dir>` compiles and links the probes with the swift.org `swiftc`. It expects the
  swift.org pkg expanded at `$W/tools/swiftorg-6.4.4`.
- `run-swifthost.sh <label> <bundle-dir>` does the same through SwiftHostCompiler, using `swifthost_drv.c` built
  against the macos-arm64 slice at `$W/tools/swifthost_drv`.
- `run-iwasm.sh <dir>` runs the results in WAMR 2.4.5 `iwasm` built with `-DWAMR_BUILD_LIB_WASI_THREADS=1`.

Each probe is linked twice: with the toolset's linker flags (imported shared memory), and with
`--shared-memory --export-memory --max-memory=N` without `--import-memory`. `wasminfo.py` shows where the memory comes
from and the start function.
