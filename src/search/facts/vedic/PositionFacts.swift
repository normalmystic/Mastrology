// Position predicates: `in` sign / star / house / decanate / half / moolatrikona / own.

import Foundation

/// `<body> in <sign>` (optionally with an explicit degree range: `moon in aries 15 30`).
public struct SignFact: SearchFact {
    public let subject: PlanetOperand
    public let sign: ZodiacSign.Name
    public let degreeRange: ClosedRange<Double>?

    public init(subject: PlanetOperand, sign: ZodiacSign.Name, degreeRange: ClosedRange<Double>? = nil) {
        self.subject = subject
        self.sign = sign
        self.degreeRange = degreeRange
    }

    public var kindKey: String { "position.sign" }

    public var description: String {
        let base = "\(subject.description) in \(sign)"
        if let r = degreeRange { return "\(base) \(Int(r.lowerBound)) \(Int(r.upperBound))" }
        return base
    }

    public var requirements: ChartRequirements {
        ChartRequirements(bodies: subject.referencedBodies, needsNatal: subject.source == .natal)
    }

    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        let src = subject.source
        guard let id = subject.resolve(ctx),
              let actual = ctx.effectiveSignName(of: id, in: src) else {
            return miss(ctx)
        }
        var matched = actual == sign
        if matched, let range = degreeRange,
           let offset = FactValueProvider.signOffset(of: id, source: src, ctx: ctx) {
            matched = range.contains(offset)
        }
        let expected = ctx.signLabel(sign) + (degreeRange.map { " \(Int($0.lowerBound))–\(Int($0.upperBound))" } ?? "")
        let trace = FactTrace(
            subject: ctx.describe(id, in: src),
            predicate: "in sign",
            expected: expected,
            observed: ctx.signLabel(actual),
            matched: matched,
            source: src,
            closeness: closeness(ctx),
            explanation: "\(ctx.name(of: id)) is in \(ctx.signLabel(actual))"
        )
        let message = "\(ctx.name(of: id)) in sign \(ctx.signLabel(actual)). "
        return FactOutcome(matched: matched, message: message, trace: trace)
    }

    public func closeness(_ ctx: SearchContext) -> Closeness? {
        let src = subject.source
        guard let id = subject.resolve(ctx),
              let actual = ctx.effectiveSignName(of: id, in: src),
              let offset = FactValueProvider.signOffset(of: id, source: src, ctx: ctx) else {
            return Closeness.binary(false)
        }
        guard actual == sign else { return Closeness.binary(false) }
        if let range = degreeRange {
            let center = (range.lowerBound + range.upperBound) / 2
            let halfSpan = max(0.0001, (range.upperBound - range.lowerBound) / 2)
            let dist = abs(offset - center)
            let normalized = 1.0 - min(dist, halfSpan) / halfSpan
            return Closeness(normalized: normalized, metric: dist, unit: .degrees,
                             explanation: "\(String(format: "%.2f", dist))° from degree-range center")
        }
        return Closeness.fromCenterDepth(offset: offset, span: 30, unit: .signFraction,
                                         explanation: "depth in sign")
    }

    public func analyticPlan(_ ctx: SearchContext) -> AnalyticPlan? {
        guard degreeRange == nil, ctx.divisionalScope == nil else { return nil }
        guard case .body(let id, .transit) = subject else { return nil }
        return .planetTouchesSign(id, sign)
    }

    private func miss(_ ctx: SearchContext) -> FactOutcome {
        FactOutcome(matched: false, message: "", trace: FactTrace(predicate: "in sign",
            expected: ctx.signLabel(sign), matched: false, source: subject.source,
            closeness: Closeness.binary(false)))
    }
}

/// `<body> in <star>` (27-nakshatra).
public struct StarFact: SearchFact {
    public let subject: PlanetOperand
    public let star: Nakshatra27.Name

    public init(subject: PlanetOperand, star: Nakshatra27.Name) {
        self.subject = subject
        self.star = star
    }

    public var kindKey: String { "position.star" }
    public var description: String { "\(subject.description) in \(star)" }
    public var requirements: ChartRequirements {
        ChartRequirements(bodies: subject.referencedBodies, needsNatal: subject.source == .natal)
    }

    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        let src = subject.source
        guard let id = subject.resolve(ctx), let actual = ctx.star27(of: id, in: src) else {
            return FactOutcome(matched: false, message: "", trace: FactTrace(predicate: "in star", matched: false, source: src))
        }
        let matched = actual.code == star
        let trace = FactTrace(
            subject: ctx.describe(id, in: src),
            predicate: "in star",
            expected: "\(star)",
            observed: actual.name ?? "\(actual.code)",
            matched: matched,
            source: src,
            closeness: closeness(ctx),
            explanation: "\(ctx.name(of: id)) is in star \(actual.name ?? "")"
        )
        return FactOutcome(matched: matched, message: "\(ctx.name(of: id)) in star \(actual.name ?? ""). ", trace: trace)
    }

    public func closeness(_ ctx: SearchContext) -> Closeness? {
        let src = subject.source
        guard let id = subject.resolve(ctx), let actual = ctx.star27(of: id, in: src),
              actual.code == star, let lon = ctx.longitude(of: id, in: src) else {
            return Closeness.binary(false)
        }
        let offset = lon.toNakshatra27Offset()
        return Closeness.fromCenterDepth(offset: offset, span: Nakshatra27.arcLength,
                                         unit: .nakshatraFraction, explanation: "depth in star")
    }

    public func analyticPlan(_ ctx: SearchContext) -> AnalyticPlan? {
        guard ctx.divisionalScope == nil, case .body(.moon, .transit) = subject else { return nil }
        return .panchang(.nakshatra)
    }
}

/// `<body> in <houseN>` optionally `from <ref>` (default Lagna).
public struct HouseFact: SearchFact {
    public let subject: PlanetOperand
    public let house: Int
    public let reference: PlanetOperand?

    public init(subject: PlanetOperand, house: Int, reference: PlanetOperand? = nil) {
        self.subject = subject
        self.house = house
        self.reference = reference
    }

    public var kindKey: String { "position.house" }
    public var description: String {
        let base = "\(subject.description) in \(house)"
        return reference.map { "\(base) from \($0.description)" } ?? base
    }
    public var requirements: ChartRequirements {
        var bodies = subject.referencedBodies
        if let r = reference { bodies.formUnion(r.referencedBodies) } else { bodies.insert(.lagna) }
        return ChartRequirements(bodies: bodies, needsHouses: true, needsNatal: subject.source == .natal)
    }

    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        let src = subject.source
        guard let id = subject.resolve(ctx),
              let subjSign = ctx.effectiveSignNumber(of: id, in: src) else {
            return FactOutcome(matched: false, message: "", trace: FactTrace(predicate: "in house", matched: false, source: src))
        }
        let refOperand = reference ?? .body(.lagna, src)
        guard let refId = refOperand.resolve(ctx),
              let refSign = ctx.effectiveSignNumber(of: refId, in: refOperand.source) else {
            return FactOutcome(matched: false, message: "", trace: FactTrace(predicate: "in house", matched: false, source: src))
        }
 // House = signs from reference (1-based, whole-sign).
        let computed = ((subjSign - refSign + 12) % 12) + 1
        let matched = computed == house
        let trace = FactTrace(
            subject: ctx.describe(id, in: src),
            predicate: "in house",
            expected: "house \(house) from \(refOperand.label(ctx))",
            observed: "house \(computed)",
            matched: matched,
            source: src,
            closeness: closeness(ctx),
            explanation: "\(ctx.name(of: id)) is \(computed) houses from \(refOperand.label(ctx))"
        )
        return FactOutcome(matched: matched, message: "\(ctx.name(of: id)) in house \(computed) from \(refOperand.label(ctx)). ", trace: trace)
    }

    public func closeness(_ ctx: SearchContext) -> Closeness? {
        let src = subject.source
        guard let id = subject.resolve(ctx),
              let offset = FactValueProvider.signOffset(of: id, source: src, ctx: ctx) else {
            return Closeness.binary(false)
        }
 // Within the matched sign/house, depth peaks mid-sign.
        return Closeness.fromCenterDepth(offset: offset, span: 30, unit: .signFraction, explanation: "depth in house")
    }
}

/// `<body> in decanate N` (1..3).
public struct DecanateFact: SearchFact {
    public let subject: PlanetOperand
    public let decanate: Int
    public init(subject: PlanetOperand, decanate: Int) {
        self.subject = subject
        self.decanate = decanate
    }
    public var kindKey: String { "position.decanate" }
    public var description: String { "\(subject.description) in decanate \(decanate)" }
    public var requirements: ChartRequirements {
        ChartRequirements(bodies: subject.referencedBodies, needsNatal: subject.source == .natal)
    }
    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        let src = subject.source
        guard let id = subject.resolve(ctx), let actual = FactValueProvider.decanate(of: id, source: src, ctx: ctx) else {
            return FactOutcome(matched: false, message: "", trace: FactTrace(predicate: "in decanate", matched: false, source: src))
        }
        let matched = actual == decanate
        let trace = FactTrace(subject: ctx.describe(id, in: src), predicate: "in decanate",
            expected: "\(decanate)", observed: "\(actual)", matched: matched, source: src,
            closeness: closeness(ctx), explanation: "\(ctx.name(of: id)) is in decanate \(actual)")
        return FactOutcome(matched: matched, message: "\(ctx.name(of: id)) in decanate \(actual). ", trace: trace)
    }
    public func closeness(_ ctx: SearchContext) -> Closeness? {
        let src = subject.source
        guard let id = subject.resolve(ctx), FactValueProvider.decanate(of: id, source: src, ctx: ctx) == decanate,
              let offset = FactValueProvider.signOffset(of: id, source: src, ctx: ctx) else { return Closeness.binary(false) }
        let within = offset - Double((decanate - 1) * 10)
        return Closeness.fromCenterDepth(offset: within, span: 10, unit: .signFraction, explanation: "depth in decanate")
    }
}

/// `<body> in half N` (1..2 — sign halves).
public struct SignHalfFact: SearchFact {
    public let subject: PlanetOperand
    public let half: Int
    public init(subject: PlanetOperand, half: Int) {
        self.subject = subject
        self.half = half
    }
    public var kindKey: String { "position.half" }
    public var description: String { "\(subject.description) in half \(half)" }
    public var requirements: ChartRequirements {
        ChartRequirements(bodies: subject.referencedBodies, needsNatal: subject.source == .natal)
    }
    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        let src = subject.source
        guard let id = subject.resolve(ctx), let actual = FactValueProvider.signHalf(of: id, source: src, ctx: ctx) else {
            return FactOutcome(matched: false, message: "", trace: FactTrace(predicate: "in half", matched: false, source: src))
        }
        let matched = actual == half
        let trace = FactTrace(subject: ctx.describe(id, in: src), predicate: "in sign half",
            expected: "\(half)", observed: "\(actual)", matched: matched, source: src,
            closeness: closeness(ctx), explanation: "\(ctx.name(of: id)) is in sign-half \(actual)")
        return FactOutcome(matched: matched, message: "\(ctx.name(of: id)) in sign's half \(actual). ", trace: trace)
    }
    public func closeness(_ ctx: SearchContext) -> Closeness? {
        let src = subject.source
        guard let id = subject.resolve(ctx), FactValueProvider.signHalf(of: id, source: src, ctx: ctx) == half,
              let offset = FactValueProvider.signOffset(of: id, source: src, ctx: ctx) else { return Closeness.binary(false) }
        let within = offset - Double((half - 1) * 15)
        return Closeness.fromCenterDepth(offset: within, span: 15, unit: .signFraction, explanation: "depth in sign-half")
    }
}

/// `<body> in moolatrikona`.
public struct MoolaTrikonaFact: SearchFact {
    public let subject: PlanetOperand
    public init(subject: PlanetOperand) { self.subject = subject }
    public var kindKey: String { "position.moolatrikona" }
    public var description: String { "\(subject.description) in moolatrikona" }
    public var requirements: ChartRequirements {
        ChartRequirements(bodies: subject.referencedBodies, needsNatal: subject.source == .natal)
    }
    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        let src = subject.source
        guard let id = subject.resolve(ctx), let graha = ctx.graha(id, in: src) else {
            return FactOutcome(matched: false, message: "", trace: FactTrace(predicate: "in moolatrikona", matched: false, source: src))
        }
        let matched = VedicPlanetAttributes.isInMoolaTrikona(graha)
        let signLabel = ctx.effectiveSignName(of: id, in: src).map(ctx.signLabel) ?? ""
        let trace = FactTrace(subject: ctx.describe(id, in: src), predicate: "in moolatrikona",
            expected: "moolatrikona", observed: matched ? "moolatrikona (\(signLabel))" : "not moolatrikona",
            matched: matched, source: src, closeness: closeness(ctx),
            explanation: "\(ctx.name(of: id)) moolatrikona = \(matched)")
        return FactOutcome(matched: matched, message: "\(ctx.name(of: id)) in moolatrikona (\(signLabel)). ", trace: trace)
    }
    public func closeness(_ ctx: SearchContext) -> Closeness? {
        let src = subject.source
        guard let id = subject.resolve(ctx), let graha = ctx.graha(id, in: src),
              VedicPlanetAttributes.isInMoolaTrikona(graha),
              let offset = FactValueProvider.signOffset(of: id, source: src, ctx: ctx),
              let range = MoolaTrikonaRanges.ranges[id] else { return Closeness.binary(false) }
        let center = (range.start + range.end) / 2
        let halfSpan = max(0.0001, (range.end - range.start) / 2)
        let dist = abs(offset - center)
        let normalized = 1.0 - min(dist, halfSpan) / halfSpan
        return Closeness(normalized: normalized, metric: dist, unit: .degrees, explanation: "depth in moolatrikona")
    }
}

/// `<body> in own` (own sign).
public struct OwnSignFact: SearchFact {
    public let subject: PlanetOperand
    public init(subject: PlanetOperand) { self.subject = subject }
    public var kindKey: String { "position.own" }
    public var description: String { "\(subject.description) in own" }
    public var requirements: ChartRequirements {
        ChartRequirements(bodies: subject.referencedBodies, needsNatal: subject.source == .natal)
    }
    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        let src = subject.source
        guard let id = subject.resolve(ctx), let graha = ctx.graha(id, in: src) else {
            return FactOutcome(matched: false, message: "", trace: FactTrace(predicate: "in own sign", matched: false, source: src))
        }
        let matched = VedicPlanetAttributes.isInOwnHouse(graha)
        let signLabel = ctx.effectiveSignName(of: id, in: src).map(ctx.signLabel) ?? ""
        let trace = FactTrace(subject: ctx.describe(id, in: src), predicate: "in own sign",
            expected: "own sign", observed: matched ? "own (\(signLabel))" : "not own",
            matched: matched, source: src, closeness: closeness(ctx),
            explanation: "\(ctx.name(of: id)) own-sign = \(matched)")
        return FactOutcome(matched: matched, message: "\(ctx.name(of: id)) in own sign (\(signLabel)). ", trace: trace)
    }
    public func closeness(_ ctx: SearchContext) -> Closeness? {
        let src = subject.source
        guard let id = subject.resolve(ctx), let graha = ctx.graha(id, in: src),
              VedicPlanetAttributes.isInOwnHouse(graha),
              let offset = FactValueProvider.signOffset(of: id, source: src, ctx: ctx) else { return Closeness.binary(false) }
        return Closeness.fromCenterDepth(offset: offset, span: 30, unit: .signFraction, explanation: "depth in own sign")
    }
}

/// `<body> in friendly|enemy|neutral` (relationship to the current sign's lord).
public struct SignRelationshipFact: SearchFact {
    public let subject: PlanetOperand
    public let relationship: VedicPlanetRelationship

    public init(subject: PlanetOperand, relationship: VedicPlanetRelationship) {
        self.subject = subject
        self.relationship = relationship
    }

    public var kindKey: String { "position.signrelationship.\(relationship.rawValue)" }
    public var description: String { "\(subject.description) in \(relationship.displayName)" }
    public var requirements: ChartRequirements {
        ChartRequirements(bodies: subject.referencedBodies, needsNatal: subject.source == .natal)
    }

    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        let src = subject.source
        guard let id = subject.resolve(ctx), let graha = ctx.graha(id, in: src) else {
            return FactOutcome(matched: false, message: "", trace: FactTrace(predicate: "in \(relationship.displayName) sign", matched: false, source: src))
        }

        let sign = VedicPlanetAttributes.sign(of: graha)
        let signLord = VedicLookup.SimpleLordOfZodiacHouse(sign)
        let actual = VedicPlanetAttributes.signRelationship(of: id, in: sign)
        let matched = actual == relationship
        let signLabel = ctx.signLabel(sign)
        let observed: String
        if let actual {
            observed = "\(actual.displayName) sign (\(signLabel), lord \(ctx.name(of: signLord)))"
        } else if VedicPlanetAttributes.isInOwnHouse(id, in: sign) {
            observed = "own sign (\(signLabel))"
        } else {
            observed = "unsupported sign relationship (\(signLabel), lord \(ctx.name(of: signLord)))"
        }

        let trace = FactTrace(
            subject: ctx.describe(id, in: src),
            predicate: "in \(relationship.displayName) sign",
            expected: "\(relationship.displayName) sign",
            observed: observed,
            matched: matched,
            source: src,
            closeness: closeness(ctx),
            explanation: "\(ctx.name(of: id)) in \(signLabel), lord \(ctx.name(of: signLord)) = \(actual?.displayName ?? "none")"
        )
        let message = matched ? "\(ctx.name(of: id)) in \(relationship.displayName) sign (\(signLabel)). " : ""
        return FactOutcome(matched: matched, message: message, trace: trace)
    }

    public func closeness(_ ctx: SearchContext) -> Closeness? {
        let src = subject.source
        guard let id = subject.resolve(ctx), let graha = ctx.graha(id, in: src),
              VedicPlanetAttributes.signRelationship(of: graha) == relationship,
              let offset = FactValueProvider.signOffset(of: id, source: src, ctx: ctx) else {
            return Closeness.binary(false)
        }
        return Closeness.fromCenterDepth(offset: offset, span: 30, unit: .signFraction, explanation: "depth in \(relationship.displayName) sign")
    }
}
