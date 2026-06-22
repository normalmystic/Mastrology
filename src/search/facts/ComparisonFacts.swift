// Numeric comparison and range predicates over a subject's scalar properties, plus the
// divisional-scope wrapper. All read through FactValueProvider so values stay consistent.

import Foundation

public enum ComparisonOp: String, Sendable, CaseIterable {
    case gt = ">"
    case gte = ">="
    case lt = "<"
    case lte = "<="
    case eq = "=="
    case neq = "!="

    public func test(_ a: Double, _ b: Double) -> Bool {
        switch self {
        case .gt: return a > b
        case .gte: return a >= b
        case .lt: return a < b
        case .lte: return a <= b
        case .eq: return abs(a - b) < 1e-6
        case .neq: return abs(a - b) >= 1e-6
        }
    }

    public static func from(_ token: String) -> ComparisonOp? { ComparisonOp(rawValue: token) }
}

/// `<subject> <property> <op> <value>` — e.g. `saturn longitude > 280`.
public struct ComparisonFact: SearchFact {
    public let subject: PlanetOperand
    public let property: FactProperty
    public let op: ComparisonOp
    public let value: Double

    public init(subject: PlanetOperand, property: FactProperty, op: ComparisonOp, value: Double) {
        self.subject = subject
        self.property = property
        self.op = op
        self.value = value
    }

    public var kindKey: String { "comparison.\(property.rawValue)" }
    public var description: String { "\(subject.description) \(property.rawValue) \(op.rawValue) \(value.clean)" }
    public var requirements: ChartRequirements {
        ChartRequirements(bodies: subject.referencedBodies, needsHouses: property.needsHouses,
                          needsSpeeds: property.needsSpeeds, needsNatal: subject.source == .natal)
    }

    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        let src = subject.source
        guard let id = subject.resolve(ctx),
              let actual = FactValueProvider.value(of: property, for: id, source: src, ctx: ctx) else {
            return FactOutcome(matched: false, message: "", trace: FactTrace(predicate: property.rawValue, matched: false, source: src))
        }
        let matched = op.test(actual, value)
        let trace = FactTrace(subject: ctx.describe(id, in: src), predicate: property.rawValue,
            expected: "\(op.rawValue) \(value.clean)", observed: actual.clean, matched: matched, source: src,
            closeness: closeness(ctx), explanation: "\(ctx.name(of: id)) \(property.rawValue) = \(actual.clean)")
        return FactOutcome(matched: matched, message: matched ? "\(ctx.name(of: id)) \(property.rawValue) \(op.rawValue) \(value.clean). " : "", trace: trace)
    }

    public func closeness(_ ctx: SearchContext) -> Closeness? {
        let src = subject.source
        guard let id = subject.resolve(ctx),
              let actual = FactValueProvider.value(of: property, for: id, source: src, ctx: ctx) else { return Closeness.binary(false) }
 // Peak at the threshold; fall off with distance past/short of it. Scale by a
 // property-dependent span so the score is meaningful.
        let span = Self.span(for: property)
        let distance = abs(actual - value)
        let normalized = op.test(actual, value) ? 1.0 - min(distance, span) / span : 0.0
        return Closeness(normalized: normalized, metric: actual, unit: .threshold,
                         explanation: "\(property.rawValue) \(actual.clean) vs \(value.clean)")
    }

    static func span(for property: FactProperty) -> Double {
        switch property {
        case .longitude: return 30
        case .speed: return 1
        case .sign, .decanate, .half: return 1
        case .star: return 1
        case .pada: return 1
        case .house: return 1
        }
    }
}

/// `<subject> <property> in <a>..<b>` — e.g. `sun house in 1..3`.
public struct RangeFact: SearchFact {
    public let subject: PlanetOperand
    public let property: FactProperty
    public let lower: Double
    public let upper: Double

    public init(subject: PlanetOperand, property: FactProperty, lower: Double, upper: Double) {
        self.subject = subject
        self.property = property
        self.lower = Swift.min(lower, upper)
        self.upper = Swift.max(lower, upper)
    }

    public var kindKey: String { "range.\(property.rawValue)" }
    public var description: String { "\(subject.description) \(property.rawValue) in \(lower.clean)..\(upper.clean)" }
    public var requirements: ChartRequirements {
        ChartRequirements(bodies: subject.referencedBodies, needsHouses: property.needsHouses,
                          needsSpeeds: property.needsSpeeds, needsNatal: subject.source == .natal)
    }

    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        let src = subject.source
        guard let id = subject.resolve(ctx),
              let actual = FactValueProvider.value(of: property, for: id, source: src, ctx: ctx) else {
            return FactOutcome(matched: false, message: "", trace: FactTrace(predicate: property.rawValue, matched: false, source: src))
        }
        let matched = actual >= lower && actual <= upper
        let trace = FactTrace(subject: ctx.describe(id, in: src), predicate: property.rawValue,
            expected: "in \(lower.clean)..\(upper.clean)", observed: actual.clean, matched: matched, source: src,
            closeness: closeness(ctx), explanation: "\(ctx.name(of: id)) \(property.rawValue) = \(actual.clean)")
        return FactOutcome(matched: matched, message: matched ? "\(ctx.name(of: id)) \(property.rawValue) in \(lower.clean)..\(upper.clean). " : "", trace: trace)
    }

    public func closeness(_ ctx: SearchContext) -> Closeness? {
        let src = subject.source
        guard let id = subject.resolve(ctx),
              let actual = FactValueProvider.value(of: property, for: id, source: src, ctx: ctx) else { return Closeness.binary(false) }
        let span = upper - lower
        guard span > 0 else { return Closeness.binary(actual == lower) }
        return Closeness.fromCenterDepth(offset: actual - lower, span: span, unit: .threshold,
                                         explanation: "\(property.rawValue) \(actual.clean) in \(lower.clean)..\(upper.clean)")
    }
}

/// Wraps a fact so it is evaluated against a divisional chart (`in D9 <fact>`).
public struct ScopedFact: SearchFact {
    public let scope: DivisionalChartKind
    public let inner: any SearchFact

    public init(scope: DivisionalChartKind, inner: any SearchFact) {
        self.scope = scope
        self.inner = inner
    }

    public var kindKey: String { inner.kindKey }
    public var description: String { "in \(scope) \(inner.description)" }
    public var requirements: ChartRequirements {
        var r = inner.requirements
        r.divisional.insert(scope)
        return r
    }

    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        inner.evaluate(ctx.scoped(to: scope))
    }
    public func closeness(_ ctx: SearchContext) -> Closeness? {
        inner.closeness(ctx.scoped(to: scope))
    }
}

extension Double {
 /// Compact string: drops a trailing `.0`.
    var clean: String {
        self == rounded() ? String(Int(self)) : String(format: "%.2f", self)
    }
}
