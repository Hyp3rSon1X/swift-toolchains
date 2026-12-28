#!/bin/bash
# Standard library overlay: rebuilds libswiftCore with the runtime fixes of the patched swift tree (SC-0078). Only its C++ runtime
# objects named in STDLIB_CHANGED_OBJECTS may change.
# Runs inside the official Swift image of the matching version: its swiftc and clang built the official library too, so a rebuild
# with the official sources, flags and folders gives the official library again. The script checks that first (compare.py same),
# then builds the patched sources in the same tree and checks that nothing but the named objects changed (compare.py changed).
#
# Usage: build.sh linux      <llvm-build-dir> <out-dir>             libswiftCore.so and .a of the toolchain, native
#        build.sh static-sdk <llvm-build-dir> <out-dir> <sdk-dir>   libswiftCore.a of the Static Linux SDK, both architectures
#                                                                   (run it on x86_64 like the official build)
#   <llvm-build-dir>  output of overlays/swift-frontend/build.sh llvm (only its CMake configuration is used)
#   <sdk-dir>         the extracted official Static Linux SDK (the directory holding swift-sdk.json and musl-*.sdk/)
#   Environment: SWIFT_REF, SWIFT_UPSTREAM_TAG, STDLIB_CHANGED_OBJECTS (comma-separated member names).
# The sources (overlays/swift-frontend/fetch.sh) must be mounted where the official builds have them, because paths end up in the
# library: /home/build-user (linux) or /home/build-user/source/swift-project (static-sdk).
# The archives are the official files with the named objects replaced; the shared library is linked again.
set -euo pipefail
MODE="$1"; LLVM="$2"; OUT="$3"; here="$(cd "$(dirname "$0")" && pwd)"; HOST="$(uname -m)"
: "${SWIFT_REF:?}" "${SWIFT_UPSTREAM_TAG:?}" "${STDLIB_CHANGED_OBJECTS:?}"
IFS=, read -ra objects <<<"$STDLIB_CHANGED_OBJECTS"
compare() { python3 -I "$here/compare.py" "$@"; }
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq cmake ninja-build python3 libicu-dev libedit-dev libxml2-dev pkg-config uuid-dev zlib1g-dev libncurses-dev >/dev/null

flags="-Wno-unknown-warning-option -Werror=unguarded-availability-new -fno-stack-protector"
common=(-G Ninja -DCMAKE_C_COMPILER=clang -DCMAKE_CXX_COMPILER=clang++ -DCMAKE_Swift_COMPILER=/usr/bin/swiftc
  "-DCMAKE_C_FLAGS=$flags" "-DCMAKE_CXX_FLAGS=$flags" "-DCMAKE_C_FLAGS_RELWITHDEBINFO=-O2 -DNDEBUG" "-DCMAKE_CXX_FLAGS_RELWITHDEBINFO=-O2 -DNDEBUG"
  -DSWIFT_NATIVE_SWIFT_TOOLS_PATH=/usr/bin -DSWIFT_NATIVE_CLANG_TOOLS_PATH=/usr/bin -DSWIFT_NATIVE_LLVM_TOOLS_PATH=/usr/bin
  -DLLVM_ENABLE_ASSERTIONS=FALSE -DSWIFT_STDLIB_ASSERTIONS=FALSE -DSWIFT_BUILD_DYNAMIC_STDLIB=TRUE -DSWIFT_BUILD_DYNAMIC_SDK_OVERLAY=TRUE
  -DSWIFT_ENABLE_EXPERIMENTAL_DIFFERENTIABLE_PROGRAMMING=TRUE -DSWIFT_ENABLE_EXPERIMENTAL_CONCURRENCY=TRUE
  -DSWIFT_ENABLE_EXPERIMENTAL_CXX_INTEROP=TRUE -DSWIFT_ENABLE_CXX_INTEROP_SWIFT_BRIDGING_HEADER=TRUE
  -DSWIFT_ENABLE_EXPERIMENTAL_DISTRIBUTED=TRUE -DSWIFT_ENABLE_BACKTRACING=TRUE -DSWIFT_ENABLE_EXPERIMENTAL_OBSERVATION=TRUE
  -DSWIFT_ENABLE_SYNCHRONIZATION=TRUE -DSWIFT_ENABLE_VOLATILE=TRUE -DSWIFT_ENABLE_RUNTIME_MODULE=TRUE -DSWIFT_ENABLE_EXPERIMENTAL_STRING_PROCESSING=TRUE
  -DSWIFT_INCLUDE_TOOLS=FALSE -DSWIFT_INCLUDE_TESTS=FALSE -DSWIFT_INCLUDE_DOCS=FALSE -DSWIFT_BUILD_EXAMPLES=FALSE -DSWIFT_BUILD_PERF_TESTSUITE=FALSE
  -DSWIFT_ENABLE_DISPATCH=FALSE -DCMAKE_INSTALL_PREFIX=/usr/ "-DClang_DIR=$LLVM/lib/cmake/clang" "-DLLVM_DIR=$LLVM/lib/cmake/llvm"
  -DCLANG_VERSION_MAJOR=21 -DCLANG_VERSION_MINOR=0 -DCLANG_VERSION_PATCH=0 -DLLVM_VERSION_MAJOR=21 -DLLVM_VERSION_MINOR=0 -DLLVM_VERSION_PATCH=0
  -DSWIFT_BUILD_SWIFT_SYNTAX=FALSE -DSWIFT_HOST_VARIANT=linux -DSWIFT_HOST_VARIANT_SDK=LINUX "-DSWIFT_HOST_VARIANT_ARCH=$HOST")

# pairs: <official file>|<file in the build tree>|<file in <out-dir>>
case "$MODE" in
  linux)
    WS=/home/build-user; B="$WS/build/buildbot_linux/swift-linux-$HOST"
    common+=(-DCMAKE_BUILD_TYPE=Release -DSWIFT_SDKS=LINUX -DSWIFT_BUILD_STATIC_STDLIB=TRUE -DSWIFT_BUILD_STATIC_SDK_OVERLAY=TRUE)
    targets=("swiftCore-linux-$HOST" "swiftCore-linux-$HOST-static")
    pairs=("/usr/lib/swift/linux/libswiftCore.so|$B/lib/swift/linux/$HOST/libswiftCore.so|usr/lib/swift/linux/libswiftCore.so"
           "/usr/lib/swift_static/linux/libswiftCore.a|$B/lib/swift_static/linux/$HOST/libswiftCore.a|usr/lib/swift_static/linux/libswiftCore.a")
    manifest="$OUT/MANIFEST-stdlib.txt" ;;
  static-sdk)
    WS=/home/build-user/source/swift-project; B="/home/build-user/build/swift/Ninja-RelWithDebInfo/swift-linux-$HOST"
    sysroots=("$(cd "$4" && pwd)"/musl-*.sdk); musl="${sysroots[0]}"
    common+=(-DCMAKE_BUILD_TYPE=RelWithDebInfo "-DSWIFT_SDKS=LINUX;LINUX_STATIC" -DSWIFT_BUILD_STATIC_STDLIB=FALSE -DSWIFT_BUILD_STATIC_SDK_OVERLAY=FALSE
      "-DSWIFT_MUSL_PATH=$musl" "-DSWIFT_SDK_LINUX_STATIC_ARCHITECTURES=x86_64;aarch64" -DSWIFT_SHOULD_BUILD_EMBEDDED_STDLIB=NO -DLLVM_USE_LINKER=lld -DLLVM_NO_DEAD_STRIP=On)
    targets=(); pairs=()
    for arch in x86_64 aarch64; do
      # clang reads <triple>-clang.cfg next to itself, as in the official build.
      for driver in clang clang++; do
        rm -f "/usr/bin/$arch-swift-linux-musl-$driver.cfg"
        printf '%s\n' "--sysroot $musl/$arch" "-resource-dir $musl/$arch/usr/lib/swift/clang" "-target $arch-swift-linux-musl" \
          -rtlib=compiler-rt -stdlib=libc++ -fuse-ld=lld -unwindlib=libunwind -lc++abi -static > "/usr/bin/$arch-swift-linux-musl-$driver.cfg"
      done
      targets+=("swiftCore-linux-static-$arch-static")
      pairs+=("$musl/$arch/usr/lib/swift_static/linux-static/libswiftCore.a|$B/lib/swift_static/linux-static/$arch/libswiftCore.a|$arch/libswiftCore.a")
    done
    manifest="$OUT/MANIFEST-stdlib-static-sdk.txt" ;;
  *) echo "unknown mode $MODE" >&2; exit 2 ;;
esac
common+=("-DSWIFT_PATH_TO_CMARK_SOURCE=$WS/cmark" "-DSWIFT_PATH_TO_CMARK_BUILD=$(dirname "$LLVM")/cmark"
  "-DSWIFT_PATH_TO_STRING_PROCESSING_SOURCE=$WS/swift-experimental-string-processing" "-DSWIFT_PATH_TO_SWIFT_SYNTAX_SOURCE=$WS/swift-syntax")

git config --global --add safe.directory '*'
src() { git -C "$WS/swift" "$@"; }
[ "$(src rev-parse HEAD)" = "$SWIFT_REF" ] || { echo "::error::$WS/swift is not at $SWIFT_REF"; exit 1; }
src fetch -q --depth 1 https://github.com/swiftlang/swift.git "refs/tags/$SWIFT_UPSTREAM_TAG"
official=$(src rev-parse 'FETCH_HEAD^{commit}')
mkdir -p "$B" "$OUT" /tmp/official-build; log=/tmp/ninja.log
run_ninja() { ninja -C "$B" ${JOBS:+-j"$JOBS"} "${targets[@]}" > "$log" 2>&1 || { grep -aE 'error|FAILED' "$log" | cut -c1-400 | head -40; tail -5 "$log" | cut -c1-600; exit 1; }; }
object_sums() { find "$B" -name '*.o' -type f -exec sha256sum {} + | sort -k2; }

echo "== official sources ($SWIFT_UPSTREAM_TAG, $official)"
src checkout -q "$official"
cmake -S "$WS/swift" -B "$B" "${common[@]}" > /tmp/cmake.log 2>&1 || { tail -40 /tmp/cmake.log; exit 1; }
run_ninja
for p in "${pairs[@]}"; do IFS='|' read -r off built dest <<<"$p"; echo "$dest:"; compare same "$off" "$built"; done
object_sums > /tmp/before.txt

echo "== patched sources ($SWIFT_REF)"
src checkout -q "$SWIFT_REF"
changed_sources=$(src diff --name-only "$official" "$SWIFT_REF" -- stdlib include/swift/ABI include/swift/Demangling include/swift/Runtime include/swift/RemoteInspection include/swift/Threading lib/Demangling lib/Threading)
run_ninja
cut -c1-200 "$log" | tail -8
object_sums > /tmp/after.txt
# comm instead of diff: diff ends with status 1 when it finds a difference, which would stop the script here.
recompiled=$(LC_ALL=C comm -13 <(LC_ALL=C sort /tmp/before.txt) <(LC_ALL=C sort /tmp/after.txt) | sed 's#.*/##' | sort -u)
[ "$recompiled" = "$(printf '%s\n' "${objects[@]}" | sort -u)" ] || { echo "::error::objects that changed: $(echo $recompiled), expected: ${objects[*]}"; exit 1; }
for p in "${pairs[@]}"; do
  IFS='|' read -r off built dest <<<"$p"; mkdir -p "$(dirname "$OUT/$dest")"; echo "$dest:"
  compare changed "$STDLIB_CHANGED_OBJECTS" "$off" "$built" | tee /tmp/compare.txt
  if [ "${dest##*.}" = a ]; then
    d=$(mktemp -d); (cd "$d" && llvm-ar x "$built" "${objects[@]}")
    install -m 0644 "$off" "$OUT/$dest"
    (cd "$d" && llvm-ar --format=gnu rD "$OUT/$dest" "${objects[@]}")
    compare changed "$STDLIB_CHANGED_OBJECTS" "$off" "$OUT/$dest" > /dev/null || { echo "::error::$dest: the archive with the new objects is wrong"; exit 1; }
  else
    install -m "$(stat -c %a "$off")" "$built" "$OUT/$dest"
  fi
done

{
  echo "component: libswiftCore (standard library overlay, $MODE)"
  echo "swift: $SWIFT_REF; official sources: $SWIFT_UPSTREAM_TAG $official"
  echo "runtime sources that differ: $(echo $changed_sources)"
  echo "host: $HOST; $(clang --version | head -1); $(swiftc --version 2>&1 | head -1)"
  echo "check: a build from the official sources equals the official library; of all object files only ${objects[*]} changed with the patched sources"
  for p in "${pairs[@]}"; do IFS='|' read -r off built dest <<<"$p"; echo "$(sha256sum < "$OUT/$dest" | cut -d' ' -f1)  $dest (official: $(sha256sum < "$off" | cut -d' ' -f1))"; done
} > "$manifest"
cat "$manifest"
