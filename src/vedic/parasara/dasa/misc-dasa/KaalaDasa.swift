
import Foundation

struct KaalaDasa: GrahaDasaTimelineSource {
    let h: Horoscope

    init(_ horoscope: Horoscope) { self.h = horoscope }

    func grahaPeriods() throws -> [GrahaDasaPeriod] {

        let horoscope = h

        let options = dasaOptions
        let ephemeris = horoscope.ctx.siderealEphemeris
        let place = horoscope.moment.place
        let jdAtDob = ephemeris.julianDayUT(horoscope.moment)
        let jdYears = JHoraSolarAndRetrograde.nextSolarDate(
            jdAtBirth: jdAtDob,
            place: place,
            context: horoscope.ctx,
            years: options.years,
            months: options.months,
            sixtyHours: options.sixtyHours
        )

        let adapterYearDays = DasaYearDuration.days(
            for: options.yearDuration,
            at: horoscope.moment,
            context: horoscope.ctx,
            savanaMethod: options.savanaYearMethod
        )
        let model = Self.progression(at: jdYears, place: place, ephemeris: ephemeris)
        let baseOffset = (jdYears - jdAtDob) / adapterYearDays
        let offsetScale = 1.0
        let depth = max(1, min(6, options.depth.rawValue))
        let firstCycle = (0..<9).map { Double($0 + 1) * model.firstCycleYears / 45.0 }
        let secondCycle = (0..<9).map { Double($0 + 1) * model.secondCycleYears / 45.0 }
        let allMaha = firstCycle + secondCycle

        var rows: [GrahaDasaPeriod] = []
        var cursor = 0.0

        func rounded(_ value: Double) -> Double {
            guard options.roundDuration else { return value }
            let scale = pow(10.0, Double(depth + 1))
            return (value * scale).rounded() / scale
        }

        func children(of years: Double) -> [(lord: Int, years: Double)] {
            let phaseA = model.fraction * years
            let phaseB = (1.0 - model.fraction) * years
            return (0..<9).map { ($0, phaseA * Double($0 + 1) / 45.0) }
                + (0..<9).map { ($0, phaseB * Double($0 + 1) / 45.0) }
        }

        func expand(level: Int, start: Double, years: Double, stack: [GrahaId]) {
            var childCursor = start
            for child in children(of: years) where child.years > 0 {
                let nextStack = stack + [DasaLordValue.graha(fromIndex: child.lord) ?? .unknown]
                if level >= depth {
                    rows.append(GrahaDasaPeriod(
                        lords: nextStack,
                        startOffset: baseOffset + childCursor * offsetScale,
                        durationYears: rounded(child.years)
                    ))
                } else {
                    expand(level: level + 1, start: childCursor, years: child.years, stack: nextStack)
                }
                childCursor += child.years
            }
        }

        for (index, years) in allMaha.enumerated() where years > 0 {
            let lord = index % 9
            if depth == 1 {
                rows.append(GrahaDasaPeriod(
                    lords: [DasaLordValue.graha(fromIndex: lord) ?? .unknown],
                    startOffset: baseOffset + cursor * offsetScale,
                    durationYears: rounded(years)
                ))
            } else {
                expand(level: 2, start: cursor, years: years, stack: [DasaLordValue.graha(fromIndex: lord) ?? .unknown])
            }
            cursor += years
        }

        return rows
    }

    private static func progression(
        at jd: Double,
        place: Place,
        ephemeris: any Ephemeris
    ) -> (fraction: Double, firstCycleYears: Double, secondCycleYears: Double) {
        let moment = ephemeris.momentFromJulianDay(jd, at: place)
        let timezoneHours = Double(place.timezone.secondsFromGMT(for: moment.date)) / 3_600.0
        let localJD = jd + timezoneHours / 24.0

        let sunTime = jhoraSunTimings(at: moment)
        let previousSunset = jhoraSunTimings(at: moment.addDays(-1)).sunset_localtime
        let todaySunset = sunTime.sunset_localtime
        let todaySunrise = sunTime.sunrise_localtime
        let tomorrowSunrise = 24.0 + sunTime.next_sunrise_localtime
        let birthTime = LocalJulianDay.toGregorian(localJD).hours

        let nightFactor1 = abs(todaySunrise - previousSunset) / 6.0
        let nightFactor2 = abs(tomorrowSunrise - todaySunset) / 6.0

        let dawnStart = todaySunrise - nightFactor1
        let dawnEnd = todaySunrise + nightFactor1
        let dayStart = dawnEnd
        let dayEnd = todaySunset - nightFactor1
        let duskStart = dayEnd
        let duskEnd = todaySunset + nightFactor2
        let yesterdayNightStart = -(previousSunset + nightFactor1)
        let yesterdayNightEnd = todaySunrise - nightFactor1
        let tonightStart = todaySunset + nightFactor2
        let tonightEnd = tomorrowSunrise - nightFactor2

        let fraction: Double
        if birthTime > dawnStart && birthTime < dawnEnd {
            fraction = (birthTime - dawnStart) / (dawnEnd - dawnStart)
        } else if birthTime > duskStart && birthTime < duskEnd {
            fraction = (birthTime - duskStart) / (duskEnd - duskStart)
        } else if birthTime > dayStart && birthTime < dayEnd {
            fraction = (birthTime - dayStart) / (dayEnd - dayStart)
        } else if birthTime > yesterdayNightStart && birthTime < yesterdayNightEnd {
            fraction = (birthTime - yesterdayNightStart) / (yesterdayNightEnd - yesterdayNightStart)
        } else if birthTime > tonightStart && birthTime < tonightEnd {
            fraction = (birthTime - tonightStart) / (tonightEnd - tonightStart)
        } else {
            fraction = 0.0
        }

        let clamped = max(0.0, min(1.0, fraction))
        let first = 120.0 * clamped
        return (fraction: clamped, firstCycleYears: first, secondCycleYears: 120.0 - first)
    }

    private static func jhoraSunTimings(at moment: Moment) -> DayTimings {
        var options = EphemerisOptions()
        options.ayanamshaType = .lahiri
        return JagannathaHora_Compatible_SwissEphemeris(config: options).getDayTimings(at: moment)
    }
}

extension KaalaDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [GrahaDasaDefinition(id: .kaala, entrypoint: .getDhasaAntardhasa)] } }
