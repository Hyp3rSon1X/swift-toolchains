// A guard compares an optional struct first and unwraps it afterwards; the compiler stopped with -O (SC-0076).
struct State: Equatable { var mode: UInt32; var id: String }
struct Item { let path: String; let before: State?; let after: State? }
enum Entry: Equatable { case absent; case folder; case file(UInt32); case special
  var mode: UInt32? { if case .file(let m) = self { m } else { nil } } }
struct Oops: Error {}

public final class Store {
  var known: [String: State] = [:]
  @inline(never) func digest(_ path: String, _ storing: Bool) throws -> String {
    guard let s = known[path] else { throw Oops() }
    return s.id
  }
  func state(_ entry: Entry, at path: String, storing: Bool) throws -> State? {
    guard let mode = entry.mode else { return nil }
    return State(mode: mode, id: try digest(path, storing))
  }
  @inline(never) func committed(at path: String) throws -> State? { known[path] }
  static func plain(_ mode: UInt32) -> UInt32 { mode & 0o170000 == 0o100000 ? 0o100000 : mode }

  func refresh(_ items: [Item], _ entries: [String: Entry]) throws -> [Item] {
    try items.map { item -> Item in
      guard let after = item.after, let entry = entries[item.path], entry.mode != nil else { return item }
      let current = try state(entry, at: item.path, storing: false)
      guard current != after, let current, let committed = try committed(at: item.path),
            Self.plain(current.mode) == Self.plain(committed.mode),
            try digest(item.path, false) == committed.id
      else { return item }
      let stored = try state(entry, at: item.path, storing: true)
      guard stored == current else { return item }
      return Item(path: item.path, before: item.before, after: stored)
    }
  }
}

@main struct Main {
  static func main() throws {
    let store = Store()
    store.known["a"] = State(mode: 0o100644, id: "the id of the first file, long enough for the heap")
    store.known["b"] = State(mode: 0o100644, id: "the id of the second file, long enough for the heap")
    let old = State(mode: 0o100755, id: "an older id, also long enough for the heap")
    let items = ["a", "b", "c"].map { Item(path: $0, before: nil, after: old) }
    let r = try store.refresh(items, ["a": .file(0o100644), "b": .file(0o100600)])
    for i in r { print(i.path, i.after?.id ?? "nil", String(i.after?.mode ?? 0, radix: 8)) }
  }
}
