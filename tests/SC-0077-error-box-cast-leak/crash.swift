// A typed error is boxed as any Error; one path leaves early, the other casts it back: the compiler stopped with -O (SC-0077).
final class Token {
  nonisolated(unsafe) static var live = 0
  init() { Token.live += 1 }
  deinit { Token.live -= 1 }
}
enum Failure: Error { case disconnected(Token, String) }

struct Cursor<C> {
  let clock: C
  mutating func next(_ text: String) throws(Failure) { throw .disconnected(Token(), text) }
}

nonisolated(unsafe) var stopEarly = false
nonisolated(unsafe) var seen = ""
@inline(never) func shouldStop() -> Bool { stopEarly }
@inline(never) func note(_ value: Any) {
  if let f = value as? Failure, case .disconnected(_, let text) = f { seen = text } else { seen = "other" }
}

@inline(never) func attempt(_ clock: Int, _ text: String) {
  do throws(any Error) {
    var cursor = Cursor(clock: clock)
    try cursor.next(text)
  } catch {
    if shouldStop() { return }
    note(error as? Failure as Any)
  }
}

@main struct Main {
  static func main() {
    let text = "closed by the other side, long enough for the heap"
    for early in [false, true, false, true] {
      seen = "early exit"; stopEarly = early
      attempt(1, text)
      print(seen, "live", Token.live)
    }
  }
}
