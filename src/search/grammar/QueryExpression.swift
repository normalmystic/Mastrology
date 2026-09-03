// The parser-agnostic AST. The engine only ever sees `QueryExpression`, so the parser
// backend (pegex) is invisible downstream. Negation is modelled here, not inside facts.

public indirect enum QueryExpression: Sendable {
    case fact(any SearchFact)
    case and(QueryExpression, QueryExpression)
    case or(QueryExpression, QueryExpression)
    case not(QueryExpression)

 /// Canonical natural-spaced text form.
    public var description: String {
        switch self {
        case .fact(let f): return f.description
        case .and(let l, let r): return "(\(l.description) and \(r.description))"
        case .or(let l, let r): return "(\(l.description) or \(r.description))"
        case .not(let c): return "not \(c.description)"
        }
    }

 /// Union of all chart data referenced anywhere in the expression.
    public var requirements: ChartRequirements {
        switch self {
        case .fact(let f): return f.requirements
        case .and(let l, let r), .or(let l, let r): return l.requirements.union(r.requirements)
        case .not(let c): return c.requirements
        }
    }

 /// Every leaf fact, left-to-right.
    public var facts: [any SearchFact] {
        switch self {
        case .fact(let f): return [f]
        case .and(let l, let r), .or(let l, let r): return l.facts + r.facts
        case .not(let c): return c.facts
        }
    }

 // MARK: - Evaluation

 /// Evaluate the whole expression at one moment, producing matched + aggregated
 /// closeness + a full trace tree.
    public func evaluate(_ ctx: SearchContext, policy: ClosenessPolicy = .default) -> ExpressionOutcome {
        let r = evaluateNode(ctx, policy: policy)
        return r.outcome
    }

    private func evaluateNode(
        _ ctx: SearchContext,
        policy: ClosenessPolicy
    ) -> (outcome: ExpressionOutcome, weight: Double) {
        switch self {
        case .fact(let f):
            let out = f.evaluate(ctx)
            let cl = f.closeness(ctx) ?? Closeness.binary(out.matched)
            let weight = policy.weight(for: f.factKind)
            let trace = ExpressionTrace.fact(out.trace)
            return (ExpressionOutcome(matched: out.matched, closeness: cl, trace: trace, message: out.message), weight)

        case .and(let l, let r):
            let lr = l.evaluateNode(ctx, policy: policy)
            let rr = r.evaluateNode(ctx, policy: policy)
            let matched = lr.outcome.matched && rr.outcome.matched
            let combined = Self.combineAnd(lr.outcome.closeness, lr.weight, rr.outcome.closeness, rr.weight, policy: policy)
            let trace = ExpressionTrace.and(lr.outcome.trace, rr.outcome.trace, matched: matched, closeness: combined.closeness)
            let message = [lr.outcome.message, rr.outcome.message].filter { !$0.isEmpty }.joined(separator: " AND ")
            return (ExpressionOutcome(matched: matched, closeness: combined.closeness, trace: trace, message: message), combined.weight)

        case .or(let l, let r):
            let lr = l.evaluateNode(ctx, policy: policy)
            let rr = r.evaluateNode(ctx, policy: policy)
            let matched = lr.outcome.matched || rr.outcome.matched
 // or = max (best alternative); weight = max side's weight.
            let combined = Self.combineOr(lr.outcome.closeness, lr.weight, rr.outcome.closeness, rr.weight)
 // Prefer the message of the matched side; if both match, the stronger one.
            let message = Self.orMessage(lr.outcome, rr.outcome)
            let trace = ExpressionTrace.or(lr.outcome.trace, rr.outcome.trace, matched: matched, closeness: combined.closeness)
            return (ExpressionOutcome(matched: matched, closeness: combined.closeness, trace: trace, message: message), combined.weight)

        case .not(let c):
            let cr = c.evaluateNode(ctx, policy: policy)
            let matched = !cr.outcome.matched
            let inverted = cr.outcome.closeness.map {
                Closeness(
                    normalized: 1.0 - $0.normalized,
                    metric: $0.metric,
                    unit: $0.unit,
                    direction: $0.direction.map(Self.invert),
                    isBinary: $0.isBinary,
                    explanation: "not (\($0.explanation))"
                )
            } ?? Closeness.binary(matched)
            let trace = ExpressionTrace.not(cr.outcome.trace, matched: matched, closeness: inverted)
            let message = "NOT (\(cr.outcome.message))"
            return (ExpressionOutcome(matched: matched, closeness: inverted, trace: trace, message: message), cr.weight)
        }
    }

 // MARK: - Closeness combiners

    private static func combineAnd(
        _ a: Closeness?, _ wa: Double,
        _ b: Closeness?, _ wb: Double,
        policy: ClosenessPolicy
    ) -> (closeness: Closeness?, weight: Double) {
        guard let a, let b else { return (a ?? b, wa + wb) }
        let na = a.normalized, nb = b.normalized
        let value: Double
        switch policy.combiner {
        case .min:
            value = Swift.min(na, nb)
        case .product:
            value = na * nb
        case .weightedAverage:
            let total = wa + wb
            value = total > 0 ? (na * wa + nb * wb) / total : (na + nb) / 2
        }
 // Surface the tighter clause's raw metric/direction for the headline.
        let tighter = na <= nb ? a : b
        let combined = Closeness(
            normalized: value,
            metric: tighter.metric,
            unit: tighter.unit,
            direction: tighter.direction,
            isBinary: a.isBinary && b.isBinary,
            explanation: "and(\(a.explanation); \(b.explanation))"
        )
        return (combined, wa + wb)
    }

    private static func combineOr(
        _ a: Closeness?, _ wa: Double,
        _ b: Closeness?, _ wb: Double
    ) -> (closeness: Closeness?, weight: Double) {
        guard let a, let b else { return (a ?? b, Swift.max(wa, wb)) }
        if a.normalized >= b.normalized {
            return (a, wa)
        } else {
            return (b, wb)
        }
    }

    private static func orMessage(_ a: ExpressionOutcome, _ b: ExpressionOutcome) -> String {
        switch (a.matched, b.matched) {
        case (true, false): return a.message
        case (false, true): return b.message
        case (true, true):
            let an = a.closeness?.normalized ?? 0
            let bn = b.closeness?.normalized ?? 0
            return an >= bn ? a.message : b.message
        case (false, false):
            return [a.message, b.message].filter { !$0.isEmpty }.joined(separator: " OR ")
        }
    }

    private static func invert(_ t: ClosenessTrend) -> ClosenessTrend {
        switch t {
        case .applying: return .separating
        case .separating: return .applying
        case .stationary: return .stationary
        }
    }
}
