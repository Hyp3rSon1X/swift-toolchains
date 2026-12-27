#!/bin/bash
# Runs inside a throwaway container of the official image. Usage: run.sh <patched swift-package>
# SC-0069: swift run warned "safeExec: signal(33, SIG_DFL) failed: Invalid argument" (also 32) on every start with glibc,
# which reserves those signals for itself (swiftlang/swift-package-manager#10962, fix #10876 open).
# Stock is informational (it should warn); with the patched swift-package the program must run without the warning, and
# signals the parent ignored must still be reset to their default for the program.
set -uo pipefail
patched_spm="$(realpath "$1")"
fail() { echo "::error::$1"; echo "SUMMARY SC-0069 FAIL"; exit 1; }
p=/tmp/pkg-sc0069; rm -rf $p; mkdir -p $p/Sources/hello
cat > $p/Package.swift <<'PKG'
// swift-tools-version:6.0
import PackageDescription
let package = Package(name: "hello", targets: [.executableTarget(name: "hello")])
PKG
cat > $p/Sources/hello/main.swift <<'SRC'
import Foundation
// SigIgn is a bit mask, bit n-1 for signal n. SIGHUP (1), SIGUSR1 (10) and the real-time signal 40 are ignored by the caller.
let status = try! String(contentsOfFile: "/proc/self/status", encoding: .utf8)
let mask = UInt64(status.split(separator: "\n").first { $0.hasPrefix("SigIgn:") }!.split(separator: "\t").last!, radix: 16)!
print("hello, still ignored:", [1, 10, 40].filter { mask & (1 << (UInt64($0) - 1)) != 0 })
SRC
run() { (cd $p && trap '' HUP USR1 40 && timeout 600 swift run hello) > "/tmp/sc0069-$1.log" 2>&1; rc=$?; warnings=$(grep -c 'safeExec: signal(' "/tmp/sc0069-$1.log"); echo "$1: exit $rc, $warnings safeExec warnings, $(grep '^hello' "/tmp/sc0069-$1.log")"; }
run stock
[ "$warnings" -gt 0 ] || echo "::warning::stock did not warn; the test proves less with this SwiftPM"
install -m 0755 "$patched_spm" /usr/bin/swift-package || fail "could not install the patched swift-package"
[ "$(realpath "$(command -v swift-run)")" = /usr/bin/swift-package ] && cmp -s /usr/bin/swift-package "$patched_spm" || fail "swift run does not use the patched swift-package"
run patched
[ "$rc" = 0 ] && [ "$warnings" = 0 ] && grep -q '^hello, still ignored: \[\]$' /tmp/sc0069-patched.log || { tail -20 /tmp/sc0069-patched.log; fail "patched swift run"; }
echo "SUMMARY SC-0069 PASS"
