// The cast to "any P" always succeeds for the type checker, but the conformance belongs to the main actor, so off the
// main actor it fails at run time and the error must be rethrown.
protocol P { var m: String { get } }
struct E: Error, @MainActor P { var m: String { "x" } }
nonisolated func g() throws(E) { throw E() }
nonisolated func f() throws {
    do { try g() } catch let e as any P { print("isolated caught", e.m) }
}
nonisolated func same() throws(E) {
    do { try g() } catch let e as any P { print("isolated caught", e.m) }
}
await Task.detached {
    do { try f() } catch { print("isolated rethrown", type(of: error)) }
    do { try same() } catch { print("isolated rethrown", type(of: error)) }
}.value
