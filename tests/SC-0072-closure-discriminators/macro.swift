import Testing
// Affected compilers build this without a diagnostic, but "first" runs the closure of #expect and finds nothing.
let run = {
    #expect([1].allSatisfy { _ in true })
    let x = [1, 2].first { $0 == 2 }
    print("PICK", x.map(String.init) ?? "nil")     // expected: PICK 2
}
run()
