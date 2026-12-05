import XCTest

final class OutputTests: XCTestCase {
  func testOutput() {
    // About 140 KB of output that is mostly 3-byte characters ("◇" is E2 97 87), so nearly every
    // boundary between two of swift test's 4096-byte reads falls inside a character.
    for index in 0 ..< 2000 {
      print("line \(index) " + String(repeating: "◇", count: 20))
    }
  }
}
