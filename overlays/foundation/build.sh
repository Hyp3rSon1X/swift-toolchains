#!/bin/bash
# Runs inside the official Swift image of the matching version.
# Usage: build.sh <corelibs-foundation-src> <deps-dir> <out-dir>
#   <deps-dir> holds checkouts named swift-foundation, swift-foundation-icu, swift-collections at the revisions
#   the official release pins (swift utils/update_checkout/update-checkout-config.json).
# Rebuilds swift-corelibs-foundation (shared + static, Release) against the image's own toolchain, the way
# build-script-impl does (-D_SwiftFoundation_SourceDIR etc.), and keeps only libFoundation.so / libFoundation.a:
# the patched code lives in swift-corelibs-foundation's own Sources/Foundation, the sibling libraries
# (FoundationEssentials, FoundationInternationalization, _FoundationICU, FoundationNetworking, FoundationXML)
# are built from unchanged sources and stay the image's copies. The overlay is a drop-in only if the exported
# symbols and SONAME of both kept libraries equal the image's.
# KEEP_FOUNDATION_ESSENTIALS=1 (the manifest sets SWIFT_FOUNDATION_REF, i.e. <deps-dir>/swift-foundation is a patched fork,
# SC-0057) additionally keeps libFoundationEssentials.so / libFoundationEssentials.a, built from that swift-foundation
# tree, under the same checks (symbols, SONAME, NEEDED equal to the image's). Unset: behaviour is unchanged.
# KEEP_FOUNDATION_NETWORKING=1 (set in the manifest: the corelibs-foundation fork patches Sources/FoundationNetworking, SC-0070)
# additionally keeps libFoundationNetworking.so / libFoundationNetworking.a. Same checks, except that symbols naming the internal
# class URLSession._MultiHandle (SC-0070 splits it in two) or the private class _SocketSources (SC-0083; in the .a only, where two
# of its methods are no longer inlined) may differ; every other symbol must equal the image's.
set -euo pipefail
SRC="$1"; DEPS="$2"; OUT="$3"
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq && apt-get install -y -qq cmake ninja-build binutils libxml2-dev libcurl4-openssl-dev >/dev/null

common=(-G Ninja -DCMAKE_BUILD_TYPE=Release
        -DCMAKE_C_COMPILER=clang -DCMAKE_CXX_COMPILER=clang++ -DCMAKE_Swift_COMPILER="$(command -v swiftc)"
        -DSwiftFoundation_MACRO=/usr/lib/swift/host/plugins
        -D_SwiftFoundation_SourceDIR="$DEPS/swift-foundation"
        -D_SwiftFoundationICU_SourceDIR="$DEPS/swift-foundation-icu"
        -D_SwiftCollections_SourceDIR="$DEPS/swift-collections"
        -DENABLE_TESTING=NO)
# $ORIGIN install RPATH keeps the stock RUNPATH so the replacement resolves its siblings like the image's copy.
cmake -S "$SRC" -B /tmp/b-shared "${common[@]}" -DBUILD_SHARED_LIBS=YES \
      -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON '-DCMAKE_INSTALL_RPATH=$ORIGIN' >/dev/null
# FoundationEssentials is a dependency of Foundation, but is named so the libraries to keep are built explicitly.
targets=(Foundation); [ "${KEEP_FOUNDATION_ESSENTIALS:-}" != 1 ] || targets+=(FoundationEssentials)
[ "${KEEP_FOUNDATION_NETWORKING:-}" != 1 ] || targets+=(FoundationNetworking)
cmake --build /tmp/b-shared --target "${targets[@]}" --parallel "$(nproc)"
cmake -S "$SRC" -B /tmp/b-static "${common[@]}" -DBUILD_SHARED_LIBS=NO >/dev/null
cmake --build /tmp/b-static --target "${targets[@]}" --parallel "$(nproc)"

so=$(find /tmp/b-shared -name libFoundation.so -type f | head -1)
a=$(find /tmp/b-static -name libFoundation.a -type f | head -1)
stock_so=/usr/lib/swift/linux/libFoundation.so
stock_a=/usr/lib/swift_static/linux/libFoundation.a

keep_fe=0
if [ "${KEEP_FOUNDATION_ESSENTIALS:-}" = 1 ]; then
  keep_fe=1
  fe_so=$(find /tmp/b-shared -name libFoundationEssentials.so -type f | head -1)
  fe_a=$(find /tmp/b-static -name libFoundationEssentials.a -type f | head -1)
  [ -n "$fe_so" ] && [ -n "$fe_a" ] || { echo "::error::build produced no libFoundationEssentials (so='$fe_so' a='$fe_a')"; exit 1; }
  fe_stock_so=/usr/lib/swift/linux/libFoundationEssentials.so
  fe_stock_a=/usr/lib/swift_static/linux/libFoundationEssentials.a
fi

keep_fn=0
if [ "${KEEP_FOUNDATION_NETWORKING:-}" = 1 ]; then
  keep_fn=1
  fn_so=$(find /tmp/b-shared -name libFoundationNetworking.so -type f | head -1)
  fn_a=$(find /tmp/b-static -name libFoundationNetworking.a -type f | head -1)
  [ -n "$fn_so" ] && [ -n "$fn_a" ] || { echo "::error::build produced no libFoundationNetworking (so='$fn_so' a='$fn_a')"; exit 1; }
  fn_stock_so=/usr/lib/swift/linux/libFoundationNetworking.so
  fn_stock_a=/usr/lib/swift_static/linux/libFoundationNetworking.a
fi

mkdir -p "$OUT/usr/lib/swift/linux" "$OUT/usr/lib/swift_static/linux" "$OUT/checks"
syms() { nm "$@" 2>/dev/null | awk 'NF>=3 && $2 ~ /^[TDBRWV]$/ {print $3}' | LC_ALL=C sort -u; }
syms -D --defined-only "$stock_so" > "$OUT/checks/foundation-shared-stock.txt"
syms -D --defined-only "$so"       > "$OUT/checks/foundation-shared-built.txt"
syms -g --defined-only "$stock_a"  > "$OUT/checks/foundation-static-stock.txt"
syms -g --defined-only "$a"        > "$OUT/checks/foundation-static-built.txt"
if [ "$keep_fe" = 1 ]; then
  syms -D --defined-only "$fe_stock_so" > "$OUT/checks/foundationessentials-shared-stock.txt"
  syms -D --defined-only "$fe_so"       > "$OUT/checks/foundationessentials-shared-built.txt"
  syms -g --defined-only "$fe_stock_a"  > "$OUT/checks/foundationessentials-static-stock.txt"
  syms -g --defined-only "$fe_a"        > "$OUT/checks/foundationessentials-static-built.txt"
fi
if [ "$keep_fn" = 1 ]; then
  syms -D --defined-only "$fn_stock_so" > "$OUT/checks/foundationnetworking-shared-stock.txt"
  syms -D --defined-only "$fn_so"       > "$OUT/checks/foundationnetworking-shared-built.txt"
  syms -g --defined-only "$fn_stock_a"  > "$OUT/checks/foundationnetworking-static-stock.txt"
  syms -g --defined-only "$fn_a"        > "$OUT/checks/foundationnetworking-static-built.txt"
fi
soname() { readelf -d "$1" | sed -n 's/.*(SONAME).*\[\(.*\)\]/\1/p'; }
needed() { readelf -d "$1" | sed -n 's/.*(NEEDED).*\[\(.*\)\]/\1/p' | sort; }

fail=0
if ! diff -u "$OUT/checks/foundation-shared-stock.txt" "$OUT/checks/foundation-shared-built.txt"; then echo "::error::libFoundation.so symbol set differs"; fail=1; fi
if ! diff -u "$OUT/checks/foundation-static-stock.txt" "$OUT/checks/foundation-static-built.txt"; then echo "::error::libFoundation.a symbol set differs"; fail=1; fi
if [ "$(soname "$stock_so")" != "$(soname "$so")" ]; then echo "::error::SONAME differs"; fail=1; fi
if ! diff <(needed "$stock_so") <(needed "$so"); then echo "::error::NEEDED set differs"; fail=1; fi
if [ "$keep_fe" = 1 ]; then
  if ! diff -u "$OUT/checks/foundationessentials-shared-stock.txt" "$OUT/checks/foundationessentials-shared-built.txt"; then echo "::error::libFoundationEssentials.so symbol set differs"; fail=1; fi
  # Static archive only: the symbols listed in essentials-static-allowed-missing.txt may be absent from the rebuilt archive
  # (stock minus built must be a subset of the list), nothing may be added (built minus stock empty). The shared .so
  # check above has no allowlist.
  allow="$(dirname "$0")/essentials-static-allowed-missing.txt"
  grep -v '^#' "$allow" | grep -v '^$' | LC_ALL=C sort -u > "$OUT/checks/essentials-allowed.txt"
  LC_ALL=C comm -23 "$OUT/checks/foundationessentials-static-stock.txt" "$OUT/checks/foundationessentials-static-built.txt" > "$OUT/checks/essentials-static-missing.txt"
  LC_ALL=C comm -13 "$OUT/checks/foundationessentials-static-stock.txt" "$OUT/checks/foundationessentials-static-built.txt" > "$OUT/checks/essentials-static-added.txt"
  if [ -s "$OUT/checks/essentials-static-added.txt" ] || [ -n "$(LC_ALL=C comm -23 "$OUT/checks/essentials-static-missing.txt" "$OUT/checks/essentials-allowed.txt")" ]; then
    diff -u "$OUT/checks/foundationessentials-static-stock.txt" "$OUT/checks/foundationessentials-static-built.txt" || true
    echo "::error::libFoundationEssentials.a symbol set differs beyond the allowlist"; fail=1
  else
    echo "libFoundationEssentials.a: allowed missing symbols (see essentials-static-allowed-missing.txt): $(wc -l < "$OUT/checks/essentials-static-missing.txt")"
    sed 's/^/allowed-missing: /' "$OUT/checks/essentials-static-missing.txt"
    # Proof that nothing else in the image references them: no undefined reference in any other Swift library, nor in
    # the rebuilt libFoundation.a/.so (the stock libFoundationEssentials and libFoundation are replaced, so skipped).
    if [ -s "$OUT/checks/essentials-static-missing.txt" ]; then
      refs=""
      for f in /usr/lib/swift_static/linux/*.a /usr/lib/swift/linux/*.so "$a" "$so"; do
        case "$f" in */libFoundationEssentials.*|/usr/lib/*/libFoundation.a|/usr/lib/*/libFoundation.so) continue ;; esac
        nm -u "$f" > /tmp/nm-u.txt || { echo "::error::nm -u failed on $f"; exit 1; }
        rc=0; hit=$(grep -F -f "$OUT/checks/essentials-static-missing.txt" /tmp/nm-u.txt) || rc=$?
        [ "$rc" -le 1 ] || { echo "::error::grep failed (exit $rc) on $f"; exit 1; }
        [ -z "$hit" ] || refs="$refs$f: $hit"$'\n'
      done
      if [ -n "$refs" ]; then echo "$refs" | head; echo "::error::an allowed-missing symbol is referenced by another library"; fail=1
      else echo "nm -u proof: no undefined reference to the allowed-missing symbols in /usr/lib/swift_static/linux/*.a, /usr/lib/swift/linux/*.so, rebuilt libFoundation.a/.so"; fi
    fi
  fi
  if [ "$(soname "$fe_stock_so")" != "$(soname "$fe_so")" ]; then echo "::error::libFoundationEssentials SONAME differs"; fail=1; fi
  if ! diff <(needed "$fe_stock_so") <(needed "$fe_so"); then echo "::error::libFoundationEssentials NEEDED set differs"; fail=1; fi
fi
if [ "$keep_fn" = 1 ]; then
  fn_internal='_MultiHandle|14_SocketSources'
  for k in shared static; do
    s="$OUT/checks/foundationnetworking-$k-stock.txt"; b="$OUT/checks/foundationnetworking-$k-built.txt"
    [ -s "$s" ] && [ -s "$b" ] || { echo "::error::libFoundationNetworking $k: empty symbol list"; fail=1; }
    if ! diff -u <(grep -vE "$fn_internal" "$s") <(grep -vE "$fn_internal" "$b"); then echo "::error::libFoundationNetworking $k symbol set differs outside URLSession._MultiHandle and _SocketSources"; fail=1; fi
    echo "libFoundationNetworking $k: $(LC_ALL=C comm -23 "$s" "$b" | wc -l) _MultiHandle and _SocketSources symbols gone, $(LC_ALL=C comm -13 "$s" "$b" | wc -l) new, all others identical to stock" | tee "$OUT/checks/foundationnetworking-$k-diff.txt"
  done
  # No other library of the image may refer to the classes whose symbols changed.
  for f in /usr/lib/swift_static/linux/*.a /usr/lib/swift/linux/*.so "$a" "$so"; do
    case "$f" in */libFoundationNetworking.*) continue ;; esac
    nm -u "$f" > /tmp/nm-u.txt 2>/dev/null || { echo "::error::nm -u failed on $f"; fail=1; }
    if grep -E "$fn_internal" /tmp/nm-u.txt; then echo "::error::$f refers to URLSession._MultiHandle or _SocketSources"; fail=1; fi
  done
  if [ "$(soname "$fn_stock_so")" != "$(soname "$fn_so")" ]; then echo "::error::libFoundationNetworking SONAME differs"; fail=1; fi
  if ! diff <(needed "$fn_stock_so") <(needed "$fn_so"); then echo "::error::libFoundationNetworking NEEDED set differs"; fail=1; fi
fi
[ "$fail" = 0 ] || exit 1

install -m 0755 "$so" "$OUT/usr/lib/swift/linux/libFoundation.so"
install -m 0644 "$a"  "$OUT/usr/lib/swift_static/linux/libFoundation.a"
if [ "$keep_fe" = 1 ]; then
  install -m 0755 "$fe_so" "$OUT/usr/lib/swift/linux/libFoundationEssentials.so"
  install -m 0644 "$fe_a"  "$OUT/usr/lib/swift_static/linux/libFoundationEssentials.a"
fi
if [ "$keep_fn" = 1 ]; then
  install -m 0755 "$fn_so" "$OUT/usr/lib/swift/linux/libFoundationNetworking.so"
  install -m 0644 "$fn_a"  "$OUT/usr/lib/swift_static/linux/libFoundationNetworking.a"
fi
{
  if [ "$keep_fe" = 1 ]; then
    echo "component: foundation (swift-corelibs-foundation: libFoundation.so, libFoundation.a; swift-foundation: libFoundationEssentials.so, libFoundationEssentials.a)"
  else
    echo "component: foundation (swift-corelibs-foundation: libFoundation.so, libFoundation.a)"
  fi
  [ "$keep_fn" != 1 ] || echo "also: libFoundationNetworking.so, libFoundationNetworking.a (same source tree)"
  echo "source: $(git -c safe.directory="*" -C "$SRC" rev-parse HEAD 2>/dev/null || echo unknown)"
  for d in swift-foundation swift-foundation-icu swift-collections; do echo "dep $d: $(git -c safe.directory="*" -C "$DEPS/$d" rev-parse HEAD 2>/dev/null || echo unknown)"; done
  echo "arch: $(uname -m)"
  echo "compiler: $(clang --version | head -1); $(swiftc --version 2>&1 | head -1)"
  echo "shared symbols: $(wc -l < "$OUT/checks/foundation-shared-built.txt") (identical to stock)"
  echo "static symbols: $(wc -l < "$OUT/checks/foundation-static-built.txt") (identical to stock)"
  if [ "$keep_fe" = 1 ]; then
    echo "essentials shared symbols: $(wc -l < "$OUT/checks/foundationessentials-shared-built.txt") (identical to stock)"
    echo "essentials static symbols: $(wc -l < "$OUT/checks/foundationessentials-static-built.txt") (stock minus $(wc -l < "$OUT/checks/essentials-static-missing.txt") allowlisted internal specializations)"
  fi
  [ "$keep_fn" != 1 ] || cat "$OUT"/checks/foundationnetworking-{shared,static}-diff.txt
  (cd "$OUT" && sha256sum usr/lib/swift/linux/libFoundation.so usr/lib/swift_static/linux/libFoundation.a)
  [ "$keep_fe" != 1 ] || (cd "$OUT" && sha256sum usr/lib/swift/linux/libFoundationEssentials.so usr/lib/swift_static/linux/libFoundationEssentials.a)
  [ "$keep_fn" != 1 ] || (cd "$OUT" && sha256sum usr/lib/swift/linux/libFoundationNetworking.so usr/lib/swift_static/linux/libFoundationNetworking.a)
} > "$OUT/MANIFEST-foundation.txt"
cat "$OUT/MANIFEST-foundation.txt"
