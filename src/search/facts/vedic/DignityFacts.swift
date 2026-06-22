// Dignity / state predicates: `is exalted / debilitated / retrograde`, standalone
// `malefic` / `benefic`, and lordship-identity (`is starlordof/signlordof <x>`).

import Foundation

/// `<body> is exalted | debilitated | retrograde`.
public struct DignityFact: SearchFact {
    public enum Kind: String, Sendable {
        case exalted
        case debilitated
        case retrograde
    }

    public let subject: PlanetOperand
    public let kind: Kind

    public init(subject: PlanetOperand, kind: Kind) {
        self.subject = subject
        self.kind = kind
    }

    public var kindKey: String { "dignity.\(kind.rawValue)" }
    public var description: String { "\(subject.description) is \(kind.rawValue)" }

    public var requirements: ChartRequirements {
        ChartRequirements(
            bodies: subject.referencedBodies,
            needsSpeeds: kind == .retrograde,
            needsNatal: subject.source == .natal
        )
    }

    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        let src = subject.source
        guard let id = subject.resolve(ctx), let graha = ctx.graha(id, in: src) else {
            return FactOutcome(matched: false, message: "", trace: FactTrace(predicate: "is \(kind.rawValue)", matched: false, source: src))
        }
        let matched: Bool
        switch kind {
        case .exalted: matched = VedicPlanetAttributes.isExalted(graha)
        case .debilitated: matched = VedicPlanetAttributes.isDebilitated(graha)
        case .retrograde: matched = ctx.isRetrograde(id, in: src)
        }
        let signLabel = ctx.effectiveSignName(of: id, in: src).map(ctx.signLabel) ?? ""
        let trace = FactTrace(
            subject: ctx.describe(id, in: src),
            predicate: "is \(kind.rawValue)",
            expected: kind.rawValue,
            observed: matched ? "\(kind.rawValue) (\(signLabel))" : "not \(kind.rawValue)",
            matched: matched,
            source: src,
            closeness: closeness(ctx),
            explanation: "\(ctx.name(of: id)) \(kind.rawValue) = \(matched)"
        )
        let word = kind == .exalted ? "exalted" : kind.rawValue
        return FactOutcome(matched: matched, message: "\(ctx.name(of: id)) is \(word) (\(signLabel)). ", trace: trace)
    }

    public func closeness(_ ctx: SearchContext) -> Closeness? {
        let src = subject.source
        guard let id = subject.resolve(ctx), let graha = ctx.graha(id, in: src),
              let lon = ctx.longitude(of: id, in: src) else { return Closeness.binary(false) }
        switch kind {
        case .exalted:
            guard VedicPlanetAttributes.isExalted(graha), let peak = ExaltationDegrees.exaltationLongitude(of: id) else {
                return Closeness.binary(VedicPlanetAttributes.isExalted(graha))
            }
            let orb = angularDistance(lon.value, peak)
            return Closeness.fromOrb(orb, maxOrb: 30, unit: .degrees, explanation: "\(String(format: "%.2f", orb))° from deep exaltation")
        case .debilitated:
            guard VedicPlanetAttributes.isDebilitated(graha), let peak = ExaltationDegrees.debilitationLongitude(of: id) else {
                return Closeness.binary(VedicPlanetAttributes.isDebilitated(graha))
            }
            let orb = angularDistance(lon.value, peak)
            return Closeness.fromOrb(orb, maxOrb: 30, unit: .degrees, explanation: "\(String(format: "%.2f", orb))° from deep debilitation")
        case .retrograde:
            let speed = ctx.speed(of: id, in: src) ?? 0
            guard speed < 0 else { return Closeness.binary(false) }
 // Deeper retrograde (larger |speed|) scores higher, normalised by a typical max.
            let typicalMax = retroTypicalMax(id)
            let normalized = min(abs(speed) / typicalMax, 1.0)
            return Closeness(normalized: normalized, metric: speed, unit: .speed, direction: .stationary,
                             explanation: "retrograde speed \(String(format: "%.3f", speed))°/day")
        }
    }

    public func analyticPlan(_ ctx: SearchContext) -> AnalyticPlan? {
        guard ctx.divisionalScope == nil, case .body(let id, .transit) = subject else { return nil }
        switch kind {
        case .retrograde:
            return .planetChangesDirection(id)
        case .exalted:
            if let e = ExaltationDegrees.exaltation[id] { return .planetTouchesSign(id, e.sign) }
            return nil
        case .debilitated:
            if let e = ExaltationDegrees.exaltation[id] {
                let debSign = ((e.sign.rawValue - 1) + 6) % 12 + 1
                if let s = ZodiacSign.Name(rawValue: debSign) { return .planetTouchesSign(id, s) }
            }
            return nil
        }
    }

    private func retroTypicalMax(_ id: GrahaId) -> Double {
        switch id {
        case .mercury: return 1.4
        case .venus: return 0.7
        case .mars: return 0.4
        case .jupiter: return 0.14
        case .saturn: return 0.08
        case .rahu, .kethu: return 0.06
        default: return 1.0
        }
    }
}

/// Standalone `<body> malefic` / `<body> benefic`.
public struct MaleficBeneficFact: SearchFact {
    public let subject: PlanetOperand
    public let wantBenefic: Bool

    public init(subject: PlanetOperand, wantBenefic: Bool) {
        self.subject = subject
        self.wantBenefic = wantBenefic
    }

    public var kindKey: String { wantBenefic ? "dignity.benefic" : "dignity.malefic" }
    public var description: String { "\(subject.description) \(wantBenefic ? "benefic" : "malefic")" }
    public var requirements: ChartRequirements {
 // Mercury benefic/malefic depends on aspecting bodies; Moon on paksha (panchang).
        ChartRequirements(bodies: subject.referencedBodies.union(GrahaGroup.planets.members),
                          needsPanchang: true, needsNatal: subject.source == .natal)
    }

    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        let src = subject.source
        guard let id = subject.resolve(ctx) else {
            return FactOutcome(matched: false, message: "", trace: FactTrace(predicate: wantBenefic ? "benefic" : "malefic", matched: false, source: src))
        }
        let isBenefic = VedicMaleficBenefic.isBenefic(id, ctx, source: src)
        let matched = wantBenefic ? isBenefic : VedicMaleficBenefic.isMalefic(id, ctx, source: src)
        let trace = FactTrace(subject: ctx.describe(id, in: src), predicate: wantBenefic ? "is benefic" : "is malefic",
            expected: wantBenefic ? "benefic" : "malefic", observed: isBenefic ? "benefic" : "malefic",
            matched: matched, source: src, closeness: Closeness.binary(matched),
            explanation: "\(ctx.name(of: id)) is \(isBenefic ? "benefic" : "malefic")")
        return FactOutcome(matched: matched, message: "\(ctx.name(of: id)) is \(wantBenefic ? "benefic" : "malefic"). ", trace: trace)
    }
}

/// `<body> is starlordof <x>` / `<body> is signlordof <x>` — identity match.
public struct LordshipIdentityFact: SearchFact {
    public let subject: PlanetOperand
    public let derived: PlanetOperand

    public init(subject: PlanetOperand, derived: PlanetOperand) {
        self.subject = subject
        self.derived = derived
    }

    public var kindKey: String { "lordship.identity" }
    public var description: String { "\(subject.description) is \(derived.description)" }
    public var requirements: ChartRequirements {
        ChartRequirements(bodies: subject.referencedBodies.union(derived.referencedBodies),
                          needsNatal: subject.source == .natal || derived.source == .natal,
                          requiredSystem: (subject.requiresKP || derived.requiresKP) ? .kp : nil)
    }

    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        guard let subjId = subject.resolve(ctx), let derivedId = derived.resolve(ctx) else {
            return FactOutcome(matched: false, message: "", trace: FactTrace(predicate: "is", matched: false, source: subject.source))
        }
        let matched = subjId == derivedId
        let trace = FactTrace(subject: ctx.describe(subjId, in: subject.source), predicate: "is identity",
            expected: derived.label(ctx), observed: ctx.name(of: derivedId), matched: matched, source: subject.source,
            closeness: Closeness.binary(matched), explanation: "\(ctx.name(of: subjId)) is \(derived.label(ctx)) = \(matched)")
        return FactOutcome(matched: matched, message: "\(ctx.name(of: subjId)) is \(derived.label(ctx)). ", trace: trace)
    }
}

/// Wrap-aware shortest angular distance between two longitudes.
func angularDistance(_ a: Double, _ b: Double) -> Double {
    let d = abs(a - b).truncatingRemainder(dividingBy: 360.0)
    return d > 180 ? 360 - d : d
}
