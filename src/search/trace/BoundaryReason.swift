// Derives short human boundary explanations ("why did matching start/end here") from the
// expression trace at a result's edge. The richer narrative (entered/left a sign, etc.)
// is layered on by the trace renderer; this is the concise headline.

public enum BoundaryReason {
 /// A short reason matching began, drawn from the first matched leaf fact.
    public static func start(from trace: ExpressionTrace) -> String? {
        guard let leaf = firstMatchedLeaf(trace) else { return nil }
        let what = [leaf.subject, leaf.predicate, leaf.observed].filter { !$0.isEmpty }.joined(separator: " ")
        return "Matched: \(what)"
    }

 /// A short reason matching ended (same leaf; the renderer adds the transition).
    public static func end(from trace: ExpressionTrace) -> String? {
        guard let leaf = firstMatchedLeaf(trace) else { return nil }
        let what = [leaf.subject, leaf.predicate].filter { !$0.isEmpty }.joined(separator: " ")
        return "Held while: \(what)"
    }

    static func firstMatchedLeaf(_ trace: ExpressionTrace) -> FactTrace? {
        switch trace {
        case .fact(let t):
            return t.matched ? t : nil
        case .and(let l, let r, _, _), .or(let l, let r, _, _):
            return firstMatchedLeaf(l) ?? firstMatchedLeaf(r)
        case .not(let c, _, _):
 // Under a NOT, the matched leaf is the one that did *not* match.
            return firstUnmatchedLeaf(c)
        }
    }

    private static func firstUnmatchedLeaf(_ trace: ExpressionTrace) -> FactTrace? {
        switch trace {
        case .fact(let t):
            return t.matched ? nil : t
        case .and(let l, let r, _, _), .or(let l, let r, _, _):
            return firstUnmatchedLeaf(l) ?? firstUnmatchedLeaf(r)
        case .not(let c, _, _):
            return firstMatchedLeaf(c)
        }
    }
}
