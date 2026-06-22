// A read-only carrier that lets non-`Sendable` chart state cross a task boundary. Safe
// because the wrapped value is only ever read concurrently, never mutated.

struct UnsafeSendableBox<Value>: @unchecked Sendable {
    let value: Value
    init(_ value: Value) { self.value = value }
}
