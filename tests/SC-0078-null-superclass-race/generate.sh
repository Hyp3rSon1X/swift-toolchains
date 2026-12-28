#!/bin/bash
# Prints the Swift program of the upstream report (swiftlang/swift#95174): <types> generic root classes, each used for the first
# time by four threads at the same moment. With "warm" as its first argument the program uses every type once on the main thread
# before the threads start (the workaround), which avoids the crash. Usage: generate.sh [<types>] > race.swift
set -euo pipefail
n="${1:-400}"
cat <<'SWIFT'
#if canImport(Musl)
import Musl
#else
import Glibc
#endif
protocol Decoder {}
enum Part<Head, Body> { case head(Head), body(Body), end(Head?) }
final class Dec<In, Out>: Decoder { var queue: [Int] = []; init() {} }   // a root class
final class Handler<D: Decoder> { let d: D; init(_ d: D) { self.d = d } }
let threads = 4
var barrier = pthread_barrier_t()
pthread_barrier_init(&barrier, nil, UInt32(threads))
SWIFT
for ((i = 0; i < n; i++)); do
  echo "struct H$i {}"
  echo "@inline(never) func make$i() -> AnyObject { Handler(Dec<Part<H$i, String>, Part<String, H$i>>()) }"
done
echo "let makers: [() -> AnyObject] = [$(seq -s, -f 'make%g' 0 $((n - 1)))]"
cat <<'SWIFT'
if CommandLine.arguments.dropFirst().first == "warm" { for m in makers { _ = m() } }
#if canImport(Musl)
var ids = [pthread_t?](repeating: nil, count: threads)
#else
var ids = [pthread_t](repeating: pthread_t(), count: threads)
#endif
for i in 0..<threads {
  let rc = pthread_create(&ids[i], nil, { _ in
    for m in makers { pthread_barrier_wait(&barrier); _ = m() }
    return nil
  }, nil)
  precondition(rc == 0)
}
for t in ids {
#if canImport(Musl)
  pthread_join(t!, nil)
#else
  pthread_join(t, nil)
#endif
}
print("survived \(makers.count) types")
SWIFT
