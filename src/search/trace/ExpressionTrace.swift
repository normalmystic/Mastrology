// A trace tree mirroring the query AST, recording per-node match + closeness and, at the
// leaves, the full FactTrace. This is what lets a user audit exactly why a result matched.

public indirect enum ExpressionTrace: Sendable {
    case fact(FactTrace)
    case and(ExpressionTrace, ExpressionTrace, matched: Bool, closeness: Closeness?)
    case or(ExpressionTrace, ExpressionTrace, matched: Bool, closeness: Closeness?)
    case not(ExpressionTrace, matched: Bool, closeness: Closeness?)

    public var matched: Bool {
        switch self {
        case .fact(let t): return t.matched
        case .and(_, _, let m, _), .or(_, _, let m, _), .not(_, let m, _): return m
        }
    }

    public var closeness: Closeness? {
        switch self {
        case .fact(let t): return t.closeness
        case .and(_, _, _, let c), .or(_, _, _, let c), .not(_, _, let c): return c
        }
    }
}

/// The outcome of evaluating a whole expression at one moment.
public struct ExpressionOutcome: Sendable {
    public var matched: Bool
    public var closeness: Closeness?
    public var trace: ExpressionTrace
    public var message: String

    public init(matched: Bool, closeness: Closeness?, trace: ExpressionTrace, message: String) {
        self.matched = matched
        self.closeness = closeness
        self.trace = trace
        self.message = message
    }
}
