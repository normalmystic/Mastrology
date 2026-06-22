import Foundation

/// Solar-return / next-solar-date primitive.
///
/// This is the transit-layer home for JHora-style `next_solar_date`: starting
/// from a natal Sun longitude, move by a fractional solar year and refine the
/// instant when the Sun reaches that target longitude again.
public enum SolarReturnTransit {
    public static func nextSolarDate(
        jdAtBirth: Double,
        place: Place,
        context: any Context,
        years: Int = 1,
        months: Int = 1,
        sixtyHours: Int = 1,
        sookshma: Int = 1,
        prana: Int = 1,
        dehantar: Int = 1,
        useSidereal: Bool = false
    ) -> Double {
        if years == 1, months == 1, sixtyHours == 1, sookshma == 1, prana == 1, dehantar == 1 {
            return jdAtBirth
        }

        let fraction = Double(years - 1)
            + Double(months - 1) / 12.0
            + Double(sixtyHours - 1) / 144.0
            + Double(sookshma - 1) / 1_728.0
            + Double(prana - 1) / 20_736.0
            + Double(dehantar - 1) / 248_832.0

        let ephemeris = useSidereal ? context.siderealEphemeris : context.tropicalEphemeris
        let natalSun = solarLongitude(at: jdAtBirth, ephemeris: ephemeris, place: place)
        let target = Degree(natalSun.value + 360.0 * fraction)
        let yearLength = useSidereal
            ? AstroConstants.meanSiderealYear
            : meanTropicalYear
        let guess = jdAtBirth + yearLength * fraction

        return refineSolarLongitudeCrossing(
            near: guess,
            target: target,
            ephemeris: ephemeris,
            place: place
        ) ?? guess
    }

    public static func nextSolarDate(
        birth: Moment,
        context: any Context,
        years: Int = 1,
        months: Int = 1,
        sixtyHours: Int = 1,
        sookshma: Int = 1,
        prana: Int = 1,
        dehantar: Int = 1,
        useSidereal: Bool = false
    ) -> Moment {
        let ephemeris = context.siderealEphemeris
        let jd = ephemeris.julianDayUT(birth)
        let found = nextSolarDate(
            jdAtBirth: jd,
            place: birth.place,
            context: context,
            years: years,
            months: months,
            sixtyHours: sixtyHours,
            sookshma: sookshma,
            prana: prana,
            dehantar: dehantar,
            useSidereal: useSidereal
        )
        return ephemeris.momentFromJulianDay(found, at: birth.place)
    }

    private static func refineSolarLongitudeCrossing(
        near guess: Double,
        target: Degree,
        ephemeris: any Ephemeris,
        place: Place
    ) -> Double? {
        let start = floor(guess) - 3.0
        var previous = solarLongitude(at: start, ephemeris: ephemeris, place: place)
        for offset in 1...10 {
            let end = start + Double(offset)
            let current = solarLongitude(at: end, ephemeris: ephemeris, place: place)
            if crossed(previous: previous, current: current, target: target) {
                return refine(start: end - 1.0, end: end, target: target, ephemeris: ephemeris, place: place)
            }
            previous = current
        }
        return nil
    }

    private static func refine(
        start: Double,
        end: Double,
        target: Degree,
        ephemeris: any Ephemeris,
        place: Place
    ) -> Double {
        if abs(end - start) < JulianDayDuration.oneSecond { return end }
        let middle = (start + end) / 2.0
        let startLongitude = solarLongitude(at: start, ephemeris: ephemeris, place: place)
        let middleLongitude = solarLongitude(at: middle, ephemeris: ephemeris, place: place)
        return crossed(previous: startLongitude, current: middleLongitude, target: target)
            ? refine(start: start, end: middle, target: target, ephemeris: ephemeris, place: place)
            : refine(start: middle, end: end, target: target, ephemeris: ephemeris, place: place)
    }

    private static func crossed(previous: Degree, current: Degree, target: Degree) -> Bool {
        let previousDelta = positiveArc(from: previous.value, to: target.value)
        let currentDelta = positiveArc(from: current.value, to: target.value)
        return current.value < previous.value || currentDelta > previousDelta
    }

    private static func solarLongitude(at jd: Double, ephemeris: any Ephemeris, place: Place) -> Degree {
        let moment = ephemeris.momentFromJulianDay(jd, at: place)
        return Degree(pos: ephemeris.position(for: .sun, at: moment))
    }

    private static func positiveArc(from start: Double, to end: Double) -> Double {
        FixNumber.withinRange_ExcludeUpper(end - start, lower: 0.0, upper: 360.0)
    }

    private static let meanTropicalYear = 365.242190
}
