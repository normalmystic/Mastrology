// Chart-coupled facade over the pure Vedic calculation modules.
//
// The engines (DivisionalChart, Ashtakavarga,
// Tithi / PanchangYoga / Karana) are deliberately *chart-free*: they take
// raw longitudes / sign placements so they can be golden-tested in isolation.
// This thin facade is the missing other half — it reads the relevant body
// longitudes out of a populated `Horoscope` and forwards them to those engines,
// so the natal chart pipeline can actually drive them.
//
// It adds no astrology of its own: every result is produced by the underlying
// (already independently validated) module.

import Foundation

/// A read-through view that drives the pure Vedic engines from a `Horoscope`.
public struct VedicChart {

 /// The grahas placed in every divisional chart / panchang readout, in the
 /// conventional display order (Lagna first, then the nine grahas).
    public static let standardBodies: [GrahaId] = [.lagna] + GrahaId.classicalNine

    public let horoscope: Horoscope

    public init(_ horoscope: Horoscope) {
        self.horoscope = horoscope
    }

 /// Convenience initializer for callers that only have a birth/transit moment.
 /// Uses the default `VedicCalc` pipeline to populate the backing horoscope.
    public init(_ moment: Moment) {
        self.init(VedicCalc().generate(for: moment))
    }

 // MARK: - Body access

 /// Sidereal longitude of a graha, or `nil` if it is absent from the chart.
    public func longitude(of id: GrahaId) -> Degree? {
        horoscope.graha(id)?.sidereal.longitude
    }

 /// Sidereal sign (1 = Aries … 12 = Pisces) of a graha.
    public func sign(of id: GrahaId) -> Int? {
        longitude(of: id)?.toZodiacSignNumber()
    }

 /// Positioned Vedic special bodies in a caller-defined display order.
    public func specialBodies(in order: [VedicSpecialBody.Code]) -> [VedicSpecialBody] {
        let bodiesByCode: [VedicSpecialBody.Code: VedicSpecialBody] = Dictionary(uniqueKeysWithValues: horoscope.bodies.compactMap { body in
            guard let special = body as? VedicSpecialBody else { return nil }
            return (special.code, special)
        })
        return order.compactMap { bodiesByCode[$0] }
    }

 /// Non-Sahama positioned auxiliary points in report/source order.
    public func auxiliarySpecialBodies() -> [VedicSpecialBody] {
        specialBodies(in: VedicSpecialBody.Code.generatedAuxiliaryPositioned)
    }

 /// Sahama points in the order populated by `VedicCalc`.
    public func sahamaBodies() -> [VedicSpecialBody] {
        specialBodies(in: .sahama)
    }

 /// Positioned Vedic special bodies in the order they were populated.
    public func specialBodies(in category: VedicSpecialBody.Category) -> [VedicSpecialBody] {
        horoscope.bodies.compactMap { body in
            guard let special = body as? VedicSpecialBody,
                  special.code.category == category
            else { return nil }
            return special
        }
    }

 // MARK: - Divisional charts

    public var vargaOptions: VedicCalculationOptions.VargaCalcOptions {
        (horoscope.ctx.calcOptions as? VedicCalculationOptions)?.Varga
            ?? VedicCalculationOptions.VargaCalcOptions()
    }

    public func divisionalChart(for kind: DivisionalChartKind) -> DivisionalChart {
        Varga.chart(for: kind, options: vargaOptions)
    }

 /// The divisional sign of a single graha in `chart`.
    public func divisionalSign(_ chart: DivisionalChart, of id: GrahaId) -> Int? {
        longitude(of: id).map(chart.sign(of:))
    }

 /// The divisional sign of a single graha using the variant configured for `kind`.
    public func divisionalSign(kind: DivisionalChartKind, of id: GrahaId) -> Int? {
        divisionalSign(divisionalChart(for: kind), of: id)
    }

 /// Detailed divisional position of a single graha in `chart`.
    public func divisionalPosition(_ chart: DivisionalChart, of id: GrahaId) -> DivisionalChartPosition? {
        longitude(of: id).map { chart.position(of: $0) }
    }

 /// Detailed divisional position using the variant configured for `kind`.
    public func divisionalPosition(kind: DivisionalChartKind, of id: GrahaId) -> DivisionalChartPosition? {
        divisionalPosition(divisionalChart(for: kind), of: id)
    }

 /// The full divisional chart: every present standard body mapped to its
 /// divisional sign.
    public func divisionalChart(_ chart: DivisionalChart) -> DivisionalSignChart {
        var placements: [GrahaId: ZodiacSign.Name] = [:]
        for id in Self.standardBodies {
            if let sign = divisionalSign(chart, of: id),
               let name = ZodiacSign.Name(rawValue: sign) {
                placements[id] = name
            }
        }
        return DivisionalSignChart(chart: chart, placements: placements)
    }

 /// The full divisional chart using the variant configured for `kind`.
    public func divisionalChart(kind: DivisionalChartKind) -> DivisionalSignChart {
        divisionalChart(divisionalChart(for: kind))
    }

 /// Full detailed divisional positions for every present standard body.
    public func divisionalPositions(_ chart: DivisionalChart) -> [GrahaId: DivisionalChartPosition] {
        var result: [GrahaId: DivisionalChartPosition] = [:]
        for id in Self.standardBodies {
            if let position = divisionalPosition(chart, of: id) { result[id] = position }
        }
        return result
    }

 /// Full detailed divisional positions using the variant configured for `kind`.
    public func divisionalPositions(kind: DivisionalChartKind) -> [GrahaId: DivisionalChartPosition] {
        divisionalPositions(divisionalChart(for: kind))
    }

 // MARK: - Ashtakavarga

 /// Maps an ashtakavarga body to the graha that supplies its sign.
    private static let ashtakavargaGraha: [AshtakavargaBody: GrahaId] = [
        .sun: .sun, .moon: .moon, .mars: .mars, .mercury: .mercury,
        .jupiter: .jupiter, .venus: .venus, .saturn: .saturn, .lagna: .lagna,
    ]

 /// Ashtakavarga (BAV / SAV) computed from the chart's sign placements.
    public func ashtakavarga() throws -> Ashtakavarga {
        var signs: [AshtakavargaBody: Int] = [:]
        for body in AshtakavargaBody.allCases {
            if let id = Self.ashtakavargaGraha[body], let s = sign(of: id) {
                signs[body] = s
            }
        }
        let occupied = Set(Self.standardBodies.compactMap { sign(of: $0) })
        return try Ashtakavarga(signs: signs, occupiedSigns: occupied)
    }

    public func ashtakavargaPindas() throws -> Ashtakavarga.Pindas {
        try ashtakavarga().pindas()
    }

 // MARK: - Dasa

    public func dasa(_ id: DasaId? = nil) throws -> DasaTimeline {
        if let id {
            return try DasaSystem().timeline(for: horoscope, id: id)
        }
        let options = (horoscope.ctx.calcOptions as? VedicCalculationOptions)?.Dasa
            ?? VedicCalculationOptions.DasaCalcOptions()
        return try DasaSystem().timeline(for: horoscope, id: options.selectedDasa)
    }

 /// Vimsottari maha-dasa periods seeded from the chart's Moon longitude.
    public func vimsottariMahaDasa(cycle: Int = 0) -> [DasaEntry]? {
        return VimsottariDasa(horoscope).MahaDasa(cycle: cycle)
    }

    public func runningDasa(
        _ id: DasaId? = nil,
        at moment: Moment
    ) throws -> (any DasaTimelineEntry)? {
        let timeline = try self.dasa(id)
        let options = (horoscope.ctx.calcOptions as? VedicCalculationOptions)?.Dasa
            ?? VedicCalculationOptions.DasaCalcOptions()
        return timeline.runningEntry(
            at: moment,
            birth: horoscope.moment,
            context: horoscope.ctx,
            yearDuration: options.yearDuration,
            savanaMethod: options.savanaYearMethod
        )
    }

    public func applicableDasas(divisionalChart: DivisionalChart = .rasi) throws -> [DasaId] {
        let chart = try RasiDasaChart(
            horoscope: horoscope,
            chart: divisionalChart
        )
        let navamsa = try RasiDasaChart(horoscope: horoscope, chart: .navamsa)
        let dwadasamsa = try RasiDasaChart(horoscope: horoscope, chart: .dwadasamsa)

        var result: [DasaId] = []
        if Self.isAshtottariApplicable(chart) { result.append(.ashtottari) }
        if Self.isChaturaaseetiSamaApplicable(chart) { result.append(.chaturaaseetiSama) }
        if navamsa.ascendantHouse == 1 || navamsa.ascendantHouse == 6 { result.append(.dwadashottari) }
        if Self.isDwisatpathiApplicable(chart) { result.append(.dwisatpathi) }
        if dwadasamsa.ascendantHouse == 3 { result.append(.panchottari) }
        if chart.ascendantHouse == navamsa.ascendantHouse { result.append(.satabdika) }
        if chart.house(ofPlanet: 0) == chart.ascendantHouse { result.append(.shashtisama) }
        return result
    }

    private static func isAshtottariApplicable(_ chart: RasiDasaChart) -> Bool {
        let ascendant = chart.ascendantHouse
        let lagnaLord = chart.houseOwnerIndex(of: ascendant)
        guard let lagnaLordHouse = chart.house(ofPlanet: lagnaLord),
              let rahuHouse = chart.house(ofPlanet: RasiDasaSupport.rahuId)
        else { return false }
        return rahuHouse != ascendant
            && (trines(from: lagnaLordHouse).contains(rahuHouse)
                || quadrants(from: lagnaLordHouse).contains(rahuHouse))
    }

    private static func isChaturaaseetiSamaApplicable(_ chart: RasiDasaChart) -> Bool {
        let tenthHouse = (chart.ascendantHouse + 9) % 12
        let tenthLord = chart.houseOwnerIndex(of: tenthHouse)
        return chart.house(ofPlanet: tenthLord) == tenthHouse
    }

    private static func isDwisatpathiApplicable(_ chart: RasiDasaChart) -> Bool {
        let lagna = chart.ascendantHouse
        let lagnaLord = chart.houseOwnerIndex(of: lagna)
        let seventhHouse = (lagna + 6) % 12
        let seventhLord = chart.houseOwnerIndex(of: seventhHouse)
        return chart.house(ofPlanet: seventhLord) == lagna
            || chart.house(ofPlanet: lagnaLord) == seventhHouse
    }

    private static func trines(from sign: Int) -> Set<Int> {
        [sign, (sign + 4) % 12, (sign + 8) % 12]
    }

    private static func quadrants(from sign: Int) -> Set<Int> {
        [sign, (sign + 3) % 12, (sign + 6) % 12, (sign + 9) % 12]
    }

 // MARK: - Panchang

 /// The tithi at the chart's instant, from the Sun and Moon.
    public func tithi() -> Tithi? {
        guard let sun = longitude(of: .sun), let moon = longitude(of: .moon) else { return nil }
        return Tithi(sun: sun, moon: moon)
    }

 /// The (panchang) yoga at the chart's instant, from the Sun and Moon.
    public func yoga() -> PanchangYoga? {
        guard let sun = longitude(of: .sun), let moon = longitude(of: .moon) else { return nil }
        return PanchangYoga(sun: sun, moon: moon)
    }

 /// The karana at the chart's instant, from the Sun and Moon.
    public func karana() -> Karana? {
        guard let sun = longitude(of: .sun), let moon = longitude(of: .moon) else { return nil }
        return Karana(sun: sun, moon: moon)
    }
}
