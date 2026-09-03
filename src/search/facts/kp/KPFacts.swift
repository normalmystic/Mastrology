// KP (Krishnamurti Paddhati) predicates. These read the KP-enriched chart (Placidus cusps
// + sub / sub-sub lord annotations) via the SearchContext KP accessors. Each declares
// `requiredSystem = .kp`, so a query that uses any KP predicate is automatically run on a
// KP chart even when the options select Vedic.

import Foundation

/// `<planet> signifies <house>` — the planet is a significator (any of the four tiers) of
/// the KP house cusp.
public struct KPSignifiesFact: SearchFact {
    public let subject: PlanetOperand
    public let house: Int

    public init(subject: PlanetOperand, house: Int) {
        self.subject = subject
        self.house = house
    }

    public var factKind: FactKind { .kpSignifies }
    public var description: String { "\(subject.description) signifies \(house)" }
    public var requirements: ChartRequirements {
        ChartRequirements(
            bodies: subject.referencedBodies.union(GrahaGroup.planets.members),
            needsHouses: true,
            needsNatal: subject.source == .natal,
            needsFullChart: true,
            requiredSystem: .kp
        )
    }

    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        let src = subject.source
        guard let id = subject.resolve(ctx) else {
            return FactOutcome(matched: false, message: "", trace: FactTrace(predicate: "signifies", matched: false, source: src))
        }
        let houses = ctx.kpSignifiedHouses(of: id, in: src)
        let matched = houses.contains(house)
        let observed = houses.isEmpty ? "no houses" : houses.sorted().map(String.init).joined(separator: ",")
        let trace = FactTrace(
            subject: ctx.describe(id, in: src),
            predicate: "signifies house",
            expected: "house \(house)",
            observed: "signifies \(observed)",
            matched: matched,
            source: src,
            closeness: Closeness.binary(matched),
            explanation: "\(ctx.name(of: id)) signifies houses [\(observed)]"
        )
        return FactOutcome(matched: matched,
                           message: matched ? "\(ctx.name(of: id)) signifies house \(house). " : "",
                           trace: trace)
    }
}

/// `<planet> is ruling` / `<planet> rulingplanet` — the planet is among the chart's KP
/// ruling planets (day / lagna / moon sign-star-sub lords).
public struct KPRulingPlanetFact: SearchFact {
    public let subject: PlanetOperand

    public init(subject: PlanetOperand) {
        self.subject = subject
    }

    public var factKind: FactKind { .kpRuling }
    public var description: String { "\(subject.description) is ruling" }
    public var requirements: ChartRequirements {
        ChartRequirements(
            bodies: subject.referencedBodies.union(GrahaGroup.planets.members),
            needsHouses: true,
            needsSunrise: true,
            needsNatal: subject.source == .natal,
            needsFullChart: true,
            requiredSystem: .kp
        )
    }

    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        let src = subject.source
        guard let id = subject.resolve(ctx) else {
            return FactOutcome(matched: false, message: "", trace: FactTrace(predicate: "is ruling", matched: false, source: src))
        }
        let matched = ctx.kpIsRulingPlanet(id, in: src)
        let trace = FactTrace(
            subject: ctx.describe(id, in: src),
            predicate: "is ruling planet",
            expected: "ruling planet",
            observed: matched ? "ruling" : "not ruling",
            matched: matched,
            source: src,
            closeness: Closeness.binary(matched),
            explanation: "\(ctx.name(of: id)) ruling planet = \(matched)"
        )
        return FactOutcome(matched: matched,
                           message: matched ? "\(ctx.name(of: id)) is a ruling planet. " : "",
                           trace: trace)
    }
}
