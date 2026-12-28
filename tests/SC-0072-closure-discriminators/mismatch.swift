import Testing
// Affected compilers stop with "function type mismatch": the closure in #expect and the later one get the same symbol
// (same number in the same enclosing closure), but their function types are lowered differently.
let run = {
    #expect([1].map { $0 == 1 } == [true])
    let x = [2, 3].contains { $0 == 2 } // the closure of #expect would give false
    print("CONTAINS", x)     // expected: CONTAINS true
}
run()
