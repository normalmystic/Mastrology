//
// Narayana (Padakrama) dasa. Seed = stronger of Lagna vs 7th; the 12-sign Mahā
// progression comes from the fixed tables (with Ketu/Saturn-in-seed exceptions);
// each Mahā lasts `_dhasa_duration` years; a complement cycle of (12 − dur)
// follows; antardasa order is seeded from the stronger of the dispositors of the
// Mahā sign and its 7th, with Saturn/Ketu direction exceptions.

import Foundation

struct NarayanaWaveDasa: RasiDasaTimelineSource {
    let h: Horoscope
    let definition: any DasaDefinition

    init(_ horoscope: Horoscope, definition: (any DasaDefinition)? = nil) {
        self.h = horoscope
        self.definition = definition ?? Self.definitions[0]
    }

    func rasiPeriods() throws -> [RasiDasaPeriod] {

        let horoscope = h

        let options = dasaOptions
        if definition.id == .varshaNarayana {
            return try Self.varshaNarayanaPaths(in: horoscope, options: options)
        }

        let chart = try RasiDasaChart(horoscope: horoscope)
        let depth = options.depth.rawValue

        let asc = chart.ascendantHouse
        let seed = chart.strongerRasi(asc, (asc + 6) % 12)

        var progression = Self.normalProgression[seed]
        if chart.house(ofPlanet: RasiDasaSupport.ketuId) == seed {
            progression = Self.ketuProgression[seed]
        } else if chart.house(ofPlanet: RasiDasaSupport.saturnId) == seed {
            progression = Self.saturnProgression[seed]
        }

        let cycle1 = progression.map { Double(Self.dhasaDuration(chart: chart, sign: $0)) }

        var segments: [(sign: Int, years: Double)] = []
        for (index, lord) in progression.enumerated() {
            segments.append((lord, cycle1[index]))
        }
        for (index, lord) in progression.enumerated() {
            segments.append((lord, max(0.0, 12.0 - cycle1[index])))
        }

        var antarCache: [Int: [Int]] = [:]
        for rasi in 0..<12 { antarCache[rasi] = Self.antardhasaOrder(chart: chart, dhasaRasi: rasi) }

        return RasiDasaWave.periods(
            topSegments: segments,
            childOrder: { antarCache[$0] ?? [] },
            depth: depth
        )
    }

    private static func varshaNarayanaPaths(
        in horoscope: Horoscope,
        options: VedicCalculationOptions.DasaCalcOptions
    ) throws -> [RasiDasaPeriod] {
        let ephemeris = horoscope.ctx.siderealEphemeris
        let jdAtDob = ephemeris.julianDayUT(horoscope.moment)
        let jdAtYears = SolarReturnTransit.nextSolarDate(
            jdAtBirth: jdAtDob,
            place: horoscope.moment.place,
            context: horoscope.ctx,
            years: options.years,
            months: options.months,
            sixtyHours: options.sixtyHours
        )
        let solarMoment = ephemeris.momentFromJulianDay(jdAtYears, at: horoscope.moment.place)
        let solarHoroscope = solarHoroscope(at: solarMoment, context: horoscope.ctx)
        let rasi = try RasiDasaChart(horoscope: solarHoroscope)
        let chart = try RasiDasaChart(
            horoscope: solarHoroscope,
            chart: options.divisionalChart
        )

        let annualHouse = (rasi.ascendantHouse + (options.years - 1) + options.divisionalChart.divisions - 1) % 12
        let owner = chart.houseOwnerIndex(of: annualHouse, checkDuringDasa: true)
        let seed = chart.house(ofPlanet: owner) ?? annualHouse

        var progression = normalProgression[seed]
        if chart.house(ofPlanet: RasiDasaSupport.ketuId) == seed {
            progression = ketuProgression[seed]
        } else if chart.house(ofPlanet: RasiDasaSupport.saturnId) == seed {
            progression = saturnProgression[seed]
        }

        let cycle1 = progression.map { Double(dhasaDuration(chart: chart, sign: $0) * 3) }
        let yearDays = DasaYearDuration.days(
            for: options.yearDuration,
            at: horoscope.moment,
            context: horoscope.ctx,
            savanaMethod: options.savanaYearMethod
        )
        let dhasaFactor = yearDays / 360.0
        let depth = max(1, min(6, options.depth.rawValue))
        var antarCache: [Int: [Int]] = [:]
        for rasi in 0..<12 { antarCache[rasi] = antardhasaOrder(chart: chart, dhasaRasi: rasi) }

        var rows: [RasiDasaPeriod] = []
        var cursorJD = jdAtYears
        let precision = depth + 1

        func offset(_ jd: Double) -> Double {
            (jd - jdAtDob) / yearDays
        }

        func rounded(_ value: Double) -> Double {
            let scale = pow(10.0, Double(precision))
            return (value * scale).rounded() / scale
        }

        func childDurations(_ parentYears: Double) -> [Double] {
            let base = parentYears / 12.0
            return Array(repeating: base, count: 11) + [parentYears - base * 11.0]
        }

        func recurse(level: Int, parentRasi: Int, startJD: Double, parentYears: Double, stack: [Int]) {
            let order = antarCache[parentRasi] ?? []
            let durations = childDurations(parentYears)
            var childStart = startJD
            for index in 0..<min(order.count, durations.count) {
                let child = order[index]
                let childYears = durations[index]
                if level < depth {
                    recurse(level: level + 1, parentRasi: child, startJD: childStart, parentYears: childYears, stack: stack + [child])
                } else {
                    rows.append(RasiDasaPeriod(
                        lords: (stack + [child]).map { ZodiacSign.Name(rawValue: $0 + 1) ?? .Unknown },
                        startOffset: offset(childStart),
                        durationYears: rounded(childYears)
                    ))
                }
                childStart += childYears * dhasaFactor
            }
        }

        for (index, dhasaLord) in progression.enumerated() {
            let years = cycle1[index]
            appendVarshaSegment(
                lord: dhasaLord,
                years: years,
                startJD: cursorJD,
                depth: depth,
                offset: offset,
                rounded: rounded,
                childDurations: childDurations,
                dhasaFactor: dhasaFactor,
                antarCache: antarCache,
                rows: &rows,
                recurse: recurse
            )
            cursorJD += years * dhasaFactor
        }

        for (index, dhasaLord) in progression.enumerated() {
            let years = max(0.0, 12.0 - cycle1[index])
            appendVarshaSegment(
                lord: dhasaLord,
                years: years,
                startJD: cursorJD,
                depth: depth,
                offset: offset,
                rounded: rounded,
                childDurations: childDurations,
                dhasaFactor: dhasaFactor,
                antarCache: antarCache,
                rows: &rows,
                recurse: recurse
            )
            cursorJD += years * dhasaFactor
        }

        return rows
    }

    private static func appendVarshaSegment(
        lord: Int,
        years: Double,
        startJD: Double,
        depth: Int,
        offset: (Double) -> Double,
        rounded: (Double) -> Double,
        childDurations: (Double) -> [Double],
        dhasaFactor: Double,
        antarCache: [Int: [Int]],
        rows: inout [RasiDasaPeriod],
        recurse: (Int, Int, Double, Double, [Int]) -> Void
    ) {
        if depth == 1 {
            rows.append(RasiDasaPeriod(
                lords: [ZodiacSign.Name(rawValue: lord + 1) ?? .Unknown],
                startOffset: offset(startJD),
                durationYears: rounded(years)
            ))
            return
        }
        if depth == 2 {
            let order = antarCache[lord] ?? []
            let durations = childDurations(years)
            var childStart = startJD
            for index in 0..<min(order.count, durations.count) {
                rows.append(RasiDasaPeriod(
                    lords: [
                        ZodiacSign.Name(rawValue: lord + 1) ?? .Unknown,
                        ZodiacSign.Name(rawValue: order[index] + 1) ?? .Unknown,
                    ],
                    startOffset: offset(childStart),
                    durationYears: rounded(durations[index])
                ))
                childStart += durations[index] * dhasaFactor
            }
            return
        }
        recurse(2, lord, startJD, years, [lord])
    }

    private static func solarHoroscope(at moment: Moment, context: any Context) -> Horoscope {
        var horoscope = Horoscope(moment: moment, ctx: context)
        VedicCalc().populateBodies(&horoscope)
        return horoscope
    }

 /// narayana._dhasa_duration (varsha_narayana=False).
    static func dhasaDuration(chart: RasiDasaChart, sign: Int) -> Int {
        let lord = chart.houseOwnerIndex(of: sign)
        let houseOfLord = chart.house(ofPlanet: lord) ?? sign
        var period = RasiDasaSupport.evenFootedSigns.contains(sign)
            ? RasiDasaSupport.countRasis(houseOfLord, sign)
            : RasiDasaSupport.countRasis(sign, houseOfLord)
        period -= 1
        if period <= 0 { period = 12 }
        let strength = FindStronger_JHora.houseStrength(planet: lord, sign: houseOfLord)
        if strength == FindStronger_JHora.exaltedUccham {
            period += 1
        } else if strength == FindStronger_JHora.debilitatedNeecham {
            period -= 1
        }
        return period
    }

 /// narayana._narayana_antardhasa(dhasa_rasi).
    static func antardhasaOrder(chart: RasiDasaChart, dhasaRasi: Int) -> [Int] {
        let lordHouse = chart.houseOfLord(of: dhasaRasi, checkDuringDasa: true)
        let seventhLordHouse = chart.houseOfLord(of: (dhasaRasi + 6) % 12, checkDuringDasa: true)
        let seed = chart.strongerRasi(lordHouse, seventhLordHouse)

        var direction = RasiDasaSupport.oddSigns.contains(seed) ? 1 : -1
        if chart.house(ofPlanet: RasiDasaSupport.saturnId) == seed { direction = 1 }
        if chart.house(ofPlanet: RasiDasaSupport.ketuId) == dhasaRasi { direction *= -1 }

        return (0..<12).map { (((seed + direction * $0) % 12) + 12) % 12 }
    }

 // const.narayana_dhasa_normal_progression
    static let normalProgression: [[Int]] = [
        [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11],
        [1, 8, 3, 10, 5, 0, 7, 2, 9, 4, 11, 6],
        [2, 10, 6, 5, 1, 9, 8, 4, 0, 11, 7, 3],
        [3, 2, 1, 0, 11, 10, 9, 8, 7, 6, 5, 4],
        [4, 9, 2, 7, 0, 5, 10, 3, 8, 1, 6, 11],
        [5, 9, 1, 2, 6, 10, 11, 3, 7, 8, 0, 4],
        [6, 7, 8, 9, 10, 11, 0, 1, 2, 3, 4, 5],
        [7, 2, 9, 4, 11, 6, 1, 8, 3, 10, 5, 0],
        [8, 4, 0, 11, 7, 3, 2, 10, 6, 5, 1, 9],
        [9, 8, 7, 6, 5, 4, 3, 2, 1, 0, 11, 10],
        [10, 3, 8, 1, 6, 11, 4, 9, 2, 7, 0, 5],
        [11, 3, 7, 8, 0, 4, 5, 9, 1, 2, 6, 10],
    ]

 // const.narayana_dhasa_ketu_exception_progression
    static let ketuProgression: [[Int]] = [
        [0, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1],
        [1, 6, 11, 4, 9, 2, 7, 0, 5, 10, 3, 8],
        [2, 6, 10, 11, 3, 7, 8, 0, 4, 5, 9, 1],
        [3, 4, 5, 6, 7, 8, 9, 10, 11, 0, 1, 2],
        [4, 11, 6, 1, 8, 3, 10, 5, 0, 7, 2, 9],
        [5, 1, 9, 8, 4, 0, 11, 7, 3, 2, 10, 6],
        [6, 5, 4, 3, 2, 1, 0, 11, 10, 9, 8, 7],
        [7, 0, 5, 10, 3, 8, 1, 6, 11, 4, 9, 2],
        [8, 0, 4, 5, 9, 1, 2, 6, 10, 11, 3, 7],
        [9, 10, 11, 0, 1, 2, 3, 4, 5, 6, 7, 8],
        [10, 5, 0, 7, 2, 9, 4, 11, 6, 1, 8, 3],
        [11, 7, 3, 2, 10, 6, 5, 1, 9, 8, 4, 0],
    ]

 // const.narayana_dhasa_saturn_exception_progression
    static let saturnProgression: [[Int]] = (0..<12).map { seed in
        (0..<12).map { (seed + $0) % 12 }
    }
}

extension NarayanaWaveDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [RasiDasaDefinition(id: .narayana, entrypoint: .narayanaDhasaForDivisionalChart, multiCycleCount: 2), AnnualDasaDefinition(id: .varshaNarayana, domain: .annual, entrypoint: .varshaNarayanaDhasaBhukthi, resultShape: .rasiLord)] } }
