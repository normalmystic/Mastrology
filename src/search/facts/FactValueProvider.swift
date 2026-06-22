// Typed numeric/categorical accessors off a resolved subject. Comparison predicates,
// range predicates, and closeness scoring all read through here so they stay consistent.

/// A queryable scalar property of a graha.
public enum FactProperty: String, Sendable, CaseIterable {
    case longitude
    case speed
    case sign
    case star
    case pada
    case house
    case decanate
    case half

 /// Convenience parse from a token.
    public static func from(_ token: String) -> FactProperty? {
        switch token.lowercased() {
        case "longitude", "long", "lon": return .longitude
        case "speed", "spd": return .speed
        case "sign", "rasi": return .sign
        case "star", "nakshatra", "nak": return .star
        case "pada": return .pada
        case "house", "bhava": return .house
        case "decanate", "dec", "deca": return .decanate
        case "half", "shalf", "signhalf": return .half
        default: return nil
        }
    }

 /// Whether the property needs whole-sign house enrichment.
    public var needsHouses: Bool { self == .house }
 /// Whether the property needs body speeds.
    public var needsSpeeds: Bool { self == .speed }
}

public enum FactValueProvider {
 /// The scalar value of `property` for `id`, honouring the active divisional scope for
 /// sign/star-derived values. Returns nil when unavailable.
    public static func value(
        of property: FactProperty,
        for id: GrahaId,
        source: ChartSource,
        ctx: SearchContext
    ) -> Double? {
        switch property {
        case .longitude:
            return ctx.longitude(of: id, in: source)?.value
        case .speed:
            return ctx.speed(of: id, in: source)
        case .sign:
            return ctx.effectiveSignNumber(of: id, in: source).map(Double.init)
        case .star:
            return ctx.star27(of: id, in: source).map { Double($0.Number) }
        case .pada:
            return ctx.pada(of: id, in: source).map(Double.init)
        case .house:
            return ctx.houseNumber(of: id, in: source).map(Double.init)
        case .decanate:
            return decanate(of: id, source: source, ctx: ctx).map(Double.init)
        case .half:
            return signHalf(of: id, source: source, ctx: ctx).map(Double.init)
        }
    }

 /// Offset (0..<30) within the body's sign.
    public static func signOffset(of id: GrahaId, source: ChartSource, ctx: SearchContext) -> Double? {
        guard let lon = ctx.longitude(of: id, in: source)?.value else { return nil }
        return lon.truncatingRemainder(dividingBy: 30.0)
    }

    public static func decanate(of id: GrahaId, source: ChartSource, ctx: SearchContext) -> Int? {
        guard let offset = signOffset(of: id, source: source, ctx: ctx) else { return nil }
        return min(3, Int(offset / 10.0) + 1)
    }

    public static func signHalf(of id: GrahaId, source: ChartSource, ctx: SearchContext) -> Int? {
        guard let offset = signOffset(of: id, source: source, ctx: ctx) else { return nil }
        return offset < 15.0 ? 1 : 2
    }
}
