// SBC (Sarvato Bhadra Chakra) vedha predicates. A graha on its 28-star casts a star vedha
// onto another graha's star (`<a> starvedha <b>`) or onto a sign (`<a> signvedha <sign>`).
//
// SBC is a system-neutral overlay: it reads the 28-star from each body's sidereal longitude
// and runs `SBCStrategy`, so these facts work in whichever chart system is active (Vedic or
// KP). They do not force a system of their own.

import Foundation

private func sbcMotion(_ speed: Double?) -> GrahaMotion {
    (speed ?? 0) < 0 ? .retrograde : .normal
}

/// `<a> starvedha <b>` — graha a afflicts graha b's star via SBC star vedha.
public struct StarVedhaFact: SearchFact {
    public let subject: PlanetOperand
    public let other: PlanetOperand
    public init(subject: PlanetOperand, other: PlanetOperand) {
        self.subject = subject
        self.other = other
    }
    public var factKind: FactKind { .vedhaStar }
    public var description: String { "\(subject.description) starvedha \(other.description)" }
    public var requirements: ChartRequirements {
        ChartRequirements(bodies: subject.referencedBodies.union(other.referencedBodies),
                          needsSpeeds: true,
                          needsNatal: subject.source == .natal || other.source == .natal)
    }
    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        guard let a = subject.resolve(ctx), let b = other.resolve(ctx),
              let sa = ctx.star28(of: a, in: subject.source), let sb = ctx.star28(of: b, in: other.source) else {
            return FactOutcome(matched: false, message: "", trace: FactTrace(predicate: "starvedha", matched: false, source: subject.source))
        }
        let strategy = SBCStrategy()
        let motion = sbcMotion(ctx.speed(of: a, in: subject.source))
        let type = strategy.starVedhaType(from: sa.code, motion: motion, graha: a, on: sb.code)
        let matched = type != VedhaType.none
        let trace = FactTrace(subject: ctx.describe(a, in: subject.source), predicate: "star vedha",
            expected: "vedha to \(other.label(ctx))'s star",
            observed: matched ? "\(type) vedha" : "no vedha", matched: matched, source: subject.source,
            closeness: Closeness.binary(matched),
            explanation: "\(ctx.name(of: a)) \(matched ? "casts \(type) vedha on" : "no vedha to") \(ctx.name(of: b))")
        return FactOutcome(matched: matched, message: matched ? "\(ctx.name(of: a)) star-vedhas \(ctx.name(of: b)). " : "", trace: trace)
    }
}

/// `<a> signvedha <sign>` — graha a afflicts a sign via SBC sign vedha.
public struct SignVedhaFact: SearchFact {
    public let subject: PlanetOperand
    public let sign: ZodiacSign.Name
    public init(subject: PlanetOperand, sign: ZodiacSign.Name) {
        self.subject = subject
        self.sign = sign
    }
    public var factKind: FactKind { .vedhaSign }
    public var description: String { "\(subject.description) signvedha \(sign)" }
    public var requirements: ChartRequirements {
        ChartRequirements(bodies: subject.referencedBodies, needsSpeeds: true,
                          needsNatal: subject.source == .natal)
    }
    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        guard let a = subject.resolve(ctx), let sa = ctx.star28(of: a, in: subject.source) else {
            return FactOutcome(matched: false, message: "", trace: FactTrace(predicate: "signvedha", matched: false, source: subject.source))
        }
        let strategy = SBCStrategy()
        let motion = sbcMotion(ctx.speed(of: a, in: subject.source))
        let matched = strategy.afflicts(star: sa.code, motion: motion, graha: a, sign: sign)
        let trace = FactTrace(subject: ctx.describe(a, in: subject.source), predicate: "sign vedha",
            expected: "vedha to \(ctx.signLabel(sign))",
            observed: matched ? "afflicts \(ctx.signLabel(sign))" : "no vedha", matched: matched, source: subject.source,
            closeness: Closeness.binary(matched),
            explanation: "\(ctx.name(of: a)) \(matched ? "casts sign vedha on" : "no sign vedha to") \(ctx.signLabel(sign))")
        return FactOutcome(matched: matched, message: matched ? "\(ctx.name(of: a)) sign-vedhas \(ctx.signLabel(sign)). " : "", trace: trace)
    }
}
