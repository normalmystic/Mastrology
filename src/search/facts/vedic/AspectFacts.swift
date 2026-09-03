// Aspect predicates: Vedic sign graha-drishti (`aspects`), degree aspects
// (`aspects <name|angle>` / `degaspects` / `conjoins` / `afflicts`, with optional
// `within N` orb), and SBC 28-star aspects (`star28aspects`).

import Foundation

/// `<a> aspects <b>` — Vedic whole-sign graha-drishti.
public struct GrahaDristiFact: SearchFact {
    public let subject: PlanetOperand
    public let other: PlanetOperand
    public init(subject: PlanetOperand, other: PlanetOperand) {
        self.subject = subject
        self.other = other
    }
    public var factKind: FactKind { .aspectDristi }
    public var description: String { "\(subject.description) aspects \(other.description)" }
    public var requirements: ChartRequirements {
        ChartRequirements(bodies: subject.referencedBodies.union(other.referencedBodies),
                          needsNatal: subject.source == .natal || other.source == .natal)
    }
    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        guard let a = subject.resolve(ctx), let b = other.resolve(ctx),
              let sa = ctx.effectiveSignName(of: a, in: subject.source),
              let sb = ctx.effectiveSignName(of: b, in: other.source) else {
            return FactOutcome(matched: false, message: "", trace: FactTrace(predicate: "aspects", matched: false, source: subject.source))
        }
        let n = GrahaDristi.number(a, fromSign: sa, toSign: sb)
        let matched = n > 0
        let trace = FactTrace(subject: ctx.describe(a, in: subject.source), predicate: "aspects (drishti)",
            expected: "drishti to \(other.label(ctx))", observed: matched ? "\(n)th drishti" : "no drishti",
            matched: matched, source: subject.source, closeness: Closeness.binary(matched),
            explanation: "\(ctx.name(of: a)) drishti \(n) to \(ctx.name(of: b))")
        return FactOutcome(matched: matched, message: "\(ctx.name(of: a)) aspects \(ctx.name(of: b)) (\(n)). ", trace: trace)
    }
}

/// Degree-aspect predicate family.
public struct DegreeAspectFact: SearchFact {
    public enum Mode: Sendable, Equatable {
        case specific(DegreeAspect.Kind)
        case any
        case major
        case minor
        case affliction
        case conjunction
    }

    public let subject: PlanetOperand
    public let other: PlanetOperand
    public let mode: Mode
 /// Optional orb override (`within N`).
    public let orbOverride: Double?
 /// The verb word used (for messages): aspects/degaspects/conjoins/afflicts.
    public let verb: String

    public init(subject: PlanetOperand, other: PlanetOperand, mode: Mode, verb: String, orbOverride: Double? = nil) {
        self.subject = subject
        self.other = other
        self.mode = mode
        self.verb = verb
        self.orbOverride = orbOverride
    }

    public var factKind: FactKind { .aspectDegree }
    public var description: String {
        var s = "\(subject.description) \(verb) \(other.description)"
        if let o = orbOverride { s += " within \(Int(o))" }
        return s
    }
    public var requirements: ChartRequirements {
        ChartRequirements(bodies: subject.referencedBodies.union(other.referencedBodies),
                          needsSpeeds: true, needsNatal: subject.source == .natal || other.source == .natal)
    }

    private func candidates() -> [DegreeAspect.Kind] {
        switch mode {
        case .specific(let k): return [k]
        case .conjunction: return [.conjunction]
        case .any: return DegreeAspect.Kind.detectable
        case .major: return DegreeAspect.major
        case .minor: return DegreeAspect.minor
        case .affliction: return DegreeAspect.affliction
        }
    }

    private func best(_ ctx: SearchContext) -> (kind: DegreeAspect.Kind, remainder: Double, orbUsed: Double, sep: Double)? {
        guard let a = subject.resolve(ctx), let b = other.resolve(ctx),
              let la = ctx.longitude(of: a, in: subject.source)?.value,
              let lb = ctx.longitude(of: b, in: other.source)?.value else { return nil }
        let luminary = isLuminary(a) || isLuminary(b)
        let sep = angularDistance(la, lb)
        var bestMatch: (DegreeAspect.Kind, Double, Double, Double)?
        for kind in candidates() {
            let target = Double(kind.separation)
            let orbUsed = orbOverride ?? Double(DegreeAspect.orb(for: kind, luminaryInvolved: luminary))
            let remainder = sep - target
            if abs(remainder) <= orbUsed {
                if bestMatch == nil || abs(remainder) < abs(bestMatch!.1) {
                    bestMatch = (kind, remainder, orbUsed, sep)
                }
            }
        }
        return bestMatch
    }

    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        guard let a = subject.resolve(ctx), let b = other.resolve(ctx) else {
            return FactOutcome(matched: false, message: "", trace: FactTrace(predicate: verb, matched: false, source: subject.source))
        }
        let match = best(ctx)
        let matched = match != nil
        let observed: String
        if let m = match {
            observed = "\(AspectNames.name(kind: m.kind, context: ctx.display)) (orb \(String(format: "%.2f", abs(m.remainder)))°)"
        } else {
            observed = "no aspect"
        }
        let trace = FactTrace(subject: ctx.describe(a, in: subject.source), predicate: verb,
            expected: expectedLabel(ctx), observed: observed, matched: matched, source: subject.source,
            closeness: closeness(ctx), explanation: "\(ctx.name(of: a)) \(verb) \(ctx.name(of: b)): \(observed)")
        let message = matched ? "\(ctx.name(of: a)) \(verb) \(ctx.name(of: b)) — \(observed). " : ""
        return FactOutcome(matched: matched, message: message, trace: trace)
    }

    public func closeness(_ ctx: SearchContext) -> Closeness? {
        guard let m = best(ctx) else { return Closeness.binary(false) }
        let direction = aspectTrend(ctx, remainder: m.remainder)
        return Closeness.fromOrb(m.remainder, maxOrb: m.orbUsed, direction: direction, unit: .degrees,
                                 explanation: "orb \(String(format: "%.2f", abs(m.remainder)))° \(direction?.rawValue ?? "")")
    }

 /// Applying vs separating from the bodies' relative speed.
    private func aspectTrend(_ ctx: SearchContext, remainder: Double) -> ClosenessTrend? {
        guard let a = subject.resolve(ctx), let b = other.resolve(ctx),
              let sa = ctx.speed(of: a, in: subject.source), let sb = ctx.speed(of: b, in: other.source) else { return nil }
        let relativeSpeed = sa - sb
        if abs(relativeSpeed) < 1e-6 { return .stationary }
 // remainder > 0 means past exact (separation larger than target). The separation
 // is shrinking toward the target when remainder and the rate-of-separation differ in sign.
        let rate = relativeSpeed   // approx d(separation)/dt sign
        let applying = (remainder > 0 && rate < 0) || (remainder < 0 && rate > 0)
        return applying ? .applying : .separating
    }

    public func analyticPlan(_ ctx: SearchContext) -> AnalyticPlan? {
 // The exact-aspect crossing is found by the peak finder; no single boundary plan here.
        nil
    }

    private func expectedLabel(_ ctx: SearchContext) -> String {
        switch mode {
        case .specific(let k): return AspectNames.name(kind: k, context: ctx.display)
        case .conjunction: return "conjunction"
        case .any: return "any degree aspect"
        case .major: return "major aspect"
        case .minor: return "minor aspect"
        case .affliction: return "affliction"
        }
    }
}

/// `<a> star28aspects <b>` — SBC 28-star dristi.
public struct Star28AspectFact: SearchFact {
    public let subject: PlanetOperand
    public let other: PlanetOperand
    public init(subject: PlanetOperand, other: PlanetOperand) {
        self.subject = subject
        self.other = other
    }
    public var factKind: FactKind { .aspectStar28 }
    public var description: String { "\(subject.description) star28aspects \(other.description)" }
    public var requirements: ChartRequirements {
        ChartRequirements(bodies: subject.referencedBodies.union(other.referencedBodies),
                          needsNatal: subject.source == .natal || other.source == .natal)
    }
    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        guard let a = subject.resolve(ctx), let b = other.resolve(ctx),
              let sa = ctx.star28(of: a, in: subject.source), let sb = ctx.star28(of: b, in: other.source) else {
            return FactOutcome(matched: false, message: "", trace: FactTrace(predicate: "star28aspects", matched: false, source: subject.source))
        }
        let strategy = SBCStrategy()
        let n = strategy.starDristiNumber(of: a, from: sa.code, to: sb.code)
        let matched = n > 0
        let trace = FactTrace(subject: ctx.describe(a, in: subject.source), predicate: "star28 aspects",
            expected: "star dristi to \(other.label(ctx))", observed: matched ? "dristi \(n)" : "no dristi",
            matched: matched, source: subject.source, closeness: Closeness.binary(matched),
            explanation: "\(ctx.name(of: a)) star28 dristi \(n) to \(ctx.name(of: b))")
        return FactOutcome(matched: matched, message: matched ? "\(ctx.name(of: a)) star28-aspects \(ctx.name(of: b)). " : "", trace: trace)
    }
}

func isLuminary(_ id: GrahaId) -> Bool { id == .sun || id == .moon }
