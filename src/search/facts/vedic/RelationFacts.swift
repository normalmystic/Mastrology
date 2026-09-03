// Relational predicates between two operands: with/samesign, samestar, samestar28,
// ahead, behind, and speed classification.

import Foundation

/// `<a> with <b>` / `<a> samesign <b>` — both in the same sign.
public struct SameSignFact: SearchFact {
    public let subject: PlanetOperand
    public let other: PlanetOperand
    public init(subject: PlanetOperand, other: PlanetOperand) {
        self.subject = subject
        self.other = other
    }
    public var factKind: FactKind { .relationSameSign }
    public var description: String { "\(subject.description) with \(other.description)" }
    public var requirements: ChartRequirements {
        ChartRequirements(bodies: subject.referencedBodies.union(other.referencedBodies),
                          needsNatal: subject.source == .natal || other.source == .natal)
    }
    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        guard let a = subject.resolve(ctx), let b = other.resolve(ctx),
              let sa = ctx.effectiveSignName(of: a, in: subject.source),
              let sb = ctx.effectiveSignName(of: b, in: other.source) else {
            return FactOutcome(matched: false, message: "", trace: FactTrace(predicate: "same sign", matched: false, source: subject.source))
        }
        let matched = sa == sb
        let trace = FactTrace(subject: ctx.describe(a, in: subject.source), predicate: "same sign as",
            expected: other.label(ctx), observed: ctx.signLabel(sa), matched: matched, source: subject.source,
            closeness: closeness(ctx), explanation: "\(ctx.name(of: a)) & \(ctx.name(of: b)) signs: \(ctx.signLabel(sa)) / \(ctx.signLabel(sb))")
        return FactOutcome(matched: matched, message: "\(ctx.name(of: a)) in same sign as \(ctx.name(of: b)) (\(ctx.signLabel(sa))). ", trace: trace)
    }
    public func closeness(_ ctx: SearchContext) -> Closeness? {
        guard let a = subject.resolve(ctx), let b = other.resolve(ctx),
              let la = ctx.longitude(of: a, in: subject.source)?.value,
              let lb = ctx.longitude(of: b, in: other.source)?.value,
              ctx.effectiveSignName(of: a, in: subject.source) == ctx.effectiveSignName(of: b, in: other.source) else {
            return Closeness.binary(false)
        }
        let sep = angularDistance(la, lb)
        return Closeness.fromOrb(sep, maxOrb: 30, unit: .degrees, explanation: "\(String(format: "%.2f", sep))° apart in sign")
    }
}

/// `<a> samestar <b>` — same nakshatra27.
public struct SameStarFact: SearchFact {
    public let subject: PlanetOperand
    public let other: PlanetOperand
    public init(subject: PlanetOperand, other: PlanetOperand) {
        self.subject = subject
        self.other = other
    }
    public var factKind: FactKind { .relationSameStar }
    public var description: String { "\(subject.description) samestar \(other.description)" }
    public var requirements: ChartRequirements {
        ChartRequirements(bodies: subject.referencedBodies.union(other.referencedBodies),
                          needsNatal: subject.source == .natal || other.source == .natal)
    }
    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        guard let a = subject.resolve(ctx), let b = other.resolve(ctx),
              let sa = ctx.star27(of: a, in: subject.source), let sb = ctx.star27(of: b, in: other.source) else {
            return FactOutcome(matched: false, message: "", trace: FactTrace(predicate: "same star", matched: false, source: subject.source))
        }
        let matched = sa.code == sb.code
        let trace = FactTrace(subject: ctx.describe(a, in: subject.source), predicate: "same star as",
            expected: other.label(ctx), observed: sa.name ?? "\(sa.code)", matched: matched, source: subject.source,
            closeness: Closeness.binary(matched), explanation: "\(ctx.name(of: a)) & \(ctx.name(of: b)) stars")
        return FactOutcome(matched: matched, message: "\(ctx.name(of: a)) in same star as \(ctx.name(of: b)) (\(sa.name ?? "")). ", trace: trace)
    }
}

/// `<a> samestar28 <b>` — same 28-nakshatra (SBC).
public struct SameStar28Fact: SearchFact {
    public let subject: PlanetOperand
    public let other: PlanetOperand
    public init(subject: PlanetOperand, other: PlanetOperand) {
        self.subject = subject
        self.other = other
    }
    public var factKind: FactKind { .relationSameStar28 }
    public var description: String { "\(subject.description) samestar28 \(other.description)" }
    public var requirements: ChartRequirements {
        ChartRequirements(bodies: subject.referencedBodies.union(other.referencedBodies),
                          needsNatal: subject.source == .natal || other.source == .natal)
    }
    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        guard let a = subject.resolve(ctx), let b = other.resolve(ctx),
              let sa = ctx.star28(of: a, in: subject.source), let sb = ctx.star28(of: b, in: other.source) else {
            return FactOutcome(matched: false, message: "", trace: FactTrace(predicate: "same star28", matched: false, source: subject.source))
        }
        let matched = sa.code == sb.code
        let trace = FactTrace(subject: ctx.describe(a, in: subject.source), predicate: "same star28 as",
            expected: other.label(ctx), observed: "\(sa.code)", matched: matched, source: subject.source,
            closeness: Closeness.binary(matched), explanation: "\(ctx.name(of: a)) & \(ctx.name(of: b)) star28")
        return FactOutcome(matched: matched, message: "\(ctx.name(of: a)) in same star28 as \(ctx.name(of: b)). ", trace: trace)
    }
}

/// `<a> ahead <b>` — a's longitude is greater than b's (a is ahead).
public struct AheadFact: SearchFact {
    public let subject: PlanetOperand
    public let other: PlanetOperand
    public init(subject: PlanetOperand, other: PlanetOperand) {
        self.subject = subject
        self.other = other
    }
    public var factKind: FactKind { .relationAhead }
    public var description: String { "\(subject.description) ahead \(other.description)" }
    public var requirements: ChartRequirements {
        ChartRequirements(bodies: subject.referencedBodies.union(other.referencedBodies),
                          needsNatal: subject.source == .natal || other.source == .natal)
    }
    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        guard let a = subject.resolve(ctx), let b = other.resolve(ctx),
              let la = ctx.longitude(of: a, in: subject.source), let lb = ctx.longitude(of: b, in: other.source) else {
            return FactOutcome(matched: false, message: "", trace: FactTrace(predicate: "ahead of", matched: false, source: subject.source))
        }
        let matched = lb.isLessThan(la)
        let trace = FactTrace(subject: ctx.describe(a, in: subject.source), predicate: "ahead of",
            expected: "ahead of \(other.label(ctx))", observed: la.formattedDMS(), matched: matched, source: subject.source,
            closeness: Closeness.binary(matched), explanation: "\(ctx.name(of: a)) vs \(ctx.name(of: b))")
        return FactOutcome(matched: matched, message: "\(ctx.name(of: a)) is ahead of \(ctx.name(of: b)). ", trace: trace)
    }
}

/// `<a> behind <b>` — a's longitude is less than b's.
public struct BehindFact: SearchFact {
    public let subject: PlanetOperand
    public let other: PlanetOperand
    public init(subject: PlanetOperand, other: PlanetOperand) {
        self.subject = subject
        self.other = other
    }
    public var factKind: FactKind { .relationBehind }
    public var description: String { "\(subject.description) behind \(other.description)" }
    public var requirements: ChartRequirements {
        ChartRequirements(bodies: subject.referencedBodies.union(other.referencedBodies),
                          needsNatal: subject.source == .natal || other.source == .natal)
    }
    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        guard let a = subject.resolve(ctx), let b = other.resolve(ctx),
              let la = ctx.longitude(of: a, in: subject.source), let lb = ctx.longitude(of: b, in: other.source) else {
            return FactOutcome(matched: false, message: "", trace: FactTrace(predicate: "behind", matched: false, source: subject.source))
        }
        let matched = la.isLessThan(lb)
        let trace = FactTrace(subject: ctx.describe(a, in: subject.source), predicate: "behind",
            expected: "behind \(other.label(ctx))", observed: la.formattedDMS(), matched: matched, source: subject.source,
            closeness: Closeness.binary(matched), explanation: "\(ctx.name(of: a)) vs \(ctx.name(of: b))")
        return FactOutcome(matched: matched, message: "\(ctx.name(of: a)) is behind \(ctx.name(of: b)). ", trace: trace)
    }
}

/// A Sendable speed classification (mirrors core `SpeedType`).
public enum SpeedClass: String, Sendable {
    case veryFast
    case fast
    case slow
    case normal

    public var token: String {
        switch self {
        case .veryFast: return "vfast"
        case .fast: return "fast"
        case .slow: return "slow"
        case .normal: return "normal"
        }
    }
}

/// `<body> speed vfast | fast | slow | normal`.
public struct SpeedFact: SearchFact {
    public let subject: PlanetOperand
    public let speedClass: SpeedClass

    public init(subject: PlanetOperand, speedClass: SpeedClass) {
        self.subject = subject
        self.speedClass = speedClass
    }

    public var factKind: FactKind { .relationSpeed }
    public var description: String { "\(subject.description) speed \(speedClass.token)" }
    public var requirements: ChartRequirements {
        ChartRequirements(bodies: subject.referencedBodies, needsSpeeds: true, needsNatal: subject.source == .natal)
    }

    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        let src = subject.source
        guard let id = subject.resolve(ctx), let speed = ctx.speed(of: id, in: src) else {
            return FactOutcome(matched: false, message: "", trace: FactTrace(predicate: "speed", matched: false, source: src))
        }
        let actual = VedicSpeedClassifier.classify(speed, for: id)
        let matched: Bool
        switch speedClass {
        case .fast: matched = (actual == .fast || actual == .veryFast)   // "fast" includes vfast (Reference semantics)
        default: matched = actual == speedClass
        }
        let trace = FactTrace(subject: ctx.describe(id, in: src), predicate: "speed",
            expected: speedClass.token, observed: actual.token, matched: matched, source: src,
            closeness: closeness(ctx), explanation: "\(ctx.name(of: id)) speed \(String(format: "%.3f", speed))°/day = \(actual.token)")
        return FactOutcome(matched: matched, message: "\(ctx.name(of: id)) speed is \(speedClass.token). ", trace: trace)
    }

    public func closeness(_ ctx: SearchContext) -> Closeness? {
        let src = subject.source
        guard let id = subject.resolve(ctx), let speed = ctx.speed(of: id, in: src) else { return Closeness.binary(false) }
        let mean = VedicSpeedClassifier.meanMotion(id)
 // Graded by how far the speed is from the mean.
        let deviation = abs(abs(speed) - mean) / max(mean, 0.0001)
        let normalized = min(deviation, 1.0)
        return Closeness(normalized: normalized, metric: speed, unit: .speed,
                         explanation: "speed \(String(format: "%.3f", speed))°/day")
    }
}

/// Classifies a body's instantaneous speed into a SpeedClass relative to its mean motion.
public enum VedicSpeedClassifier {
    public static func meanMotion(_ id: GrahaId) -> Double {
        switch id {
        case .moon: return 13.18
        case .mercury: return 1.38
        case .venus: return 1.20
        case .sun: return 0.9856
        case .mars: return 0.524
        case .jupiter: return 0.083
        case .saturn: return 0.0335
        case .rahu, .kethu: return 0.0529
        default: return 1.0
        }
    }

    public static func classify(_ speed: Double, for id: GrahaId) -> SpeedClass {
        let mean = meanMotion(id)
        if speed < 0 { return .slow }   // retrograde reads as slow
        let ratio = speed / max(mean, 0.0001)
        if ratio >= 1.5 { return .veryFast }
        if ratio >= 1.05 { return .fast }
        if ratio <= 0.5 { return .slow }
        return .normal
    }
}
