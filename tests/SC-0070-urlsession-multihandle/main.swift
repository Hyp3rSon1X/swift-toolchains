// Usage: main <mode> <base url> <iterations>
// Creates and releases one URLSession per HTTPS request. Prints "OK ..." and exits 0 when every request ended as expected.
//   handler    completion handler, last reference dropped right after the task completed (keep-alive)
//   close      the same, the server closes the connection after the response
//   delegate   session with a delegate, one data task, finishTasksAndInvalidate()
//   parallel   "handler" and "close" in four threads
//   cancel     invalidateAndCancel() while the server still holds the response back
import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

let mode = CommandLine.arguments[1]
let base = CommandLine.arguments[2]
let iterations = Int(CommandLine.arguments[3])!
setvbuf(stdout, nil, _IONBF, 0)

final class Box: @unchecked Sendable {
    let done = DispatchSemaphore(value: 0)
    var good = false
    var text = ""
}

func handler(_ path: String) -> Bool {
    let box = Box()
    var session: URLSession? = URLSession(configuration: .ephemeral)
    session!.dataTask(with: URL(string: base + path)!) { data, response, error in
        box.good = error == nil && (response as? HTTPURLResponse)?.statusCode == 200 && data?.count == 6
        box.text = "\(String(describing: error))"
        box.done.signal()
    }.resume()
    box.done.wait()
    session = nil
    if !box.good { print("request failed: \(box.text)") }
    return box.good
}

final class Delegate: NSObject, URLSessionDataDelegate, @unchecked Sendable {
    let box = Box()
    var status = 0
    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive response: URLResponse,
                    completionHandler: @escaping (URLSession.ResponseDisposition) -> Void) {
        status = (response as? HTTPURLResponse)?.statusCode ?? -1
        completionHandler(.allow)
    }
    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        box.good = error == nil && status == 200
        box.text = "\(String(describing: error))"
        box.done.signal()
    }
}

func delegate(_ path: String) -> Bool {
    let d = Delegate(), queue = OperationQueue()
    queue.maxConcurrentOperationCount = 1
    let session = URLSession(configuration: .ephemeral, delegate: d, delegateQueue: queue)
    session.dataTask(with: URL(string: base + path)!).resume()
    session.finishTasksAndInvalidate()
    d.box.done.wait()
    if !d.box.good { print("request failed: \(d.box.text)") }
    return d.box.good
}

func cancel(_ path: String, _ i: Int) -> Bool {
    let box = Box()
    let session = URLSession(configuration: .ephemeral)
    session.dataTask(with: URL(string: base + path)!) { _, _, error in
        box.good = (error as? URLError)?.code == .cancelled
        box.text = "\(String(describing: error))"
        box.done.signal()
    }.resume()
    usleep(UInt32(i % 5) * 4_000)   // before, during and after the TLS handshake
    session.invalidateAndCancel()
    guard box.done.wait(timeout: .now() + 10) == .success else { print("cancelled task never completed"); return false }
    if !box.good { print("unexpected result: \(box.text)") }
    return box.good
}

/// Open network sockets of this process. Unix sockets are left out: libdispatch may open one for the system log.
func openSockets() -> Int {
    let unix = (try? String(contentsOfFile: "/proc/self/net/unix", encoding: .utf8)) ?? ""
    let unixInodes = Set(unix.split(separator: "\n").dropFirst().compactMap { line -> String? in
        let columns = line.split(separator: " ")
        return columns.count > 6 ? String(columns[6]) : nil
    })
    let fds = (try? FileManager.default.contentsOfDirectory(atPath: "/proc/self/fd")) ?? []
    return fds.filter { fd in
        guard let link = try? FileManager.default.destinationOfSymbolicLink(atPath: "/proc/self/fd/\(fd)"),
              link.hasPrefix("socket:["), link.hasSuffix("]") else { return false }
        return !unixInodes.contains(String(link.dropFirst(8).dropLast()))
    }.count
}

let socketsBefore = openSockets()
let lock = NSLock()
var good = 0
func count(_ ok: Bool) { lock.lock(); if ok { good += 1 }; lock.unlock() }

switch mode {
case "handler": for _ in 0..<iterations { count(handler("/")) }
case "close": for _ in 0..<iterations { count(handler("/close")) }
case "delegate": for i in 0..<iterations { count(delegate(i % 2 == 0 ? "/" : "/close")) }
case "parallel": DispatchQueue.concurrentPerform(iterations: iterations) { i in count(handler(i % 2 == 0 ? "/" : "/close")) }
case "cancel": for i in 0..<iterations { count(cancel("/slow", i)) }
default: fatalError("unknown mode \(mode)")
}

// The teardown is asynchronous: wait until the sockets of the released sessions are closed.
var left = openSockets() - socketsBefore
for _ in 0..<50 where left > 0 { usleep(100_000); left = openSockets() - socketsBefore }
let ok = good == iterations && left <= 0
print("\(ok ? "OK" : "FAILED") \(mode): \(good)/\(iterations) requests as expected, \(max(left, 0)) sockets left open")
exit(ok ? 0 : 1)
