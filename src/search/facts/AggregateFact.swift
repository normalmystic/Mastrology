// Quantifier predicates over a graha group: count(...) <op> N, any(...), all(...).
// The inner predicate is applied to each group member; matches are counted.

import Foundation

public enum AggregateMode: Sendable, Equatable {
    case count(ComparisonOp, Int)
    case any   // count >= 1
    case all   // count == group size
}

/// `count(<group> <predicate>) >= N`, `any(<group> <predicate>)`, `all(<group> <predicate>)`.
public struct AggregateFact: SearchFact {
    public let group: GrahaGroup
    public let predicateTokens: [String]
    public let mode: AggregateMode
    public let source: ChartSource
    public let factory: FactFactory

    public init(group: GrahaGroup, predicateTokens: [String], mode: AggregateMode,
                source: ChartSource = .transit, factory: FactFactory) {
        self.group = group
        self.predicateTokens = predicateTokens
        self.mode = mode
        self.source = source
        self.factory = factory
    }

    public var factKind: FactKind { .aggregate }
    public var description: String {
        let inner = "\(group.rawValue) \(predicateTokens.joined(separator: " "))"
        switch mode {
        case .count(let op, let n): return "count(\(inner)) \(op.rawValue) \(n)"
        case .any: return "any(\(inner))"
        case .all: return "all(\(inner))"
        }
    }
    public var requirements: ChartRequirements {
        var req = ChartRequirements(bodies: group.members, needsNatal: source == .natal)
 // Union the inner predicate's requirements (built once against an arbitrary member).
        if let probe = try? factory.makePredicate(subject: .body(.sun, source), tokens: predicateTokens) {
            req.formUnion(probe.requirements)
        }
        return req
    }

    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        let members = group.resolve(ctx, source: source)
        var passes: [(GrahaId, Bool)] = []
        for member in members {
            guard let fact = try? factory.makePredicate(subject: .body(member, source), tokens: predicateTokens) else { continue }
            passes.append((member, fact.evaluate(ctx).matched))
        }
        let count = passes.filter { $0.1 }.count
        let matched: Bool
        switch mode {
        case .count(let op, let n): matched = op.test(Double(count), Double(n))
        case .any: matched = count >= 1
        case .all: matched = count == members.count && !members.isEmpty
        }
        let detail = passes.map { "\(ctx.name(of: $0.0)):\($0.1 ? "✓" : "✗")" }.joined(separator: " ")
        let trace = FactTrace(subject: "\(group.rawValue) (\(members.count))", predicate: "aggregate",
            expected: description, observed: "count=\(count)", matched: matched,
            closeness: closeness(ctx), explanation: detail)
        return FactOutcome(matched: matched, message: matched ? "\(description) (count \(count)). " : "", trace: trace)
    }

    public func closeness(_ ctx: SearchContext) -> Closeness? {
        let members = group.resolve(ctx, source: source)
        let count = members.filter { member in
            (try? factory.makePredicate(subject: .body(member, source), tokens: predicateTokens))?.evaluate(ctx).matched ?? false
        }.count
        let denom = max(members.count, 1)
        return Closeness(normalized: Double(count) / Double(denom), metric: Double(count), unit: .count,
                         explanation: "\(count)/\(members.count) members")
    }
}
