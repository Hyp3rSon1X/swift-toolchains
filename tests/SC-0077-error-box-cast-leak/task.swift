// swiftlang/swift#94770, compiled only
enum Failure: Error { case disconnected(String) }

struct Cursor<C> {
    let clock: C
    mutating func next(isolation: isolated (any Actor)?) async throws(Failure) {
        throw .disconnected("closed")
    }
}

public func start(clock: ContinuousClock) {
    Task {
        do {
            var cursor = Cursor(clock: clock)
            try await cursor.next(isolation: MainActor.shared)
        } catch {
            if Task.isCancelled { return }
            print(error as? Failure as Any)
        }
    }
}
