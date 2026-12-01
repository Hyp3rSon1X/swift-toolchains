import Foundation

// /proc files report st_size 0, so Foundation reads them in 4 KB chunks.
// Run with one long argument so /proc/self/cmdline is longer than 4096 bytes
// and its exact length is known.
let args = CommandLine.arguments
let expected = args.reduce(0) { $0 + $1.utf8.count + 1 }
let path = "/proc/self/cmdline"
let viaHandle = try FileHandle(forReadingFrom: URL(fileURLWithPath: path)).readToEnd() ?? Data()
let viaData = try Data(contentsOf: URL(fileURLWithPath: path))
print("expected \(expected) FileHandle \(viaHandle.count) Data(contentsOf:) \(viaData.count)")
let maps = try Data(contentsOf: URL(fileURLWithPath: "/proc/self/maps"))
let mapsHandle = try FileHandle(forReadingFrom: URL(fileURLWithPath: "/proc/self/maps")).readToEnd() ?? Data()
print("maps FileHandle \(mapsHandle.count) Data(contentsOf:) \(maps.count)")
print(viaData.count == expected ? "OK" : "WRONG LENGTH")
