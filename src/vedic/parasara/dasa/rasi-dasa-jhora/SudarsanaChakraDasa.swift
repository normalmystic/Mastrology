//
// JHora classifies `sudarsana_chakra` as a dasa, but it does not fit the
// generic no-option timeline shape: `get_dhasa_bhukthi` needs chakra arguments
// (cycles, years-from-dob, sidereal/tropical basis, depth) and emits *tuple*
// lords `(lagna_house, moon_house, sun_house)` over its own calendar. Those
// arguments now come from `VedicCalculationOptions.DasaCalcOptions`, and the
// dasa is reached through `DasaSystem` like every other dasa.
//
// Calendar math is done in JHora's "local time as Julian Day" space (the same
// convention as `utils.julian_day_number` / `utils.jd_to_gregorian`), so the
// emitted start instants round-trip exactly against the canonical golden JSON.

import Foundation

/// Standard Gregorian ⇄ Julian-Day conversion in JHora's local-time-as-JD
/// space (no timezone offset), matching `utils.julian_day_number` /
/// `utils.jd_to_gregorian` round-trips.
enum LocalJulianDay {
    static func fromGregorian(year: Int, month: Int, day: Int, hours: Double) -> Double {
        var y = year
        var m = month
        if m <= 2 { y -= 1; m += 12 }
        let a = floor(Double(y) / 100.0)
        let b = 2.0 - a + floor(a / 4.0)
        let jd0 = floor(365.25 * Double(y + 4716)) + floor(30.6001 * Double(m + 1))
            + Double(day) + b - 1524.5
        return jd0 + hours / 24.0
    }

    static func toGregorian(_ jd: Double) -> (year: Int, month: Int, day: Int, hours: Double) {
        let j = jd + 0.5
        let z = floor(j)
        let f = j - z
        var a = z
        if z >= 2_299_161 {
            let alpha = floor((z - 1_867_216.25) / 36_524.25)
            a = z + 1 + alpha - floor(alpha / 4.0)
        }
        let b = a + 1524
        let c = floor((b - 122.1) / 365.25)
        let d = floor(365.25 * c)
        let e = floor((b - d) / 30.6001)
        let dayWithFraction = b - d - floor(30.6001 * e) + f
        let day = Int(floor(dayWithFraction))
        let hours = (dayWithFraction - Double(day)) * 24.0
        let month = e < 14 ? Int(e) - 1 : Int(e) - 13
        let year = month > 2 ? Int(c) - 4716 : Int(c) - 4715
        return (year, month, day, hours)
    }
}

/// Native JHora Sudharsana Chakra dasa (`get_dhasa_bhukthi`).
struct SudarsanaChakraDasa: DasaTimelineSourceContext {
    enum DasaError: Error, Sendable {
        case missingBody
        case rowLimitExceeded(Int)
    }

 /// JHora `_TROPICAL_YEAR` — the default basis when no duration type is set.
    static let tropicalYear = 365.24219052

    let h: Horoscope
    let definition: any DasaDefinition
    private let chart: RasiDasaChart
 /// 0-based `(lagna_house, moon_house, sun_house)`.
    let baseTriple: (Int, Int, Int)

    init(
        _ horoscope: Horoscope,
        divisionalChart: DivisionalChart = .rasi,
        definition: (any DasaDefinition)? = nil
    ) throws {
        self.h = horoscope
        self.definition = definition ?? Self.definitions[0]
        let chart = try RasiDasaChart(horoscope: horoscope, chart: divisionalChart)
        guard let moon = chart.house(ofPlanet: 1), let sun = chart.house(ofPlanet: 0) else {
            throw DasaError.missingBody
        }
        self.chart = chart
        self.baseTriple = (chart.ascendantHouse, moon, sun)
    }

 /// JHora `_sudharsana_antardhasa_seeds`: 12 child triples for a parent.
    private func seeds(for triple: (Int, Int, Int), antardhasaFromLord: Bool) -> [(Int, Int, Int)] {
        let base: (Int, Int, Int)
        if antardhasaFromLord {
            let lords = (
                RasiDasaSupport.standardHouseOwners[triple.0],
                RasiDasaSupport.standardHouseOwners[triple.1],
                RasiDasaSupport.standardHouseOwners[triple.2]
            )
            base = (
                chart.house(ofPlanet: lords.0) ?? triple.0,
                chart.house(ofPlanet: lords.1) ?? triple.1,
                chart.house(ofPlanet: lords.2) ?? triple.2
            )
        } else {
            base = triple
        }
        return (0..<12).map { h in ((base.0 + h) % 12, (base.1 + h) % 12, (base.2 + h) % 12) }
    }

 /// Build the leaf timeline. `jd0` is the (local-space) anchor Julian Day and
 /// `yearDurationDays` is the year basis. Mirrors `get_dhasa_bhukthi` exactly.
    func timeline(
        depth: Int,
        antardhasaFromLordOfDasaSign: Bool,
        dasaCycles: Int,
        jd0: Double,
        yearDurationDays: Double,
        maxRows: Int?
    ) throws -> [any DasaTimelineEntry] {
        let depth = max(1, min(depth, 6))
        let cycles = max(1, dasaCycles)

        let pow12Depth = Int(pow(12.0, Double(depth)))
        let totalRows = cycles * pow12Depth
        if let maxRows, totalRows > maxRows {
            throw DasaError.rowLimitExceeded(totalRows)
        }

        let stepJD = yearDurationDays / pow(12.0, Double(depth - 1))
        let durationYears = 1.0 / pow(12.0, Double(depth - 1))

        func weight(_ lvl: Int) -> Int { Int(pow(12.0, Double(depth - lvl))) }
        func roll(_ t: (Int, Int, Int), _ k: Int) -> (Int, Int, Int) {
            ((t.0 + k) % 12, (t.1 + k) % 12, (t.2 + k) % 12)
        }

        var results: [any DasaTimelineEntry] = []
        results.reserveCapacity(totalRows)

        func emit(_ path: [(Int, Int, Int)], _ k: Int) {
            let startJD = jd0 + Double(k) * stepJD
            let g = LocalJulianDay.toGregorian(startJD)
            results.append(TupleDasaTimeEntry(
                parentDasa: .sudarsanaChakra,
                tuples: path.map { triple in
                    [
                        .label("\(triple.0)"),
                        .label("\(triple.1)"),
                        .label("\(triple.2)"),
                    ]
                },
                startOffset: Double(k) * durationYears,
                durationYears: durationYears,
                level: depth,
                sourceStart: String(format: "%04d-%02d-%02d %.6fh", g.year, g.month, g.day, g.hours)
            ))
        }

        func recurse(_ lvl: Int, _ parent: (Int, Int, Int), _ path: [(Int, Int, Int)], _ kSoFar: Int) {
            if lvl == 1 {
                let w = weight(1)
                for i1 in 0..<12 {
                    let triple1 = roll(parent, i1)
                    let k1 = kSoFar + i1 * w
                    if depth == 1 {
                        emit([triple1], k1)
                    } else {
                        recurse(2, triple1, [triple1], k1)
                    }
                }
                return
            }

            let seedList = seeds(for: parent, antardhasaFromLord: antardhasaFromLordOfDasaSign)
            let w = weight(lvl)
            for i in 0..<12 {
                let tripleI = seedList[i]
                let kI = kSoFar + i * w
                let newPath = path + [tripleI]
                if lvl == depth {
                    emit(newPath, kI)
                } else {
                    recurse(lvl + 1, tripleI, newPath, kI)
                }
            }
        }

        for c in 0..<cycles {
            recurse(1, baseTriple, [], c * pow12Depth)
        }
        return results
    }
}

extension SudarsanaChakraDasa {
    func timelineEntries() throws -> [any DasaTimelineEntry] {
        let horoscope = h
        let options = dasaOptions
        let yearDurationDays = options.yearDuration == .jhoraDefault
            ? SudarsanaChakraDasa.tropicalYear
            : DasaYearDuration.days(
                for: options.yearDuration,
                at: horoscope.moment,
                context: horoscope.ctx,
                savanaMethod: options.savanaYearMethod
            )
        let jdAtDob = LocalJulianDay.fromGregorian(
            year: horoscope.moment.year,
            month: horoscope.moment.month,
            day: horoscope.moment.day,
            hours: horoscope.moment.doubleValue
        )
        let jd0 = JHoraSolarAndRetrograde.nextSolarDate(
            jdAtBirth: jdAtDob,
            place: horoscope.moment.place,
            context: horoscope.ctx,
            years: options.sudarsanaChakra.yearsFromDob,
            useSidereal: false
        )
        return try timeline(
            depth: options.depth.rawValue,
            antardhasaFromLordOfDasaSign: options.sudarsanaChakra.antardhasaFromLordOfDasaSign,
            dasaCycles: options.sudarsanaChakra.dasaCycles,
            jd0: jd0,
            yearDurationDays: yearDurationDays,
            maxRows: nil
        )
    }
}

extension SudarsanaChakraDasa: DasaDefinitionProvider {
    static var definitions: [any DasaDefinition] {
        [
            SpecialDasaDefinition(
                id: .sudarsanaChakra,
                domain: .special,
                entrypoint: .getDhasaBhukthi,
                multiCycleCount: 9,
                resultShape: .tupleLord
            ),
        ]
    }
}
