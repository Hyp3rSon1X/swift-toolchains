// Bodies that change the value must still store it, bodies that only read must leave it alone, and nothing may leak or be released twice.
import Synchronization

struct E: Error {}
let m = Mutex<(@Sendable () -> Int)?>({ 1 })
nonisolated(unsafe) var other: (@Sendable () -> Int)? = { 70 }
func value() -> Int { m.withLock { $0?() ?? -1 } }
func check(_ ok: Bool, _ what: String) { if !ok { print("wrong: \(what)") } }

final class Box<V> { var v: V; init(_ v: V) { self.v = v }; func with<R>(_ b: (inout V) throws -> R) rethrows -> R { try b(&v) } }
final class Life: Sendable {
  static let live = Mutex(0)
  init() { Self.live.withLock { $0 += 1 } }
  deinit { Self.live.withLock { $0 -= 1 } }
  func one() -> Int { 1 }
}

@main struct Main {
  static func main() {
    check(value() == 1, "read")
    m.withLock { $0 = { 2 } }; check(value() == 2, "assignment")
    let old = m.withLock { h -> (@Sendable () -> Int)? in let o = h; h = { 3 }; return o }
    check(old!() == 2 && value() == 3, "exchange")
    try? m.withLock { h throws in h = { 4 }; throw E() }; check(value() == 4, "assignment before a throw")
    try? m.withLock { h throws in if h != nil { throw E() } }; check(value() == 4, "read before a throw")
    check(m.withLock { h -> Int in guard let h else { return 0 }; return h() } == 4, "early return")
    m.withLock { h in defer { h = { 6 } }; _ = h?() }; check(value() == 6, "assignment in defer")
    m.withLock { h in let x = consume h; h = { (x?() ?? 0) + 1 } }; check(value() == 7, "consume and set")
    m.withLock { h in swap(&h, &other) }; check(value() == 70 && other!() == 7, "swap")
    let b = Box<(() -> Int)?>({ 1 })
    b.with { h in func g() { h = { 5 } }; g() }; check(b.with { h in func g() -> Int? { h?() }; return g() } == 5, "local function")
    check(b.with { h in [1].map { _ in h?() }[0] } == 5, "nested closure")
    let t = Mutex<(@Sendable () -> Int, Int)?>(({ 1 }, 1))
    t.withLock { $0?.1 = 9 }; check(t.withLock { $0?.1 } == 9 && t.withLock { $0?.0() } == 1, "tuple element")
    t.withLock { $0!.0 = { 8 } }; check(t.withLock { $0!.0() } == 8, "closure in a tuple")
    do { let l = Life(); m.withLock { $0 = { l.one() } } }
    for _ in 0..<1000 { _ = m.withLock { $0 }?(); _ = m.withLock { $0 != nil }; _ = value() }
    check(Life.live.withLock { $0 } == 1, "released too early")
    m.withLock { $0 = nil }; check(Life.live.withLock { $0 } == 0, "leak")
    print("semantics checked")
  }
}
