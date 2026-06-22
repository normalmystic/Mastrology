
import Foundation

struct ChakraDasa: RasiDasaTimelineSource {
    let h: Horoscope

    init(_ horoscope: Horoscope) { self.h = horoscope }

    func rasiPeriods() throws -> [RasiDasaPeriod] {

        let horoscope = h

        let options = dasaOptions
        let jdAtDob = LocalJulianDay.fromGregorian(
            year: horoscope.moment.year,
            month: horoscope.moment.month,
            day: horoscope.moment.day,
            hours: horoscope.moment.doubleValue
        )
        let jdYears = JHoraSolarAndRetrograde.nextSolarDate(
            jdAtBirth: jdAtDob,
            place: horoscope.moment.place,
            context: horoscope.ctx,
            years: options.years,
            months: options.months,
            sixtyHours: options.sixtyHours
        )
        let isBirthAnchor = options.years == 1 && options.months == 1 && options.sixtyHours == 1
        let solarMoment = isBirthAnchor
            ? horoscope.moment
            : horoscope.ctx.siderealEphemeris.momentFromJulianDay(jdYears, at: horoscope.moment.place)

        var solarHoroscope = VedicCalc().generate(for: solarMoment)
        solarHoroscope.ctx = horoscope.ctx
        let chart = try RasiDasaChart(
            horoscope: solarHoroscope,
            chart: options.divisionalChart
        )

        let asc = chart.ascendantHouse
        let lagnaLord = chart.houseOwnerIndex(of: asc)
        let lagnaLordHouse = chart.house(ofPlanet: lagnaLord) ?? asc
        let seed = Self.seed(moment: solarMoment, context: horoscope.ctx, lagnaHouse: asc, lagnaLordHouse: lagnaLordHouse)
        let baseOffset = (jdYears - jdAtDob) / DasaYearDuration.meanSiderealYear
        let segments = (0..<12).map { (sign: (seed + $0) % 12, years: 10.0) }

        return Self.periods(
            topSegments: segments,
            baseOffset: baseOffset,
            depth: options.depth.rawValue
        )
    }

    private static func seed(moment: Moment, context: any Context, lagnaHouse: Int, lagnaLordHouse: Int) -> Int {
        let sunTime = SunTime(moment: moment, context: context)
        let previousSunset = SunTime(moment: moment.addDays(-1), context: context).sunset
        let todaySunset = sunTime.sunset
        let todaySunrise = sunTime.sunrise
        let tomorrowSunrise = 24.0 + sunTime.nextSunrise
        let birthTime = moment.doubleValue

        let nf1 = abs(todaySunrise - previousSunset) / 6.0
        let nf2 = abs(tomorrowSunrise - todaySunset) / 6.0
        let dawnStart = todaySunrise - nf1
        let dawnEnd = todaySunrise + nf1
        let dayStart = dawnEnd
        let dayEnd = todaySunset - nf1
        let duskStart = dayEnd
        let duskEnd = todaySunset + nf2
        let ydayNightStart = -(previousSunset + nf1)
        let ydayNightEnd = todaySunrise - nf1
        let tonightStart = todaySunset + nf2
        let tonightEnd = tomorrowSunrise - nf2

        if birthTime > dawnStart && birthTime < dawnEnd { return (lagnaHouse + 1) % 12 }
        if birthTime > duskStart && birthTime < duskEnd { return (lagnaHouse + 1) % 12 }
        if birthTime > dayStart && birthTime < dayEnd { return lagnaLordHouse }
        if birthTime > ydayNightStart && birthTime < ydayNightEnd { return lagnaHouse }
        if birthTime > tonightStart && birthTime < tonightEnd { return lagnaHouse }
        return lagnaHouse
    }

    private static func periods(
        topSegments: [(sign: Int, years: Double)],
        baseOffset: Double,
        depth: Int
    ) -> [RasiDasaPeriod] {
        let normalizedDepth = max(1, min(6, depth))
        var rows: [RasiDasaPeriod] = []

        func expand(stack: [Int], start: Double, years: Double, level: Int) -> Double {
            if level >= normalizedDepth {
                rows.append(RasiDasaPeriod(
                    lords: stack.map { ZodiacSign.Name(rawValue: $0 + 1) ?? .Unknown },
                    startOffset: start,
                    durationYears: years
                ))
                return start + years
            }

            let parent = stack.last ?? 0
            var cursor = start
            for index in 0..<12 {
                let child = (parent + index) % 12
                cursor = expand(stack: stack + [child], start: cursor, years: years / 12.0, level: level + 1)
            }
            return cursor
        }

        var offset = baseOffset
        for segment in topSegments {
            offset = expand(stack: [segment.sign], start: offset, years: segment.years, level: 1)
        }
        return rows
    }
}

extension ChakraDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [RasiDasaDefinition(id: .chakra, entrypoint: .getDhasaAntardhasa)] } }
