// Every form reads a stored closure 1000 times. A later call must not need more stack than the first one.
import Synchronization

nonisolated(unsafe) var depth: UInt = 0
@inline(never) func probe() { var p: UInt8 = 0; withUnsafePointer(to: &p) { depth = UInt(bitPattern: $0) } }
let c: @Sendable () -> Void = { probe() }

final class Box<Value>: @unchecked Sendable {
  private var value: Value
  init(_ v: Value) { value = v }
  func withLock<R>(_ body: (inout Value) throws -> R) rethrows -> R { try body(&value) }
}
let flag = CommandLine.argc > 0

func measure(_ name: String, _ call: () -> Void) {
  call(); let first = depth
  for _ in 0..<1000 { call() }
  let grown = Int(bitPattern: first) - Int(bitPattern: depth)
  print("\(name): \(grown < 1000 ? "constant" : "grows")")
}

@main struct Main {
  static func main() {
    let a = Mutex<(@Sendable () -> Void)?>(c); measure("read") { a.withLock { $0 }?() }
    let b = Mutex<@Sendable () -> Void>(c); measure("read, not optional") { b.withLock { $0 }() }
    let d = Mutex<(@Sendable () -> Void)?>(c); measure("call in the lock") { d.withLock { $0?() } }
    let e = Mutex<(@Sendable () -> Void)?>(c); measure("compare with nil") { if e.withLock({ $0 != nil }) { e.withLock { $0 }?() } }
    let f = Mutex<(@Sendable () -> Void)?>(c); measure("compare in an autoclosure") { if f.withLock({ flag && $0 != nil }) { f.withLock { $0 }?() } }
    let g = Mutex<(@Sendable () -> Void, Int)?>((c, 1)); measure("tuple element") { if g.withLock({ $0?.1 }) == 1 { g.withLock { $0?.0 }?() } }
    let h = Box<(@Sendable () -> Void)?>(c); measure("own generic lock") { h.withLock { $0 }?() }
  }
}
