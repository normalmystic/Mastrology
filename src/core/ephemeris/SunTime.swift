
/// Sunrise/sunset and local-mean-time facts for a day.
public struct SunTime {
    public let when: Moment
    public let ephemeris: any Ephemeris

    public let sunrise: Double
    public let sunset: Double
    public let nextSunrise: Double
    public let nextSunset: Double
    public let dayLength: Double
    public let nightLength: Double
    public let wday: Weekday

    public let lmtOffset: Double
    public let lmtSunrise: Double
    public let lmtSunset: Double
    public let lmtWday: Weekday

    public let sunriseMoment: Moment
    public let sunsetMoment: Moment
    public let nextSunriseMoment: Moment

    /// Sunrise local time truncated to integer seconds, matching JHora's
    /// displayed sunrise and istaGhati computation.
    public var sunriseTruncated: Double {
        Double(Int(sunrise * 3600)) / 3600.0
    }

    /// Sunrise Moment truncated to integer seconds, for use with
    /// `Moment.timeIntervalSince(_:)`.
    public var sunriseTruncatedMoment: Moment {
        Moment.atLocalHour(sunriseTruncated, on: when)
    }

    public init(moment: Moment, context: any Context) {
        self.init(moment: moment, ephemeris: context.siderealEphemeris)
    }

    public init(moment: Moment, ephemeris: any Ephemeris) {
        let lmtOffset = ephemeris.getLocalMeanTimeOffset(at: moment)
        let lmtSunrise = 6.0 + lmtOffset * 24.0
        let lmtSunset = 18.0 + lmtOffset * 24.0

        let timings = ephemeris.getDayTimings(at: moment)

        self.when = moment
        self.ephemeris = ephemeris
        self.lmtOffset = lmtOffset
        self.lmtSunrise = lmtSunrise
        self.lmtSunset = lmtSunset

        self.sunriseMoment = timings.SunriseMoment
        self.sunsetMoment = timings.SunsetMoment
        self.nextSunriseMoment = timings.NextSunriseMoment
        self.sunrise = timings.sunrise_localtime
        self.sunset = timings.sunset_localtime
        self.nextSunrise = timings.next_sunrise_localtime
        self.nextSunset = timings.next_sunset_localtime
        self.dayLength = timings.DayLength
        self.nightLength = timings.NightLength

        var weekdayNoon = moment.getNoonMoment()
        if moment.doubleValue < sunrise {
            weekdayNoon = weekdayNoon.addDays(-1)
        }
        let wday = ephemeris.weekday(forJulianDay: ephemeris.julianDayUT(weekdayNoon))

        var lmtWeekdayNoon = moment.getNoonMoment()
        if moment.doubleValue < lmtSunrise {
            lmtWeekdayNoon = lmtWeekdayNoon.addDays(-1)
        }
        let lmtWday = ephemeris.weekday(forJulianDay: ephemeris.julianDayUT(lmtWeekdayNoon))
        
        self.wday = wday
        self.lmtWday = lmtWday
    }

    public func hoursAfterSunRiseOrSunSet() -> Double {
        isDayTime() ? hoursAfterSunrise() : hoursAfterSunset()
    }

    public func isDayTime() -> Bool {
        when.doubleValue >= sunrise && when.doubleValue < sunset
    }

    public func isDayTimeLmt() -> Bool {
        when.doubleValue >= lmtSunrise && when.doubleValue < lmtSunset
    }

    public func lengthOfDay() -> Double {
        nextSunrise + 24.0 - sunrise
    }

    public func hoursAfterSunrise() -> Double {
        var ret = when.doubleValue - sunrise
        if ret < 0 { ret += 24.0 }
        return ret
    }

    public func hoursAfterSunset() -> Double {
        var ret = when.doubleValue - sunset
        if ret < 0 { ret += 24.0 }
        return ret
    }
}
