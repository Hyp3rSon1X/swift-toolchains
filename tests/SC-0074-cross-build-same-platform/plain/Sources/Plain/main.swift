import Foundation
#if arch(x86_64)
let code = "x86_64"
#elseif arch(arm64)
let code = "arm64"
#else
let code = "other"
#endif
// Reflection and Foundation need the metadata sections which swiftrt.o registers.
struct Pair: Codable { var a = 1; var b = "two" }
let json = try JSONEncoder().encode(Pair())
print("plain code=\(code) fields=\(Mirror(reflecting: Pair()).children.count) decoded=\(try JSONDecoder().decode(Pair.self, from: json).b)")
