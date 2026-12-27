// "catch let e as Inner" always matches here, so nothing is rethrown and the function may throw an unrelated type.
struct Inner: Error { var sentence: String }
struct Outer: Error { var text: String; init(_ t: String) { text = t } }
enum R { case agent(String), none }
func resolve(_ n: String) throws(Inner) -> R { if n.isEmpty { throw Inner(sentence: "x") }; return .agent(n) }
func f(_ n: String) throws(Outer) -> R {
    do { return try resolve(n) } catch let e as Inner { throw Outer("mapped " + e.sentence) }
}

class InnerObject: Error { let id = 7 }
class OuterObject: Error { let id: Int; init(_ id: Int) { self.id = id } }
func object() throws(InnerObject) { throw InnerObject() }
func g() throws(OuterObject) {
    do { try object() } catch let e as InnerObject { throw OuterObject(e.id + 1) }
}

do { _ = try f("") } catch { print(error.text) }
do { if case .agent(let n) = try f("n") { print("agent", n) } } catch { print("wrong", error) }
do { try g() } catch { print("object", error.id) }
