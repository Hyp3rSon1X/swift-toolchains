// Usage: main <mode> <url> <count>      <url> must name a host by a name that is not "localhost": only such requests make
// libcurl start a resolver thread, with a pipe that libcurl closes itself.
//   sources      <count> read sources on new pipes in four threads, while four other threads make requests: every source must fire
//   signal       one signal source, made while <count> threads make requests, as a server does at its start: it must fire
//   descriptors  <count> requests, every third one cancelled: no file descriptor may be left open
// Prints "OK ..." and exits 0, or "FAILED ..." and exits 1.
import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

let mode = CommandLine.arguments[1]
let url = URL(string: CommandLine.arguments[2])!
let count = Int(CommandLine.arguments[3])!
func say(_ text: String) { FileHandle.standardOutput.write(Data((text + "\n").utf8)) }   // not buffered

final class Box: @unchecked Sendable {
    private let lock = NSLock()
    private var n = 0
    var value: Int { lock.lock(); defer { lock.unlock() }; return n }
    @discardableResult func add(_ k: Int = 1) -> Int { lock.lock(); defer { lock.unlock() }; n += k; return n }
}
let requests = Box(), failedRequests = Box(), lost = Box(), stop = Box()

/// One request with its own session, so that libcurl has to look the name up every time.
func request(cancelAfter delay: UInt32? = nil) {
    let done = DispatchSemaphore(value: 0)
    let session = URLSession(configuration: .ephemeral)
    session.dataTask(with: url) { data, response, error in
        if delay == nil && (error != nil || (response as? HTTPURLResponse)?.statusCode != 200 || data?.count != 6) {
            if failedRequests.add() <= 3 { say("request failed: \(String(describing: error))") }
        }
        done.signal()
    }.resume()
    if let delay {
        usleep(delay)
        session.invalidateAndCancel()
    } else {
        session.finishTasksAndInvalidate()
    }
    if done.wait(timeout: .now() + 20) != .success { failedRequests.add(); say("a request never completed") }
    requests.add()
}

/// A read source on a new pipe must report the byte that is written a moment later.
func sourceFires(_ queue: DispatchQueue) -> Bool {
    var ends: [Int32] = [-1, -1]
    guard pipe(&ends) == 0 else { fatalError("pipe: errno \(errno)") }
    let (reading, writing) = (ends[0], ends[1])
    let fired = DispatchSemaphore(value: 0), cancelled = DispatchSemaphore(value: 0)
    let source = DispatchSource.makeReadSource(fileDescriptor: reading, queue: queue)
    source.setEventHandler {
        var byte: UInt8 = 0
        if read(reading, &byte, 1) == 1 { fired.signal() }
    }
    source.setCancelHandler { cancelled.signal() }
    source.resume()
    usleep(300)
    var byte: UInt8 = 1
    guard write(writing, &byte, 1) == 1 else { fatalError("write: errno \(errno)") }
    let ok = fired.wait(timeout: .now() + 3) == .success
    source.cancel()
    cancelled.wait()
    close(reading)
    close(writing)
    return ok
}

func openDescriptors() -> [String: Int] {
    var kinds: [String: Int] = [:]
    for fd in (try? FileManager.default.contentsOfDirectory(atPath: "/proc/self/fd")) ?? [] {
        guard let link = try? FileManager.default.destinationOfSymbolicLink(atPath: "/proc/self/fd/\(fd)") else { continue }
        kinds[String(link.prefix { $0 != "[" && $0 != "/" }), default: 0] += 1
    }
    return kinds
}

func finish(_ ok: Bool, _ text: String) -> Never {
    say("\(ok && failedRequests.value == 0 ? "OK" : "FAILED") \(mode): \(text); \(requests.value) requests, \(failedRequests.value) failed")
    exit(ok && failedRequests.value == 0 ? 0 : 1)
}

switch mode {
case "sources":
    let group = DispatchGroup(), requesters = DispatchGroup()
    for _ in 0..<4 {
        let t = Thread { while stop.value == 0 { request() }; requesters.leave() }
        requesters.enter()
        t.start()
    }
    for i in 0..<4 {
        let t = Thread {
            let queue = DispatchQueue(label: "probe \(i)")
            for _ in 0..<(count / 4) where !sourceFires(queue) { lost.add() }
            group.leave()
        }
        group.enter()
        t.start()
    }
    group.wait()
    stop.add()
    requesters.wait()
    finish(lost.value == 0, "\(lost.value) of \(count / 4 * 4) sources never fired")
case "signal":
    signal(SIGTERM, SIG_IGN)
    let group = DispatchGroup()
    for _ in 0..<count {
        group.enter()
        Thread { while stop.value == 0 { request() }; group.leave() }.start()
    }
    let fired = DispatchSemaphore(value: 0)
    usleep(UInt32.random(in: 0..<30_000))
    let source = DispatchSource.makeSignalSource(signal: SIGTERM, queue: .global())
    source.setEventHandler { fired.signal() }
    source.resume()
    usleep(50_000)
    stop.add()
    group.wait()
    kill(getpid(), SIGTERM)
    finish(fired.wait(timeout: .now() + 2) == .success, "the signal source")
case "descriptors":
    _ = URLSession.shared   // made by the first invalidateAndCancel() otherwise; it stays
    request()
    usleep(500_000)
    let before = openDescriptors()
    DispatchQueue.concurrentPerform(iterations: count) { i in request(cancelAfter: i % 3 == 0 ? UInt32(i % 40) * 50 : nil) }
    var after = openDescriptors()
    // The teardown is asynchronous. Waiting threads of libdispatch keep no descriptors.
    for _ in 0..<50 where after.values.reduce(0, +) > before.values.reduce(0, +) { usleep(100_000); after = openDescriptors() }
    finish(after.values.reduce(0, +) <= before.values.reduce(0, +), "open before \(before.sorted { $0.key < $1.key }.map { "\($0.key)\($0.value)" }), after \(after.sorted { $0.key < $1.key }.map { "\($0.key)\($0.value)" })")
default:
    fatalError("unknown mode \(mode)")
}
