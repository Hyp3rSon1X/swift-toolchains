// SC-0061: a DispatchSource signal source for SIGPIPE or SIGPROF on Linux. libdispatch leaves these signals unblocked
// on its own threads (_dispatch_sigmask), and its signal handler forwards the signal to the manager thread with
// pthread_kill(). Unless the manager thread blocks the signal, it takes the forwarded signal itself and forwards it
// again, forever: the manager thread spins in pthread_kill, the source never fires and no timer runs again.
// Usage: sigpipe write|kill|prof (one case per process, since a wedged manager thread spoils everything after it).
import Dispatch
#if canImport(Glibc)
import Glibc
#else
import Darwin
#endif

let mode = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "write"
let signo: Int32 = mode == "prof" ? SIGPROF : SIGPIPE
let q = DispatchQueue(label: "sc0061")

// Timers are serviced by the manager thread: a timer that does not fire means the manager thread is wedged.
func timerFires() -> Bool {
  let sem = DispatchSemaphore(value: 0)
  q.asyncAfter(deadline: .now() + .milliseconds(100)) { sem.signal() }
  return sem.wait(timeout: .now() + 3) == .success
}

// "write": a dispatch worker writes to a pipe whose read end is closed (the kernel sends SIGPIPE to that thread).
// "kill"/"prof": the signal is sent to the process.
var writeErrno: Int32 = 0
func trigger() {
  guard mode == "write" else { kill(getpid(), signo); return }
  let done = DispatchSemaphore(value: 0)
  DispatchQueue.global().async {
    var fds: [Int32] = [0, 0]
    if pipe(&fds) == 0 {
      close(fds[0])
      var byte: UInt8 = 120
      writeErrno = write(fds[1], &byte, 1) < 0 ? errno : 0
      close(fds[1])
    } else {
      writeErrno = errno
    }
    done.signal()
  }
  done.wait()
}

// CPU ticks (utime + stime) per thread of this process, from /proc/self/task/*/stat.
func threadTicks() -> [String: Int] {
  var ticks: [String: Int] = [:]
  guard let dir = opendir("/proc/self/task") else { return ticks }
  defer { closedir(dir) }
  while let entry = readdir(dir) {
    let tid = withUnsafeBytes(of: entry.pointee.d_name) { String(decoding: $0.prefix { $0 != 0 }, as: UTF8.self) }
    if tid.hasPrefix(".") { continue }
    guard let f = fopen("/proc/self/task/\(tid)/stat", "r") else { continue }
    var buf = [CChar](repeating: 0, count: 1024)
    let ok = fgets(&buf, Int32(buf.count), f) != nil
    fclose(f)
    guard ok else { continue }
    let line = buf.withUnsafeBufferPointer { String(cString: $0.baseAddress!) }
    // fields after "(comm)": state is field 3, utime field 14, stime field 15
    guard let paren = line.lastIndex(of: ")") else { continue }
    let fields = line[line.index(after: paren)...].split(separator: " ")
    if fields.count > 12, let u = Int(fields[11]), let s = Int(fields[12]) { ticks[tid] = u + s }
  }
  return ticks
}

func busiestThreadPercent(over seconds: UInt32) -> Int {
  let before = threadTicks()
  sleep(seconds)
  let after = threadTicks()
  let busiest = after.map { $0.value - (before[$0.key] ?? $0.value) }.max() ?? 0
  return busiest * 100 / (Int(sysconf(Int32(_SC_CLK_TCK))) * Int(seconds))
}

signal(signo, SIG_IGN)  // Apple's documented pattern before creating a signal source
let fired = DispatchSemaphore(value: 0)
let src = DispatchSource.makeSignalSource(signal: signo, queue: q)
src.setEventHandler { fired.signal() }
src.resume()
usleep(100_000)  // registration is asynchronous; give the manager thread time to install the source

var fails = 0
let timerBefore = timerFires()
if !timerBefore { fails += 1 }
// Trigger until the source fires (a signal that arrives before the source is installed is ignored).
var sourceFired = false
for _ in 0..<30 where !sourceFired {
  trigger()
  sourceFired = fired.wait(timeout: .now() + .milliseconds(100)) == .success
}
if !sourceFired { fails += 1 }
// The manager thread sometimes reads the signalfd before any thread takes the first signal, so check a second one.
usleep(100_000)
while fired.wait(timeout: .now()) == .success {}
trigger()
let firedAgain = fired.wait(timeout: .now() + 3) == .success
if !firedAgain { fails += 1 }
let timerAfter = timerFires()
if !timerAfter { fails += 1 }
// Informational only: how much CPU the spin gets depends on the host load; the timer and source checks decide.
let cpu = busiestThreadPercent(over: 2)

print("\(mode): timer before the signal: \(timerBefore ? "fired" : "NOT fired")")
print("\(mode): source: \(sourceFired ? "fired" : "NOT fired")\(mode == "write" ? " (write errno \(writeErrno))" : "")")
print("\(mode): source again: \(firedAgain ? "fired" : "NOT fired")")
print("\(mode): timer after the signal: \(timerAfter ? "fired" : "NOT fired")")
print("\(mode): busiest thread over 2 s afterwards: \(cpu)% CPU")
print(fails == 0 ? "\(mode): PASS" : "\(mode): FAIL \(fails)")
exit(fails == 0 ? 0 : 1)
