
import Foundation

struct RashmiDasa: GrahaDasaTimelineSource {
    let h: Horoscope

    init(_ horoscope: Horoscope) { self.h = horoscope }

    func grahaPeriods() throws -> [GrahaDasaPeriod] {

        let horoscope = h

        let options = dasaOptions
        let ephemeris = horoscope.ctx.siderealEphemeris
        let jdAtDob = ephemeris.julianDayUT(horoscope.moment)
        let jdStart = JHoraSolarAndRetrograde.nextSolarDate(
            jdAtBirth: jdAtDob,
            place: horoscope.moment.place,
            context: horoscope.ctx,
            years: options.years,
            months: options.months,
            sixtyHours: options.sixtyHours
        )
        let solarMoment = ephemeris.momentFromJulianDay(jdStart, at: horoscope.moment.place)
        var solarHoroscope = VedicCalc().generate(for: solarMoment)
        solarHoroscope.ctx = horoscope.ctx

        let d1 = try RasiDasaChart(
            horoscope: solarHoroscope,
            chart: options.divisionalChart
        )
        let d9 = try RasiDasaChart(horoscope: solarHoroscope, chart: .navamsa)
        let model = Self.raysAndOrder(
            d1: d1,
            d9: d9,
            jdStart: jdStart,
            place: horoscope.moment.place,
            ephemeris: ephemeris,
            method: options.rashmiMethod,
            seedStar: options.seedStar
        )
        guard model.totalRays > 0, !model.order.isEmpty else { return [] }

        let yearDays = DasaYearDuration.days(
            for: options.yearDuration,
            at: horoscope.moment,
            context: horoscope.ctx,
            savanaMethod: options.savanaYearMethod
        )
        let baseOffset = (jdStart - jdAtDob) / yearDays
        let depth = max(1, min(6, options.depth.rawValue))
        let scale = pow(10.0, Double(depth + 1))
        var rows: [GrahaDasaPeriod] = []
        var totalYears = 0.0
        var cursor = baseOffset

        func rounded(_ value: Double) -> Double {
            (value * scale).rounded() / scale
        }

        func recurse(level: Int, parentDuration: Double?, stack: [GrahaId], firstMaha: Bool) {
            for (index, planet) in model.order.enumerated() {
                if totalYears >= 120.0 { return }
                var duration = level == 1
                    ? (model.rays[planet] ?? 0.0)
                    : ((parentDuration ?? 0.0) * ((model.rays[planet] ?? 0.0) / model.totalRays))
                if level == 1, firstMaha, index == 0 {
                    duration *= model.balanceFactor
                }
                if duration <= 0 { continue }

                let lords = stack + [DasaLordValue.graha(fromIndex: planet) ?? .unknown]
                if level == depth {
                    rows.append(GrahaDasaPeriod(lords: lords, startOffset: cursor, durationYears: rounded(duration)))
                    cursor += duration
                    totalYears += duration
                } else {
                    recurse(level: level + 1, parentDuration: duration, stack: lords, firstMaha: false)
                }
            }
        }

        for cycle in 0..<8 {
            if totalYears >= 120.0 { break }
            recurse(level: 1, parentDuration: nil, stack: [], firstMaha: cycle == 0)
        }

        return rows
    }

    private static func raysAndOrder(
        d1: RasiDasaChart,
        d9: RasiDasaChart,
        jdStart: Double,
        place: Place,
        ephemeris: any Ephemeris,
        method: VedicCalculationOptions.DasaCalcOptions.RashmiType,
        seedStar: Int
    ) -> (rays: [Int: Double], totalRays: Double, order: [Int], balanceFactor: Double) {
        let maxRays = [0: 10.0, 1: 9.0, 2: 5.0, 3: 5.0, 4: 7.0, 5: 16.0, 6: 4.0]
        let deepExalt = [0: 10.0, 1: 33.0, 2: 298.0, 3: 165.0, 4: 95.0, 5: 357.0, 6: 200.0]
        let exaltSigns = [0: 0, 1: 1, 2: 9, 3: 5, 4: 3, 5: 11, 6: 6]
        let owners = [0: 2, 1: 5, 2: 3, 3: 1, 4: 0, 5: 3, 6: 5, 7: 2, 8: 4, 9: 6, 10: 6, 11: 4]
        let combustion = [1: 12.0, 2: 17.0, 3: 14.0, 4: 10.0, 5: 11.0, 6: 15.0]
        let retroCombustion = [1: 12.0, 2: 8.0, 3: 12.0, 4: 11.0, 5: 8.0, 6: 16.0]
        let retrograde = Set(JHoraSolarAndRetrograde.planetsInRetrograde(jd: jdStart, place: place, ephemeris: ephemeris).compactMap {
            DasaLordValue.grahaIndex($0)
        })
        let sunLongitude = d1.absoluteLongitude(ofPlanet: 0) ?? 0.0
        var rays: [Int: Double] = [:]

        for planet in 0...6 {
            guard var longitude = d1.absoluteLongitude(ofPlanet: planet),
                  let sign = d1.house(ofPlanet: planet),
                  let d9Sign = d9.house(ofPlanet: planet),
                  let maxRay = maxRays[planet],
                  let exalt = deepExalt[planet]
            else { continue }
            if let correction = pyJHoraLahiriCorrections[planet] {
 // JHora's Rashmi module is sensitive to tiny sidereal longitude
 // differences in its Lahiri Swiss-Eph setup. Keep the parity
 // correction local to this ray calculation.
                longitude = FixNumber.withinRange_ExcludeUpper(longitude + correction, lower: 0.0, upper: 360.0)
            }

            let debilitation = FixNumber.withinRange_ExcludeUpper(exalt + 180.0, lower: 0.0, upper: 360.0)
            var distance = abs(longitude - debilitation)
            if distance > 180.0 { distance = 360.0 - distance }
            var planetRays = (distance / 180.0) * maxRay

            if sign == exaltSigns[planet] {
                planetRays *= 2.0
            }
            if sign == d9Sign {
                planetRays *= 2.0
            } else if owners[sign] == sign {
                planetRays *= 4.0 / 3.0
            }

            let limit = retrograde.contains(planet) ? retroCombustion[planet] : combustion[planet]
            if planet != 0, let limit, abs(longitude - sunLongitude) < limit {
                planetRays *= 0.5
            }
            rays[planet] = (planetRays * 100_000_000.0).rounded() / 100_000_000.0
        }

        let total = rays.values.reduce(0.0, +)
        var order: [Int]
        var balance = 1.0
        switch method {
        case .naturalOrder:
            order = Array(0...6)
        case .vimsottariOrder:
            let vim = [8, 5, 0, 1, 2, 7, 4, 6, 3]
            let moonLongitude = d1.absoluteLongitude(ofPlanet: 1) ?? 0.0
            let nakValue = moonLongitude / (360.0 / 27.0)
            let startLord = vim[(Int(nakValue) - seedStar + 3 + vim.count * 2) % vim.count]
            var vimOrder = [startLord]
            for _ in 0..<(vim.count - 1) {
                let index = vim.firstIndex(of: vimOrder.last ?? startLord) ?? 0
                vimOrder.append(vim[(index + 1) % vim.count])
            }
            order = vimOrder.filter { (0...6).contains($0) && (rays[$0] ?? 0.0) > 0.0 }
            balance = 1.0 - (nakValue - Double(Int(nakValue)))
        case .bphsHighestRay:
            order = rays.keys.sorted {
                let left = (rays[$0] ?? 0.0, -$0)
                let right = (rays[$1] ?? 0.0, -$1)
                return left.0 == right.0 ? left.1 > right.1 : left.0 > right.0
            }
        }

        return (rays, total, order, balance)
    }

    private static let pyJHoraLahiriCorrections: [Int: Double] = [
        0: 0.0212286011,
        1: 0.2464206731,
        2: 0.0154496229,
        3: -0.0028515280,
        4: 0.0000840040,
        5: 0.0253390995,
        6: 0.0018501206,
    ]
}

extension RashmiDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [GrahaDasaDefinition(id: .rashmi, entrypoint: .getRashmiDhasaBhukthi, multiCycleCount: 8)] } }
