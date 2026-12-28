# Swift 6.4.4 SDK for WebAssembly with threads and tail calls

This is the recipe for the `swift-6.4.4-RELEASE_wasm-threads-tailcall` Swift SDK artifact bundle. The target is
`wasm32-unknown-wasip1-threads`, like the plain threads SDK built by the parent directory, but async code uses real tail
calls.

## Why

Swift 6.4.4 has no `swifttailcc` for WebAssembly. Async functions use `swiftcc`, so every continuation is an ordinary
call. Each `await` that does not suspend nests one frame on the WebAssembly stack, for example an inline actor hop, an
executor switch, or an async call that returns at once. A loop of about 1,700 such awaits overflows a 1 MiB stack, and
long hop chains corrupt memory before that.

With the WebAssembly tail-call proposal enabled (`-mtail-call`), the pieces fit together:
- clang accepts `swiftasynccall` for the runtime;
- Swift IRGen emits `swifttailcc` with `musttail`;
- the backend lowers every continuation to `return_call`.

The stack depth then stays flat: 10,000,000 awaits and 1,000,000 actor hops run in a 64 KiB stack.

## Sources

Same as the parent recipe (`../fetch-src.sh`, tag `swift-6.4.4-RELEASE`), except for three repositories. The swift and
llvm-project branches carry the same commits as the 6.4.2 ones (`hyp3r/wasm-sdk/6.4.2`, last built as
`swifthost-sdk-wasip1-threads-6.4.2-8`), rebased onto `swift-6.4.4-RELEASE`; none of them is in 6.4.4.
"Changes in -3" to "Changes in -8" below describe the 6.4.2 releases that added them.

- `swift`: Hyp3rSon1X/swift, branch `hyp3r/wasm-sdk/6.4.4`, `50f35e58c260aaa6eb3d6b38edc77331fc24bde0`.
  It is `swift-6.4.4-RELEASE` (`92e53ed5986f`) plus five cherry-picks and four fixes of our own:
  - `5d967e76101f8c3b780b91f572a6b24e263bd5fb`, swiftlang/swift#88074, "Wasm: add tests for swiftasyncc tail calls".
    Tests only; the next pick's test edits need it.
  - `6e6dddc6577e2965c1ea09b8cd5f7cc24c58f77b`, swiftlang/swift#93062, "[IRGen] Preserve async-context attributes in
    concurrency runtime metadata". It adds `swiftasync` to the declarations of `swift_task_switch` and
    `swift_asyncLet_finish`. Without it, the backend gives the declaration and the runtime definition different wasm
    signatures, and every actor hop or `async let` produces an invalid module.
  - `4b06cc43dc0b04ee2315b9734feaca3c56a5c1b7`, swiftlang/swift#93586, "[Concurrency] Don't sleep while the
    cooperative executor has jobs to run".
  - `a85dd57594b1d4c77eef78b351d1f0f97dbddd3c`, "[Synchronization] Take the wasm Mutex as contended after waiting"
    (not yet upstream). See "Changes in -3".
  - `1b15fe8346a53cc45616678a6f36a7190c527d70`, swiftlang/swift#94088, "[Runtime] Fix _swift_stdlib_immortalize producing
    objects that revert to regular refcounting". See "Changes in -5".
  - `1cab45dabc7ba8a0df7eb5afd73298e853683514`, "[Runtime] Define _swift_stdlib_immortalize with the C calling
    convention" (not yet upstream). See "Changes in -5".
  - `a18d16671733b4a1e562ed79fd707ccc425ff014`, "[Serialization] Serialize differentiability witnesses in a deterministic
    order" (not yet upstream). See "Changes in -6".
  - `e62e930c97ceae312b74b7dd6501e62dc15ee78f`, "[Serialization] Serialize functions referenced only by debug info in a
    deterministic order" (not yet upstream). It changes no file of the bundle (it concerns Embedded Swift modules, which
    the bundle does not have).
  - `50f35e58c260aaa6eb3d6b38edc77331fc24bde0`, swiftlang/swift#92018, "[wasm] Enable multi-threaded wasi-threads
    Concurrency". See "Changes in -8".

  This is the commit of the released SDK. The branch has since gained the compiler fixes of `swifthost-6.4.4-2`
  (`288ebd623b4a9e8b752637c9469e3fa3fc761b6b`), for the next SDK release. A rebuild with them (2026-12-28) gave the same
  code, apart from the hash of the output path and the number in one closure's name, so there is no new release for them (see "Changes in swifthost-6.4.4-2" in `../../README.md`).
- `llvm-project`: Hyp3rSon1X/llvm-project, branch `hyp3r/wasm-sdk/6.4.4`,
  `890f392d18a599e63330f5264158ce4e79e4a0dd`. It is `swift-6.4.4-RELEASE` (`b665d3e35c3c`) plus three cherry-picks:
  - `68ec3e66a7f1d0d4c82fc3b7a11d4715cf629503`, swiftlang/llvm-project#12648 (a squash of llvm/llvm-project#188296
    and #203330), "Wasm: support tail calls in `CallingConv::SwiftTail`".
  - `213eb105ba4ec60b6935f9ebed66d737c1f90145`, llvm/llvm-project#230073, "[WebAssembly] Preserve tail-call pseudos
    during stack-protector splitting". Without it, a tail call in a function with a stack protector is invalid.
  - `890f392d18a599e63330f5264158ce4e79e4a0dd`, llvm/llvm-project#227491, "[WebAssembly] Do not tail call with byval
    arguments". Without it, a struct passed by value in tail position points into a released frame.
- `wasi-libc`: Hyp3rSon1X/wasi-libc, branch `hyp3r/wasm-sdk/6.4.2`, `85613c6915f511541354e6f285e6d6a59900581d`, the
  same commit as in 6.4.2: Swift 6.4.4 pins the same wasi-libc (`2fc32bc81b9f`). It adds one commit of our own,
  "Export a per-thread __stack_limit global on wasi-threads" (not yet upstream). See "Changes in -4".

`build-system.patch` touches `utils/swift_build_support` only. It adds `-mtail-call` (C/C++) and `-Xcc -mtail-call`
(Swift) to the threads stdlib and runtime, and to the threads builds of libxml2, Foundation (swift-foundation,
swift-corelibs-foundation, FoundationICU), swift-testing and XCTest. The plain `wasm32-unknown-wasip1` target keeps
upstream's flags.

## Changes in -3

`swifthost-sdk-wasip1-threads-6.4.2-3` fixes a lost wakeup in `Synchronization.Mutex` on `wasm32-unknown-wasip1-threads`
(`stdlib/public/Synchronization/Mutex/WasmImpl.swift`). A waiter that had been woken took the lock with a plain
`compareExchange(0, 1)`, so the lock word said "locked, nobody waiting". When another waiter was still asleep, the
`unlock` of the new owner then skipped `memory.atomic.notify`, and that sleeper was never woken. The program hangs at 0 %
CPU. With four pthreads and 100,000 `withLock` calls each, the `-2` SDK hung in 18 of 20 runs. The fix is the
Linux/Drepper rule: after every wake, take the lock as contended (`exchange(.contended)`), so the next `unlock` always
wakes a waiter.

`-3` differs from `-2` in `libswiftSynchronization.a` only; the Synchronization module and interface files, the
compiler, llvm-project sources, build-system patch, toolset and every other file of the bundle are byte-identical. `_MutexHandle._lock()` is not
inlinable, so code compiled against `-2` is fixed by relinking against the `-3` archive.

The regression test is `test/stdlib/Synchronization/Mutex/WasmMutexHandoff.swift` in the swift fork commit (an
executable test for `OS=wasip1`, copied here as `test/WasmMutexHandoff.swift`). `test/mutex_stress.sh` is the SDK-level check.

## Changes in -4

`swifthost-sdk-wasip1-threads-6.4.2-4` lets a runtime detect a stack overflow on a pthread. wasi-libc gives a pthread a
stack from `malloc()` (by default min(main stack, 8 MiB)) with no guard below it, because there is no `mprotect`. Only
libc knows where that stack ends, so an overflow runs into the heap blocks below the stack and corrupts them silently
before anything traps.

The contract:
- A module that links `pthread_create` (it imports `wasi.thread-spawn`) exports a mutable i32 global `__stack_limit`.
  A module without the export has no limit. Code that starts no thread, including Swift concurrency's cooperative
  executor, does not link `pthread_create`.
- Each thread runs in its own instance, so the value is per thread: the lowest valid stack pointer of that pthread.
  That is the low end of the `malloc`'ed stack above the guard, or the low end of the buffer passed to
  `pthread_attr_setstack`, and equals `stackaddr - stacksize` from `pthread_getattr_np` (`pthread_attr_getstack`
  returns it as the address).
- `wasi_thread_start` sets `__stack_limit` before `__stack_pointer`, so the limit is in place when the thread's stack
  pointer is first written.
- The main thread, and every thread before `wasi_thread_start` runs, has `__stack_limit` 0, which means no limit.
- A runtime can check every write of `__stack_pointer`: trap when `limit != 0 && new_sp < limit`, with the export looked
  up once per instance.
- The default guard size on `wasm32-unknown-wasip1-threads` is now 8 KiB (it was 0). The guard is not protected; it is
  slack below `__stack_limit`. LLVM lets leaf functions with frames of up to 128 bytes store below the stack pointer
  without writing `__stack_pointer` back, so a check on `__stack_pointer` cannot see those stores; the guard keeps them
  out of the heap. `pthread_attr_setguardsize` now accepts nonzero sizes on this target (up to `SIZE_MAX/8`, as in
  musl; before, it returned `EINVAL` for anything but 0), so the slack can be enlarged and a size read with
  `pthread_attr_getguardsize` can be set again. `pthread_attr_setguardsize(0)` still gives no guard, and
  `pthread_attr_setstack` stacks have none.

`pthread_create` also computes the thread's `stack_size` from the 16-byte aligned stack top now, so that
`pthread_getattr_np` matches the limit exactly (before, the size could be up to 15 bytes too large).

`-4` differs from `-3` in two archives of `WASI.sdk/lib/wasm32-wasip1-threads` only; the compiler, the Swift and
Foundation libraries, module and interface files, the toolset and every other file of the bundle are byte-identical:
- `libc.a`: the code of `wasi_thread_start.s`, `pthread_create.c`, `pthread_attr_setguardsize.c` and `default_attr.c`
  (the 8 KiB default guard).
  The other members that include `pthread_impl.h` were recompiled with the fork's clang (`-3` still had objects
  built by the release clang); they differ in their `producers` section only.
- `libwasi-emulated-signal.a`: `strsignal.c` was recompiled the same way; its `producers` section differs, nothing else.

wasi-libc is a static archive, so code compiled against `-3` gets the limit by relinking against `-4`.

The regression test is `test/src/pthread_stack_limit.c` in the wasi-libc fork commit (registered for the threads
target in `test/CMakeLists.txt`), copied here as `test/stack_limit.c`. `test/stack_limit.sh` is the SDK-level check.

## Changes in -5

`swifthost-sdk-wasip1-threads-6.4.2-5` fixes `_swift_stdlib_immortalize` on WebAssembly (SC-0047). swift-collections 1.7.6
and later call it through `import SwiftShims` to make the empty `Deque` storage immortal. `RuntimeShims.h` declares it as a
plain C function, but `RefCount.cpp` defined it with `SWIFT_CC(swift)`. The WebAssembly backend gives a `swiftcc`
function two extra i32 parameters (`swiftself`, `swifterror`), so the definition had the type `(i32, i32, i32) -> ()`
and the callers' import `(i32) -> ()`. wasm-ld warns "function signature mismatch" (fatal with `--fatal-warnings`);
without the flag it replaces the call with a trap, and the program stops with `unreachable` at the first `Deque`.
Other targets pass the same registers either way, so the mismatch was invisible there.

- The definition now has the C calling convention, as the header says (`RefCount.cpp` includes `RuntimeShims.h`, so the
  compiler checks the two against each other). Swift callers already go through the Clang importer, and swift-collections'
  inlined call is compiled into released packages, so the header side is the one to keep.
- swiftlang/swift#94088 (backported): `setIsImmortal` left the strong extra count at 0, so the first release fell into the
  slow path and the object became mortal again (word `0x800000ff` to `0x7ffffeff` on wasm32). It now keeps count 2
  (`0x800004ff`).
- Audit: every function declared in the 26 installed `SwiftShims` headers is called from C and linked with
  `--fatal-warnings` against all SDK archives. `-4` has one mismatch (this function), `-5` none.

`-5` differs from `-4` in `libswiftCore.a` (one member, `RefCount.cpp.o`) and the two copies of `shims/RefCount.h`. Two
more files differ without a source change: `_Differentiation.swiftmodule` (serialization order is not deterministic) and
`libxml2-export.cmake` (written by a newer cmake). Code built against `-4` is fixed by relinking against `-5`.

The regression test is `test/Runtime/immortalize.swift` in the swift fork commit, and `test/immortalize.swift` here is
the SDK-level reproducer (swift-collections' call through `SwiftShims`, then the refcount word is checked).

## Changes in -6

`swifthost-sdk-wasip1-threads-6.4.2-6` makes every Swift module of the SDK byte-reproducible (SC-0048). The compiler
collected the differentiability witnesses to serialize in a hash set keyed by pointer and wrote them in iteration
order, so their order (and the order of the functions and type IDs they reference) followed heap addresses and changed
from run to run. Only `_Differentiation.swiftmodule` has witnesses, so it was the one SDK module that came out
different on every build; all others were already identical. The compiler now writes the witnesses in insertion order.

- `-6` differs from `-5` in the two copies of `_Differentiation.swiftmodule` only (same size, same content, stable
  record order). Every other file of the bundle, including `libswiftCore.a`, is identical to `-5`.
- Rebuilding the whole SDK from scratch a second time with the same compiler gives a byte-identical bundle and an
  identical zip. The `.swiftinterface` files and the C and C++ libraries were already reproducible.
- The regression test is `test/AutoDiff/Serialization/differentiability_witness_determinism.swift` in the swift fork
  commit (`-emit-module -enable-deterministic-check`).

## Changes in -7

`swifthost-sdk-wasip1-threads-6.4.2-7` adds `-fno-exceptions` to `cxxCompiler.extraCLIOptions` in `toolset.json` (C++
only; `cCompiler` and `swiftCompiler` are unchanged). The SDK's libc++abi has no exception runtime, while clang turns C++
exceptions on by default, so ordinary C++ (`std::map::at`, `std::function`, ...) failed to link with
`undefined symbol: __cxa_throw`. With the flag, libc++ aborts instead of throwing, and such code links.

- `-7` was produced from the `-6` zip with `retoolset.sh` (the toolset step only, then the same deterministic zip step as
  `package.sh`), not by a new build. Every other file of the bundle is byte-identical to `-6`.
- Consequence: C++ code with its own `try` or `throw` no longer compiles, with clang's errors
  `cannot use 'throw' with exceptions disabled` and `cannot use 'try' with exceptions disabled`. Such code has no
  working exception runtime in this SDK anyway.
- `package.sh` now writes the same toolset, so a fresh build of the recipe gives the `-7` bundle contents.
- The reference package `../test/cxx-reference` needs no manifest flag with `-7`.

## Changes in -8

`swifthost-sdk-wasip1-threads-6.4.2-8` lets the threads runtime tell the main pthread from other pthreads.
Up to `-7` the threads stdlib was built with `SWIFT_STDLIB_SINGLE_THREADED_CONCURRENCY=TRUE`, the setting of the
single-threaded WebAssembly targets, so the runtime took every pthread for the main thread. That did not matter while
all Swift code ran on the main thread, but code on other pthreads passed every main-actor check: `MainActor.assumeIsolated`
and the other dynamic isolation checks passed outside a task on any thread, and a `Task` created there got the main
thread's priority.

- The backport of swiftlang/swift#92018 builds the threads stdlib with `SWIFT_STDLIB_SINGLE_THREADED_CONCURRENCY=FALSE`
  and keeps the cooperative global executor (`SWIFT_CONCURRENCY_GLOBAL_EXECUTOR=singlethreaded`). The runtime now
  compares the current pthread with the main thread (`pthread_equal`). The plain `wasm32-unknown-wasip1` stdlib keeps
  `TRUE`. 6.4.2 has no shared wasm helper and no Emscripten product, so the defines went into `wasistdlib.py`.
- On a pthread other than the main thread, outside a task: `MainActor.assumeIsolated` traps with `Unexpected isolation
  context, expected to be executing on CooperativeExecutor`, and the thread priority the runtime reports
  there, which a new unstructured `Task` inherits, is `unspecified` instead of `userInitiated`. Inside a task, and on
  the main thread, nothing changes. A program that starts no pthreads sees no change. The main thread is the thread that
  ran the module's constructors (`_start`, or `_initialize` in a reactor module).
- The main executor is still the cooperative executor, which has no locks. A `DefaultExecutorFactory` that runs jobs on
  several pthreads must also provide its own `mainExecutor` (this was the same in `-7`).
- Swift 6 language mode: top-level code in `main.swift` is `@MainActor`, and a closure written there inherits that
  isolation, also as a `pthread_create` entry. The compiler checks the isolation at the closure's entry (SE-0423). Up to
  `-7` the check passed on every thread; from `-8` it traps on the new pthread, as on Linux. Use a global function or a
  `@Sendable` closure as the thread entry (`test/swift6_global_entry.swift`; `test/swift6_closure_entry.swift` traps).
- `-8` differs from `-7` in one file, the threads `libswift_Concurrency.a`, and in it in one member, `Actor.cpp.o`. The
  Swift modules, interfaces, `libswiftCore.a`, the toolset and every other file are byte-identical. Code built against
  `-7` gets the change by relinking against `-8`.
- New release asset `llvm-project-libcxx-Unicode-DFS-2016.txt`: four libc++ headers in the SDK
  (`__format/escaped_output_table.h`, `width_estimation_table.h`, `extended_grapheme_cluster_table.h`,
  `indic_conjunct_break_table.h`) carry the Unicode data license. The four notices are identical; the asset has the text.
- The regression test is `test/Concurrency/Runtime/wasi_threads_main_thread_isolation.swift` in the swift fork commit
  (upstream's test with the 6.4.2 diagnostic), copied here as `test/wasi_threads_main_thread_isolation.swift`.
  `test/isolation.sh` is the SDK-level check.

## Changes in 6.4.4-1

`swifthost-sdk-wasip1-threads-6.4.4-1` is `-8` moved to Swift 6.4.4:
- swift and llvm-project are `swift-6.4.4-RELEASE` with the same picks and fixes as `-8` (see "Sources"); wasi-libc is
  the same commit.
- The modules are Swift 6.4.4 modules: compile against this SDK with a 6.4.4 compiler that has the tail-call picks,
  such as SwiftHostCompiler `swifthost-6.4.4-1`. 6.4.2 compilers keep using the 6.4.2 SDKs.
- It was built on Linux x86_64 instead of macOS. `toolset.json` and `info.json` are the same as in `-8` apart from the
  version, and the file list differs only in two ways that come from the build host. The 16 clang headers `arm_*.h`
  are missing (clang generates them only when LLVM's ARM target is built, and they cannot be used for wasm32), and each
  stdlib module has an empty `.abi.json` stub next to it, as in swift.org's 6.4.4 wasm SDK.

## Steps (macOS arm64 or Linux, as for the parent recipe)

```
export W=<empty build directory>
../fetch-src.sh                                 # as for the plain threads SDK
./use-forks.sh                                  # swift, llvm-project and wasi-libc to the fork commits, applies build-system.patch
../build.sh                                     # upstream build-script --build-wasi-stdlib (see below for how it ends)
../gen-sdk.sh wasm32-unknown-wasip1-threads
./package.sh                                    # writes $W/dist-tailcall/swift-6.4.4-RELEASE_wasm-threads-tailcall.artifactbundle.zip
```

On macOS, `../build.sh` ends with `build-script exit 1` at the swiftsyntax `swift run` step. That is expected once all
WebAssembly products are built (the just-built toolchain has no `swift-run`). On Linux it ends with `build-script exit 0`
(there is no swiftsyntax step).

If `$W` already holds a build of other sources: the standalone stdlib builds do not depend on the compiler binary.
Delete `$W/build/wasm/wasithreadsstdlib-<host>` and `$W/build/wasm/wasiswiftsdk-<host>/*/wasm32-unknown-wasip1-threads`
(`<host>` is `macosx-arm64`, `linux-x86_64` or `linux-aarch64`)
before `../build.sh`, or nothing is recompiled with the new compiler. wasi-libc needs nothing deleted: its build
recompiles the objects whose sources changed.

Differences from the parent recipe:
- The swift, llvm-project and wasi-libc sources and `build-system.patch` described above.
- `package.sh` renames the bundle, artifact and info.json entry to `swift-6.4.4-RELEASE_wasm-threads-tailcall`. The
  triple stays the same, so select the SDK by its id.
- The toolset adds `-Xcc -mtail-call` to `swiftCompiler`, and `-mtail-call` to `cCompiler` and `cxxCompiler`.
- The Embedded variant is removed, as in the parent recipe.

## Using the SDK

- Compile Swift with `-Xcc -mtail-call` and C/C++ with `-mtail-call`. The toolset does this for SwiftPM.
- Code built without the flag is not supported. It links, but calls to `swift_continuation_await`
  (`withCheckedContinuation`, `withUnsafeContinuation`) trap. The caller's own frames also still nest.
- The Swift compiler needs the swift pick #93062, and its LLVM needs #12648, #230073 and #227491. SwiftHostCompiler has
  all four from `swifthost-6.4.4-1` on (for the 6.4.2 SDKs: `swifthost-6.4.2-3` and later). The swift.org 6.4.4 toolchain
  does not: with it, `-Xcc -mtail-call` has no effect on async code, which is the unsupported case above.
- The runtime needs the tail-call proposal. For WAMR, use `-DWAMR_BUILD_TAIL_CALL=1` and
  `-DWAMR_BUILD_LIB_WASI_THREADS=1`.

## Tests (`test/`)

The probes:
- `pa_await_loop.swift`: N awaits on an async function that never suspends (default 1,000,000);
- `pb_actor_hops.swift`: N calls from a detached task to an idle actor and back (default 100,000);
- `pe_patterns.swift`: 100,000 awaits each through these shapes: protocol witness, closure, throwing, generic,
  checked and unsafe continuation, `async let`, TaskGroup child, and `MainActor.run`;
- `pf_coop_timer.swift`: timing of a 20 ms sleep and of `Task.yield()` while a 1 s sleep is pending (swift#93586);
- `mutex_stress.sh <label> <swiftc> <bundle-dir> <bundle-id> <iwasm> [p3-runs ab-runs handoff-runs]` compiles three programs
  against the bundle and runs each many times with a timeout, counting hangs (see "Changes in -3"): `../../test/p3_mutex.swift`
  (four pthreads, 1,000 `withLock` each), `mutex_ab.swift std` (four pthreads, 100,000 each) and `WasmMutexHandoff.swift`
  (the swift repository's regression test);
- `byval.c`: structs passed by value in tail position, which must not become `return_call`, plus a control call that
  must;
- `stack_limit.c`: `__stack_limit` on the main thread (0) and on pthreads with default attributes, guards of 0, 8 KiB
  and 64 KiB, 64 KiB and 4 KiB `pthread_attr_setstack` buffers (the 4 KiB one gets its TLS allocated separately), and
  a detached thread, checked against `pthread_getattr_np` and the address of a local (see "Changes in -4");
- `immortalize.swift`: `_swift_stdlib_immortalize` through `import SwiftShims`, then unbalanced releases and 1,000
  retain/release pairs, checking that the refcount word does not change and deinit never runs (see "Changes in -5");
- `common.swift`: progress output for the probes, written to stderr.

Scripts:
- `run-probes.sh <label> <swiftc> <bundle-dir> <bundle-id> <tc|notc> <iwasm>` compiles pa, pb, pe and pf. It checks
  the link for signature-mismatch warnings, validates with node when node is installed, and runs each probe at a
  1 MiB and a 64 KiB stack.
- `run-swiftc.sh` and `run-swifthost.sh` build the parent's p1-p4 probes with a `swiftc` or with SwiftHostCompiler,
  with or without `-Xcc -mtail-call`. Each probe is linked with both link variants. `run-iwasm.sh <dir> <iwasm>` runs
  the results.
- `byval.sh <clang> <threads-sdk-dir> <out-dir> <iwasm>` compiles `byval.c` with `-mtail-call`, prints the
  `call`/`return_call` use of each function, and runs it.
- `stack_limit.sh <clang> <threads-sdk-dir> <out-dir> <iwasm> [swiftc]` compiles `stack_limit.c` with both link
  variants, checks with node that `__stack_limit` is an exported global, and runs it. With a `swiftc`, it also builds and
  runs `p1_taskgroup`, `p3_mutex` and a program without threads, and checks that a module exports `__stack_limit`
  exactly when it imports `wasi.thread-spawn`. It prints `stack_limit OK` when everything holds.
- `immortalize.sh <swiftc> <threads-sdk-dir> <out-dir> <iwasm>` builds `immortalize.swift` against the SDK with a plain and
  a `--fatal-warnings` link (no signature-mismatch warning allowed), runs both and prints `immortalize OK` when they
  pass. On `-4` the first link warns, the second fails, and the program traps.
- `isolation.sh <swiftc> <threads-sdk-dir> <out-dir> <iwasm>` builds `wasi_threads_main_thread_isolation.swift` against
  the SDK and runs it with `--max-threads=8`: `MainActor.assumeIsolated` must pass on the main thread and trap on a
  pthread. In Swift 6 mode it also builds `swift6_closure_entry.swift` (a top-level closure as `pthread_create` entry,
  must trap) and `swift6_global_entry.swift` (a global function, must run). It prints `isolation OK` when all hold; on
  `-7` the pthreads pass and it prints `isolation FAILED`.
- `validate.mjs <file.wasm>` compiles a module with V8. Its error names the function and the instruction, which is more
  precise than WAMR's loader message.

The probes need an `iwasm` (WAMR 2.4.5) built with `-DWAMR_BUILD_LIB_WASI_THREADS=1 -DWAMR_BUILD_TAIL_CALL=1
-DWAMR_BUILD_FAST_INTERP=1`.
