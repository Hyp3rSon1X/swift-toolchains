#!/bin/bash
# Compiles this repository's samples for SC-0072 (a closure silently runs another closure's body) and SC-0073 (a typed
# error passed on as another type) through SwiftHostCompiler for WebAssembly and runs them in iwasm. Also compiles one
# file to two output paths and compares the objects (SC-0063: the object contained a hash of the path).
#
#   run-compiler-fixes.sh <swifthost_drv> <sdk-target-dir> <iwasm> <macro-module.wasm> <libmacro_host.dylib> [work-dir]
#
# <swifthost_drv>  wasm-threads-sdk/test/swifthost_drv.c, linked against the macosx slice to test
# <sdk-target-dir> .../wasm32-unknown-wasip1 or .../wasm32-unknown-wasip1-threads of a Swift 6.4.4 wasm SDK
# <macro-module>   swift-builtin-macros-<version>-wasm32-wasip1.wasm (#expect); <libmacro_host.dylib>: macros/host
#
# 14 cases: six samples and the two paths, at -Onone and -O. Exit status 0 when all pass. swifthost-6.4.4-1 is the
# control that must fail: macro, mismatch, twovars, valid, mapped and paths are affected, isolated passes there too.
# In macro and mismatch only the later closure is checked: a failed #expect outside a test prints nothing.
set -uo pipefail
DRV=$1 SDK=$(cd "$2" && pwd) IWASM=$3 MACROS=$4 HOST=$5
WORK=${6:-$(mktemp -d)}; mkdir -p "$WORK"
rm -rf "$WORK/modcache" # modules of another release load here without an error
TESTS=$(cd "$(dirname "$0")/../../tests" && pwd)
SW=$SDK/swift.xctoolchain/usr/lib/swift_static
TRIPLE=$(basename "$SDK")
LIBDIR=$SDK/WASI.sdk/lib/${TRIPLE/-unknown/}
# libTesting.a needs these too (wasm-ld takes only the members it needs).
LIBS=(-lswiftObservation -lswiftSynchronization -lswift_Concurrency -lswiftWASILibc -lswift_Builtin_float
  -lFoundationEssentials -l_FoundationCollections -l_FoundationCShims -lwasi-emulated-getpid)
CFLAGS=() LDFLAGS=() RUN=()
if [[ $TRIPLE == *-threads ]]; then
  CFLAGS=(-Xcc -matomics -Xcc -mbulk-memory -Xcc -mthread-model -Xcc posix -Xcc -pthread -Xcc -ftls-model=local-exec -Xcc -mtail-call)
  LDFLAGS=(--import-memory --export-memory --shared-memory --max-memory=1073741824 -lpthread)
  RUN=(--stack-size=1048576)
fi

want() { case $1 in
  macro) echo "PICK 2|";;
  mismatch) echo "CONTAINS true|";;
  twovars) echo "VARS 1 2 one two|";;
  valid) echo "erased: from concrete|upcast: sub|composed: from tagged|marker: SendableConcreteError|";;
  mapped) echo "mapped x|agent n|object 8|";;
  isolated) echo "isolated caught x|isolated caught x|";; # Swift tasks run on the main thread here (cooperative executor)
  *) echo "no expectation for $1";;
esac; }

step() { # <label> <entry point> <dir>: the arguments are in <dir>/<entry point>.args
  local rc
  "$DRV" "$2" "$3/$2.args" "$3/$2.out" "$3/$2.err" 2>> "$3/drv.log" && return 0
  rc=$?
  echo "$1: FAIL $2 exit $rc $(grep -m1 -E 'error:|Assertion' "$3/$2.err" | sed 's/^.*error: /error: /' | cut -c1-120)"; return 1
}

compile() { # <label> <dir under tests> <sample> <language mode> <opt> <dir>: writes <dir>/main.o
  local d=$6 opt=()
  rm -rf "$d"; mkdir -p "$d"
  [[ $5 == -O ]] && opt=(-O -enable-default-cmo)
  printf '%s\n' swift-frontend -c "$TESTS/$2/$3.swift" -target "$TRIPLE" -disable-objc-interop -sdk "$SDK/WASI.sdk" \
    -resource-dir "$SW" -use-static-resource-dir -module-cache-path "$WORK/modcache" -no-color-diagnostics \
    -Xcc -fno-color-diagnostics -empty-abi-descriptor -no-auto-bridging-header-chaining -module-name main \
    -swift-version "$4" -in-process-plugin-server-path "$HOST" -load-resolved-plugin "$MACROS##TestingMacros" \
    ${opt[@]+"${opt[@]}"} ${CFLAGS[@]+"${CFLAGS[@]}"} -o "$d/main.o" > "$d/frontend.args"
  step "$1" frontend "$d"
}

run() { # <dir under tests> <sample> <language mode> <opt>
  local d="$WORK/$2$4" label="$2 $4" o rc
  compile "$label" "$1" "$2" "$3" "$4" "$d" || return 1
  printf '%s\n' swift-autolink-extract "$d/main.o" -o "$d/main.autolink" > "$d/autolink.args"
  step "$label" autolink "$d" || return 1
  { printf '%s\n' wasm-ld -m wasm32 "-L$SW/wasi" "-L$LIBDIR" "$LIBDIR/crt1-command.o" "$SW/wasi/wasm32/swiftrt.o" "$d/main.o"
    grep -v '^$' "$d/main.autolink"
    printf '%s\n' -lswiftSwiftOnoneSupport "${LIBS[@]}" -ldl -lc++ -lc++abi -lm -lwasi-emulated-mman -lwasi-emulated-signal \
      -lwasi-emulated-process-clocks --error-limit=0 --threads=1 --global-base=4096 --table-base=4096 \
      -z stack-size=131072 ${LDFLAGS[@]+"${LDFLAGS[@]}"} -lc "$SW/clang/lib/wasip1/libclang_rt.builtins-wasm32.a" \
      -o "$d/main.wasm"; } > "$d/ld.args"
  step "$label" ld "$d" || return 1
  "$IWASM" ${RUN[@]+"${RUN[@]}"} "$d/main.wasm" > "$d/run.txt" 2>&1; rc=$?
  o=$(grep -aE '^(PICK|CONTAINS|VARS|erased|upcast|composed|marker|mapped|agent|object|isolated)' "$d/run.txt" | tr '\n' '|')
  if [[ $rc == 0 && $o == "$(want "$2")" ]]; then echo "$label: pass"; return 0; fi
  echo "$label: FAIL exit $rc, printed \"$o\" ($(tail -1 "$d/run.txt" | cut -c1-100))"; return 1
}

paths() { # <opt>: the same file to two output paths must give the same object
  local label="paths $1" a="$WORK/paths$1/one" b="$WORK/paths$1/two" n
  compile "$label" SC-0072-closure-discriminators twovars 5 "$1" "$a" || return 1
  compile "$label" SC-0072-closure-discriminators twovars 5 "$1" "$b" || return 1
  if cmp -s "$a/main.o" "$b/main.o"; then echo "$label: pass"; return 0; fi
  n=$(cmp -l "$a/main.o" "$b/main.o" | wc -l | tr -d ' ')
  echo "$label: FAIL $n bytes differ"; return 1
}

bad=0
for opt in -Onone -O; do
  for s in macro mismatch twovars; do run SC-0072-closure-discriminators $s 5 $opt || bad=$((bad + 1)); done
  for s in valid mapped isolated; do run SC-0073-typed-throws-conversion $s 6 $opt || bad=$((bad + 1)); done
  paths $opt || bad=$((bad + 1))
done
grep -h '^swifthost_version=' "$WORK/macro-Onone/drv.log" | sort -u
echo "SUMMARY $TRIPLE failures=$bad/14"
[[ $bad == 0 ]]
