#!/bin/bash
# Runs inside the official Swift image of the matching version, called by build.sh when the manifest sets
# DISPATCH_SWIFT_CHANGED_OBJECTS (SC-0080). Usage: swift-part.sh <libdispatch-source> <out-dir>
#   Environment: SWIFT_UPSTREAM_TAG, DISPATCH_SWIFT_CHANGED_OBJECTS (comma-separated member names of libswiftDispatch.a).
# Rebuilds the Swift half of libdispatch, libswiftDispatch.so and .a, the way swift.org does (same folders, same CMake version).
# The build must first give the official libraries from the official sources; then only the named objects may differ.
set -euo pipefail
SRC="$1"; OUT="$2"; HERE="$(cd "$(dirname "$0")" && pwd)"
: "${SWIFT_UPSTREAM_TAG:?}" "${DISPATCH_SWIFT_CHANGED_OBJECTS:?}"
export DEBIAN_FRONTEND=noninteractive
# swift.org's builds use CMake 3.30.2. Ubuntu's 3.28 compiles the Swift files as one whole module: another library.
apt-get install -y -qq ninja-build python3-venv >/dev/null
python3 -m venv /tmp/cmake-venv && /tmp/cmake-venv/bin/pip install -q cmake==3.30.2 2>&1 | grep -v notice || true
CM=/tmp/cmake-venv/bin/cmake; "$CM" --version | head -1
WS=/home/build-user; S="$WS/swift-corelibs-libdispatch"; ARCH="$(uname -m)"
shared="$WS/build/buildbot_linux/libdispatch-linux-$ARCH"; static="$WS/build/buildbot_linux/libdispatch_static-linux-$ARCH"
[ ! -e "$S" ] || { echo "::error::$S exists already"; exit 1; }
mkdir -p "$WS/build/buildbot_linux"

build() { # <install dir>: configures and builds both variants from $S, installs them below <install dir>
  rm -rf "$shared" "$static"
  local b shared_libs
  for b in "$shared" "$static"; do
    shared_libs=YES; [ "$b" = "$shared" ] || shared_libs=NO
    { "$CM" -S "$S" -B "$b" -G Ninja -DCMAKE_BUILD_TYPE=Release -DENABLE_SWIFT=YES -DBUILD_TESTING=OFF -DBUILD_SHARED_LIBS=$shared_libs \
        -DCMAKE_C_COMPILER=clang -DCMAKE_CXX_COMPILER=clang++ -DCMAKE_Swift_COMPILER=swiftc -DCMAKE_INSTALL_PREFIX=/usr -DCMAKE_INSTALL_LIBDIR=lib \
      && "$CM" --build "$b" --parallel "$(nproc)" && DESTDIR="$1" "$CM" --install "$b"; } > /tmp/swift-part.log 2>&1 || { tail -40 /tmp/swift-part.log; exit 1; }
  done
}
compare() { python3 "$HERE/../stdlib/compare.py" "$@"; }
libs=(usr/lib/swift/linux/libswiftDispatch.so usr/lib/swift_static/linux/libswiftDispatch.a)

git clone -q --depth 1 --branch "$SWIFT_UPSTREAM_TAG" https://github.com/swiftlang/swift-corelibs-libdispatch.git "$S"
echo "official sources: $(git -C "$S" rev-parse HEAD)"
build /tmp/swift-part-official
for l in "${libs[@]}"; do compare same "/$l" "/tmp/swift-part-official/$l" || { echo "::error::$l: the build does not give the official library"; exit 1; }; done

# The same folder again, now with the fork's sources.
rm -rf "$S"; mkdir "$S"; cp -r "$SRC/." "$S/"; rm -rf "$S/.git"
build /tmp/swift-part-patched
for l in "${libs[@]}"; do
  compare changed "$DISPATCH_SWIFT_CHANGED_OBJECTS" "/$l" "/tmp/swift-part-patched/$l" || { echo "::error::$l: more than $DISPATCH_SWIFT_CHANGED_OBJECTS changed"; exit 1; }
done
install -D -m 0755 "/tmp/swift-part-patched/${libs[0]}" "$OUT/${libs[0]}"
install -D -m 0644 "/tmp/swift-part-patched/${libs[1]}" "$OUT/${libs[1]}"
{
  echo "component: libswiftDispatch (Swift part of libdispatch)"
  echo "source: $(git -c safe.directory="*" -C "$SRC" rev-parse HEAD 2>/dev/null || echo unknown)"
  echo "arch: $ARCH"
  echo "compiler: $(swiftc --version 2>&1 | grep -m1 'Swift version')"
  echo "check: the official sources gave the official libraries; changed objects: $DISPATCH_SWIFT_CHANGED_OBJECTS"
  (cd "$OUT" && sha256sum "${libs[@]}")
} > "$OUT/MANIFEST-libswiftDispatch.txt"
cat "$OUT/MANIFEST-libswiftDispatch.txt"
