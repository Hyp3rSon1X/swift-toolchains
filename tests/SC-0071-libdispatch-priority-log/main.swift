// Starts many worker threads above the default QoS; an unprivileged process may not raise their priority.
import Dispatch
let group = DispatchGroup()
let queue = DispatchQueue(label: "burst", qos: .userInitiated, attributes: .concurrent)
for _ in 0..<32 { queue.async(group: group) { var t = 0; for i in 0..<20_000_000 { t &+= i ^ t }; if t == 42 { print(t) }; sleepBriefly() } }
group.wait()
print("done")
