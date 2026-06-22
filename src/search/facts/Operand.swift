// How a fact names the planet(s) it talks about. Operands may be chart-qualified
// (transit/natal), recursively derived (starlordof / signlordof / lordof-house),
// or a group (benefics/malefics/planets).

/// A predicate operand that resolves to a single graha.
public indirect enum PlanetOperand: Sendable {
 /// A concrete graha read from a chart.
    case body(GrahaId, ChartSource)
 /// The sign lord of a house/cusp (e.g. `lordof10`, `signlordof 10th`).
    case houseSignLordOf(Int, ChartSource)
 /// The nakshatra lord of a house/cusp longitude.
    case houseStarLordOf(Int, ChartSource)
 /// The KP sub-lord of a house cusp longitude (forces KP).
    case houseSubLordOf(Int, ChartSource)
 /// The KP sub-sub-lord of a house cusp longitude (forces KP).
    case houseSubSubLordOf(Int, ChartSource)
 /// The nakshatra (Vimsottari) lord of the inner operand's star.
    case starLordOf(PlanetOperand)
 /// The sign lord of the inner operand's sign.
    case signLordOf(PlanetOperand)
 /// The KP sub-lord of the inner operand's longitude (KP system).
    case subLordOf(PlanetOperand)
 /// The KP sub-sub-lord of the inner operand's longitude (KP system).
    case subSubLordOf(PlanetOperand)

    public var source: ChartSource {
        switch self {
        case .body(_, let s),
             .houseSignLordOf(_, let s), .houseStarLordOf(_, let s),
             .houseSubLordOf(_, let s), .houseSubSubLordOf(_, let s): return s
        case .starLordOf(let inner), .signLordOf(let inner),
             .subLordOf(let inner), .subSubLordOf(let inner): return inner.source
        }
    }

 /// True when resolving this operand needs a KP chart (sub / sub-sub lords).
    public var requiresKP: Bool {
        switch self {
        case .body, .houseSignLordOf, .houseStarLordOf: return false
        case .starLordOf(let inner), .signLordOf(let inner): return inner.requiresKP
        case .subLordOf, .subSubLordOf, .houseSubLordOf, .houseSubSubLordOf: return true
        }
    }

 /// Resolve to a concrete graha id against the chart, or nil if unresolvable.
    public func resolve(_ ctx: SearchContext) -> GrahaId? {
        switch self {
        case .body(let id, _):
            return id
        case .houseSignLordOf(let house, let source):
            return ctx.houseSignLord(of: house, in: source)
        case .houseStarLordOf(let house, let source):
            return ctx.houseStarLord(of: house, in: source)
        case .houseSubLordOf(let house, let source):
            return ctx.houseSubLord(of: house, in: source)
        case .houseSubSubLordOf(let house, let source):
            return ctx.houseSubSubLord(of: house, in: source)
        case .starLordOf(let inner):
            guard let innerId = inner.resolve(ctx),
                  let star = ctx.star27(of: innerId, in: inner.source)
            else { return nil }
            return VimsottariDasaSystem.LordOfNakshatra(star)
        case .signLordOf(let inner):
            guard let innerId = inner.resolve(ctx),
                  let sign = ctx.signName(of: innerId, in: inner.source)
            else { return nil }
            return VedicLookup.SimpleLordOfZodiacHouse(sign)
        case .subLordOf(let inner):
            guard let innerId = inner.resolve(ctx) else { return nil }
            return ctx.kpSubLord(of: innerId, in: inner.source)
        case .subSubLordOf(let inner):
            guard let innerId = inner.resolve(ctx) else { return nil }
            return ctx.kpSubSubLord(of: innerId, in: inner.source)
        }
    }

 /// Display label for traces/messages.
    public func label(_ ctx: SearchContext) -> String {
        switch self {
        case .body(let id, let src):
            let name = GrahaNames.displayed(code: id, with: ctx.display).name
            return src == .natal ? "natal \(name)" : name
        case .houseSignLordOf(let house, let src):
            return "\(src == .natal ? "natal " : "")lord of house \(house)"
        case .houseStarLordOf(let house, let src):
            return "\(src == .natal ? "natal " : "")star lord of house \(house)"
        case .houseSubLordOf(let house, let src):
            return "\(src == .natal ? "natal " : "")sub lord of house \(house)"
        case .houseSubSubLordOf(let house, let src):
            return "\(src == .natal ? "natal " : "")sub-sub lord of house \(house)"
        case .starLordOf(let inner):
            return "star lord of \(inner.label(ctx))"
        case .signLordOf(let inner):
            return "sign lord of \(inner.label(ctx))"
        case .subLordOf(let inner):
            return "sub lord of \(inner.label(ctx))"
        case .subSubLordOf(let inner):
            return "sub-sub lord of \(inner.label(ctx))"
        }
    }

    public var description: String {
        switch self {
        case .body(let id, let src):
            let n = id.rawValue
            return src == .natal ? "natal \(n)" : n
        case .houseSignLordOf(let house, let src):
            return "\(src == .natal ? "natal " : "")lordof\(house)"
        case .houseStarLordOf(let house, let src):
            return "\(src == .natal ? "natal " : "")starlordof house\(house)"
        case .houseSubLordOf(let house, let src):
            return "\(src == .natal ? "natal " : "")sublordof house\(house)"
        case .houseSubSubLordOf(let house, let src):
            return "\(src == .natal ? "natal " : "")subsublordof house\(house)"
        case .starLordOf(let inner): return "starlordof \(inner.description)"
        case .signLordOf(let inner): return "signlordof \(inner.description)"
        case .subLordOf(let inner): return "sublordof \(inner.description)"
        case .subSubLordOf(let inner): return "subsublordof \(inner.description)"
        }
    }

 /// The grahas this operand reads from a chart (for ChartRequirements).
    public var referencedBodies: Set<GrahaId> {
        switch self {
        case .body(let id, _): return [id]
        case .houseSignLordOf:
 // Whole-sign house lordship reads Lagna; the resolved lord can be any planet.
            return GrahaGroup.planets.members.union([.lagna])
        case .houseStarLordOf, .houseSubLordOf, .houseSubSubLordOf:
            return GrahaGroup.planets.members.union([.lagna])
        case .starLordOf(let inner), .signLordOf(let inner),
             .subLordOf(let inner), .subSubLordOf(let inner):
 // Resolving a lord can land on any graha, so require the standard set.
            return inner.referencedBodies.union(GrahaGroup.planets.members)
        }
    }
}

/// A named group of grahas.
public enum GrahaGroup: String, Sendable, CaseIterable {
    case benefics
    case malefics
    case planets

 /// The candidate members (group membership for benefics/malefics is chart-dependent
 /// and resolved at evaluation time; `planets` is the fixed set).
    public var members: Set<GrahaId> {
        [.sun, .moon, .mars, .mercury, .jupiter, .venus, .saturn, .rahu, .kethu]
    }

 /// The members of this group at a given moment.
    public func resolve(_ ctx: SearchContext, source: ChartSource = .transit) -> [GrahaId] {
        let all: [GrahaId] = [.sun, .moon, .mars, .mercury, .jupiter, .venus, .saturn, .rahu, .kethu]
        switch self {
        case .planets:
            return all
        case .benefics:
            return all.filter { VedicMaleficBenefic.isBenefic($0, ctx, source: source) }
        case .malefics:
            return all.filter { VedicMaleficBenefic.isMalefic($0, ctx, source: source) }
        }
    }
}
