// Affected compilers give both initializers the same symbol, so the second one runs the first one (swiftlang/swift#94513).
@inline(never) func opt() -> Int? { nil }
struct S { var a = opt() ?? 1, b = opt() ?? 2 }
enum E { static let on = { "one" }(), two = { "two" }() }
let s = S()
print("VARS", s.a, s.b, E.on, E.two)     // expected: VARS 1 2 one two
