// The per-step evaluation context handed to every fact. It carries the transit chart
// (the stepping chart), an optional fixed natal chart (for transit-to-natal queries),
// the active divisional scope, the effective orb, and convenience accessors so facts and
// closeness scoring read positions consistently.
//
// Not Sendable: it wraps a `Horoscope`/`VedicChart` and is used transiently within a
// single evaluation task. Facts themselves are Sendable value types.

/// Which chart an operand resolves against.
public enum ChartSource: String, Sendable, Equatable {
 /// The stepping / transit chart (default).
    case transit
 /// The fixed natal chart (transit-to-natal queries).
    case natal
}

public struct SearchContext {
 /// The stepping chart at this moment.
    public let transit: VedicChart
 /// Optional fixed natal chart for transit-to-natal queries.
    public let natal: VedicChart?
 /// The moment this chart represents.
    public let moment: Moment
 /// Display context for names in messages.
    public let display: DisplayContext
 /// Active divisional scope (set by an `in Dn` / `in navamsa` prefix), else nil = rasi.
    public let divisionalScope: DivisionalChartKind?
 /// Effective aspect orb for facts that don't override it.
    public let orb: Double
 /// The astrology system the charts were built in.
    public let system: AstroSystem

    public init(
        transit: VedicChart,
        natal: VedicChart? = nil,
        moment: Moment,
        display: DisplayContext = DisplayContext(),
        divisionalScope: DivisionalChartKind? = nil,
        orb: Double = 3.0,
        system: AstroSystem = .vedic
    ) {
        self.transit = transit
        self.natal = natal
        self.moment = moment
        self.display = display
        self.divisionalScope = divisionalScope
        self.orb = orb
        self.system = system
    }

 /// Returns a copy scoped to a divisional chart (used by the `in Dn` prefix).
    public func scoped(to kind: DivisionalChartKind?) -> SearchContext {
        SearchContext(
            transit: transit,
            natal: natal,
            moment: moment,
            display: display,
            divisionalScope: kind,
            orb: orb,
            system: system
        )
    }

 /// The underlying calculation context (ephemeris/options) of the transit chart.
    public var calcContext: any Context { transit.horoscope.ctx }

 // MARK: - Chart resolution

    public func chart(_ source: ChartSource) -> VedicChart? {
        switch source {
        case .transit: return transit
        case .natal: return natal
        }
    }

 // MARK: - Body accessors (rasi)

    public func graha(_ id: GrahaId, in source: ChartSource = .transit) -> (any Graha)? {
        chart(source)?.horoscope.graha(id)
    }

    public func longitude(of id: GrahaId, in source: ChartSource = .transit) -> Degree? {
        chart(source)?.longitude(of: id)
    }

    public func signNumber(of id: GrahaId, in source: ChartSource = .transit) -> Int? {
        chart(source)?.sign(of: id)
    }

    public func signName(of id: GrahaId, in source: ChartSource = .transit) -> ZodiacSign.Name? {
        signNumber(of: id, in: source).flatMap { ZodiacSign.Name(rawValue: $0) }
    }

    public func star27(of id: GrahaId, in source: ChartSource = .transit) -> Nakshatra27? {
        longitude(of: id, in: source)?.toNakshatra27()
    }

    public func star28(of id: GrahaId, in source: ChartSource = .transit) -> Nakshatra28? {
        longitude(of: id, in: source).map { Nakshatra28(longitude: $0) }
    }

    public func pada(of id: GrahaId, in source: ChartSource = .transit) -> Int? {
        longitude(of: id, in: source)?.toNakshatra27Pada()
    }

    public func houseNumber(of id: GrahaId, in source: ChartSource = .transit) -> Int? {
        chart(source)?.horoscope.graha(id)?.sidereal.house?.houseNo
    }

 /// Sidereal longitude of a house cusp, when the chart carries explicit cusps.
    public func houseCuspLongitude(of house: Int, in source: ChartSource = .transit) -> Degree? {
        if let explicit = explicitHouseCuspLongitude(of: house, in: source) {
            return explicit
        }
        guard let sign = wholeSignHouseSignName(of: house, in: source) else { return nil }
        return Degree(Double(sign.rawValue - 1) * 30.0)
    }

    private func explicitHouseCuspLongitude(of house: Int, in source: ChartSource = .transit) -> Degree? {
        guard (1...12).contains(house),
              let h = chart(source)?.horoscope else { return nil }
        if let kp = KPLookup.cusp(house, in: h) {
            return kp.longi
        }
        return nil
    }

 /// The sign occupied by a house. In KP this uses the Placidus cusp when present; in
 /// Vedic it falls back to whole-sign houses from the Lagna.
    public func houseSignName(of house: Int, in source: ChartSource = .transit) -> ZodiacSign.Name? {
        guard (1...12).contains(house) else { return nil }
        if let cusp = explicitHouseCuspLongitude(of: house, in: source) {
            return cusp.toZodiacSignCode()
        }
        return wholeSignHouseSignName(of: house, in: source)
    }

    private func wholeSignHouseSignName(of house: Int, in source: ChartSource = .transit) -> ZodiacSign.Name? {
        guard let lagna = signNumber(of: .lagna, in: source),
              let sign = ZodiacSign.Name(rawValue: ((lagna - 1 + house - 1) % 12) + 1) else {
            return nil
        }
        return sign
    }

    public func houseSignLord(of house: Int, in source: ChartSource = .transit) -> GrahaId? {
        houseSignName(of: house, in: source).map(VedicLookup.SimpleLordOfZodiacHouse)
    }

    public func houseStarLord(of house: Int, in source: ChartSource = .transit) -> GrahaId? {
        guard let cusp = houseCuspLongitude(of: house, in: source) else { return nil }
        return VimsottariDasaSystem.LordOfNakshatra(cusp.toNakshatra27())
    }

    public func houseSubLord(of house: Int, in source: ChartSource = .transit) -> GrahaId? {
        guard let cusp = houseCuspLongitude(of: house, in: source) else { return nil }
        return Self.kpSubMap.sub(for: cusp)?.subLord
    }

    public func houseSubSubLord(of house: Int, in source: ChartSource = .transit) -> GrahaId? {
        guard let cusp = houseCuspLongitude(of: house, in: source) else { return nil }
        return Self.kpSubMap.subSub(for: cusp)?.subSubLord
    }

    public func speed(of id: GrahaId, in source: ChartSource = .transit) -> Double? {
        chart(source)?.horoscope.graha(id)?.sidereal.NumericSpeed
    }

    public func isRetrograde(_ id: GrahaId, in source: ChartSource = .transit) -> Bool {
        chart(source)?.horoscope.graha(id)?.sidereal.retrograde() ?? false
    }

 // MARK: - Divisional-aware accessors

 /// The sign of a body honouring the active divisional scope (rasi when none).
    public func effectiveSignNumber(of id: GrahaId, in source: ChartSource = .transit) -> Int? {
        guard let scope = divisionalScope else { return signNumber(of: id, in: source) }
        return chart(source)?.divisionalSign(kind: scope, of: id)
    }

    public func effectiveSignName(of id: GrahaId, in source: ChartSource = .transit) -> ZodiacSign.Name? {
        effectiveSignNumber(of: id, in: source).flatMap { ZodiacSign.Name(rawValue: $0) }
    }

 // MARK: - Panchang

    public func tithi() -> Tithi? { transit.tithi() }
    public func yoga() -> PanchangYoga? { transit.yoga() }
    public func karana() -> Karana? { transit.karana() }

 // MARK: - KP (Krishnamurti Paddhati)

 /// The 249/2193 KP sub division table (expensive to build, so cached process-wide).
 /// Immutable after construction and only read, so concurrent access is safe.
    static let kpSubMap = KPSubMap()

 /// The KP star (nakshatra-Vimsottari) lord of a body, from its longitude.
    public func kpStarLord(of id: GrahaId, in source: ChartSource = .transit) -> GrahaId? {
        Self.kpSubMap.sub(for: longitude(of: id, in: source) ?? Degree(0))?.starLord
    }

 /// The KP sub-lord of a body, from its longitude. Meaningful only on a KP chart.
    public func kpSubLord(of id: GrahaId, in source: ChartSource = .transit) -> GrahaId? {
        guard let lon = longitude(of: id, in: source) else { return nil }
        return Self.kpSubMap.sub(for: lon)?.subLord
    }

 /// The KP sub-sub-lord of a body, from its longitude. Meaningful only on a KP chart.
    public func kpSubSubLord(of id: GrahaId, in source: ChartSource = .transit) -> GrahaId? {
        guard let lon = longitude(of: id, in: source) else { return nil }
        return Self.kpSubMap.subSub(for: lon)?.subSubLord
    }

 /// The houses a body signifies (all four significator tiers), from the enriched KP chart.
    public func kpSignifiedHouses(of id: GrahaId, in source: ChartSource = .transit) -> [Int] {
        guard let h = chart(source)?.horoscope else { return [] }
        return KPPlanetSignifications(graha: id, in: h)?.all ?? []
    }

 /// Whether a body is among the KP ruling planets of the enriched KP chart.
    public func kpIsRulingPlanet(_ id: GrahaId, in source: ChartSource = .transit) -> Bool {
        guard let h = chart(source)?.horoscope else { return false }
        return KPRulingPlanets(in: h).all.contains(id)
    }
}
