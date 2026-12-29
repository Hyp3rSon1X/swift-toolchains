import Dispatch
#if canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#else
import Darwin
#endif

// SC-0080: on Linux, DispatchData's subscript(index:) kept two references for every byte read, so the buffer was never freed.
// Every case makes a DispatchData from buffers whose deallocator counts, uses it, drops it and checks that all buffers came back.
nonisolated(unsafe) var freed = 0
let queue = DispatchQueue(label: "free")
nonisolated(unsafe) var leaks = 0

func check(_ name: String, regions: Int = 1, _ use: (DispatchData) -> Void) {
    queue.sync { freed = 0 }
    do {
        var data = DispatchData.empty
        for _ in 0..<regions {
            let p = UnsafeMutableRawBufferPointer.allocate(byteCount: 64, alignment: 16)
            for i in 0..<64 { p[i] = UInt8(i) }
            data.append(DispatchData(bytesNoCopy: UnsafeRawBufferPointer(p), deallocator: .custom(queue, { p.deallocate(); freed += 1 })))
        }
        use(data)
    }
    var n = 0
    for _ in 0..<500 { n = queue.sync { freed }; if n >= regions { break }; usleep(1000) }
    if n != regions { leaks += 1 }
    print("\(n == regions ? "ok  " : "LEAK") \(name): \(n) of \(regions) buffers freed")
}

/// A wrapper without an iterator of its own, like SWBDispatchData in swift-build: Array(_:) reads it through the subscript.
struct Wrapper: RandomAccessCollection {
    let data: DispatchData
    var startIndex: Int { data.startIndex }
    var endIndex: Int { data.endIndex }
    subscript(i: Int) -> UInt8 { data[i] }
}

let bytes = [UInt8](0..<64)
check("not read") { _ in }
check("withUnsafeBytes") { d in d.withUnsafeBytes { (p: UnsafePointer<UInt8>) in precondition(p[3] == 3) } }
check("iterator") { d in precondition(Array(d) == bytes) }
check("subdata") { d in precondition(Array(d.subdata(in: 3..<9)) == Array(bytes[3..<9])) }
check("region(location:)") { d in precondition(d.region(location: 5).data.count == 64) }
check("subscript, one byte") { d in precondition(d[3] == 3) }
check("subscript, every byte") { d in for i in d.indices { precondition(d[i] == bytes[i]) } }
check("slice") { d in precondition(Array(d[3..<9]) == Array(bytes[3..<9])) }
check("wrapper collection") { d in precondition(Array(Wrapper(data: d)) == bytes) }
check("subdata, subscript") { d in let s = d.subdata(in: 10..<20); precondition(s[0] == 10 && s[9] == 19) }
check("two regions, subscript", regions: 2) { d in for i in d.indices { precondition(d[i] == bytes[i % 64]) } }
check("two regions, subdata, subscript", regions: 2) { d in let s = d.subdata(in: 60..<70); for i in s.indices { precondition(s[i] == bytes[(60 + i) % 64]) } }
print("RESULT leaks=\(leaks)")
exit(leaks == 0 ? 0 : 1)
