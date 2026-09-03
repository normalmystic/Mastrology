/// Shared slot generation for panchang day divisions such as horai and kaalam.
public struct PanchangDinaDivisions {
    public typealias DivisionType = CalculationOptions.EVedicDayDivisionType

    public let suntime: SunTime
    public let sunTimings: CalculationOptions.SunTimingsCalcOptions

    public var when: Moment { suntime.when }

    public init(suntime: SunTime, sunTimings: CalculationOptions.SunTimingsCalcOptions = .init()) {
        self.suntime = suntime
        self.sunTimings = sunTimings
    }

    public init(moment: Moment, context: any Context) {
        self.init(suntime: SunTime(moment: moment, context: context), sunTimings: context.calcOptions.SunTimings)
    }

    public func getPeriodsForWholeDay(dayParts: Int, type: DivisionType) -> WholeDaySlots {
        var slots = WholeDaySlots()
        let moments: [Moment]

        switch type {
        case .Sunriset:
            moments = sunrisetSlotStartMoments(dayParts: dayParts)
        case .SunrisetEqual:
            moments = equalDaySlotStartMoments(dayParts: dayParts)
        case .SunrisetLocalHour:
            moments = sunrisetLocalHourSlotStartMoments(dayParts: dayParts)
        case .localMeanTime:
            moments = lmtDaySlotStartMoments(dayParts: dayParts)
        }

        for i in 0..<dayParts {
            slots.daySlots.add(DayPeriod(start: moments[i], end: moments[i + 1]))
        }

        for i in dayParts..<(dayParts * 2) {
            slots.nightSlots.add(DayPeriod(start: moments[i], end: moments[i + 1]))
        }

        return slots
    }

    public func sunrisetSlotStartMoments(dayParts: Int) -> [Moment] {
        var ret = Array(repeating: when, count: dayParts * 2 + 1)
        let ephemeris = suntime.ephemeris

        let srUT = ephemeris.julianDayUT(when) - (suntime.hoursAfterSunrise() / 24.0)
        let ssUT = srUT - (suntime.sunrise / 24.0) + (suntime.sunset / 24.0)
        let srNextUT = srUT - (suntime.sunrise / 24.0) + (suntime.nextSunrise / 24.0) + 1.0

        let daySpan = (ssUT - srUT) / Double(dayParts)
        let nightSpan = (srNextUT - ssUT) / Double(dayParts)

        for i in 0..<dayParts {
            ret[i] = ephemeris.momentFromJulianDay(srUT + daySpan * Double(i), at: when.place)
        }

        for i in 0...dayParts {
            ret[i + dayParts] = ephemeris.momentFromJulianDay(ssUT + (nightSpan * Double(i)), at: when.place)
        }

        return ret
    }

    public func equalDaySlotStartMoments(dayParts: Int) -> [Moment] {
        var ret = Array(repeating: when, count: dayParts * 2 + 1)
        let ephemeris = suntime.ephemeris

        let srUT = ephemeris.julianDayUT(when) - (suntime.hoursAfterSunrise() / 24.0)
        let srNextUT = srUT - (suntime.sunrise / 24.0) + (suntime.nextSunrise / 24.0) + 1.0
        let span = (srNextUT - srUT) / Double(dayParts * 2)

        for i in 0...(dayParts * 2) {
            ret[i] = ephemeris.momentFromJulianDay(srUT + (span * Double(i)), at: when.place)
        }

        return ret
    }

    public func sunrisetLocalHourSlotStartMoments(dayParts: Int) -> [Moment] {
        var ret = Array(repeating: when, count: dayParts * 2 + 1)
        let daySpan = suntime.dayLength / Double(dayParts)
        let nightSpan = suntime.nightLength / Double(dayParts)

        for i in 0..<dayParts {
            ret[i] = Moment.atLocalHour(suntime.sunrise + daySpan * Double(i), on: when)
        }

        for i in 0...dayParts {
            ret[i + dayParts] = Moment.atLocalHour(suntime.sunset + nightSpan * Double(i), on: when)
        }

        return ret
    }

    public func lmtDaySlotStartMoments(dayParts: Int) -> [Moment] {
        var ret = Array(repeating: when, count: dayParts * 2 + 1)
        let ephemeris = suntime.ephemeris

        var srLmtUT = ephemeris.julianDayUT(when) - (suntime.hoursAfterSunrise() / 24.0) - (suntime.sunrise / 24.0) + (6.0 / 24.0)
        var srLmtNextUT = srLmtUT + 1.0

        srLmtUT += suntime.lmtOffset
        srLmtNextUT += suntime.lmtOffset

        if srLmtUT > ephemeris.julianDayUT(when) {
            srLmtUT -= 1.0
            srLmtNextUT -= 1.0
        }

        let span = (srLmtNextUT - srLmtUT) / Double(dayParts * 2)
        for i in 0...(dayParts * 2) {
            ret[i] = ephemeris.momentFromJulianDay(srLmtUT + (span * Double(i)), at: when.place)
        }

        return ret
    }

    public func findDayRuler() -> GrahaId {
        if sunTimings.KalaType == .localMeanTime {
            return Self.weekdayRuler(suntime.lmtWday)
        }
        return Self.weekdayRuler(suntime.wday)
    }

    public func findNightRuler() -> GrahaId {
        if sunTimings.KalaType == .localMeanTime {
            return Self.weekdayRulerAfterSunset(suntime.lmtWday)
        }
        return Self.weekdayRulerAfterSunset(suntime.wday)
    }

    public func isDayTime() -> Bool {
        if sunTimings.KalaType == .localMeanTime {
            return suntime.isDayTimeLmt()
        }
        return suntime.isDayTime()
    }

    public func getCuspsUt(dayParts: Int, type: DivisionType) -> [JulianDay] {
        switch type {
        case .Sunriset:
            return sunrisetCuspsUt(dayParts: dayParts)
        case .SunrisetEqual:
            return sunrisetEqualCuspsUt(dayParts: dayParts)
        case .SunrisetLocalHour:
            return sunrisetLocalHourCuspsUt(dayParts: dayParts)
        case .localMeanTime:
            return lmtCuspsUt(dayParts: dayParts)
        }
    }

    public func sunrisetCuspsUt(dayParts: Int) -> [JulianDay] {
        var ret = Array(repeating: JulianDay(0), count: dayParts * 2 + 1)
        let ephemeris = suntime.ephemeris

        let srUT = ephemeris.julianDayUT(when) - (suntime.hoursAfterSunrise() / 24.0)
        let ssUT = srUT - (suntime.sunrise / 24.0) + (suntime.sunset / 24.0)
        let srNextUT = srUT - (suntime.sunrise / 24.0) + (suntime.nextSunrise / 24.0) + 1.0
        let daySpan = (ssUT - srUT) / Double(dayParts)
        let nightSpan = (srNextUT - ssUT) / Double(dayParts)

        for i in 0..<dayParts {
            ret[i] = JulianDay(srUT + (daySpan * Double(i)))
        }
        for i in 0...dayParts {
            ret[i + dayParts] = JulianDay(ssUT + (nightSpan * Double(i)))
        }
        return ret
    }

    public func sunrisetEqualCuspsUt(dayParts: Int) -> [JulianDay] {
        var ret = Array(repeating: JulianDay(0), count: dayParts * 2 + 1)
        let ephemeris = suntime.ephemeris

        let srUT = ephemeris.julianDayUT(when) - (suntime.hoursAfterSunrise() / 24.0)
        let srNextUT = srUT - (suntime.sunrise / 24.0) + (suntime.nextSunrise / 24.0) + 1.0
        let span = (srNextUT - srUT) / Double(dayParts * 2)

        for i in 0...(dayParts * 2) {
            ret[i] = JulianDay(srUT + (span * Double(i)))
        }
        return ret
    }

    public func lmtCuspsUt(dayParts: Int) -> [JulianDay] {
        var ret = Array(repeating: JulianDay(0), count: dayParts * 2 + 1)
        let ephemeris = suntime.ephemeris

        var srLmtUT = ephemeris.julianDayUT(when) - (suntime.hoursAfterSunrise() / 24.0) - (suntime.sunrise / 24.0) + (6.0 / 24.0)
        var srLmtNextUT = srLmtUT + 1.0

        srLmtUT += suntime.lmtOffset
        srLmtNextUT += suntime.lmtOffset

        if srLmtUT > ephemeris.julianDayUT(when) {
            srLmtUT -= 1.0
            srLmtNextUT -= 1.0
        }

        let span = (srLmtNextUT - srLmtUT) / Double(dayParts * 2)
        for i in 0...(dayParts * 2) {
            ret[i] = JulianDay(srLmtUT + (span * Double(i)))
        }
        return ret
    }

    public func sunrisetLocalHourCuspsUt(dayParts: Int) -> [JulianDay] {
        let ephemeris = suntime.ephemeris
        return sunrisetLocalHourSlotStartMoments(dayParts: dayParts).map {
            JulianDay(ephemeris.julianDayUT($0))
        }
    }

    public static func weekdayRuler(_ weekday: Weekday) -> GrahaId {
        switch weekday {
        case .Sunday: return .sun
        case .Monday: return .moon
        case .Tuesday: return .mars
        case .Wednesday: return .mercury
        case .Thursday: return .jupiter
        case .Friday: return .venus
        case .Saturday: return .saturn
        }
    }

    public static func weekdayRulerAfterSunset(_ weekday: Weekday) -> GrahaId {
        switch weekday {
        case .Sunday: return .jupiter
        case .Monday: return .venus
        case .Tuesday: return .saturn
        case .Wednesday: return .sun
        case .Thursday: return .moon
        case .Friday: return .mars
        case .Saturday: return .mercury
        }
    }

    public static func planetIndex(_ graha: GrahaId) -> Int {
        switch graha {
        case .sun: return 0
        case .moon: return 1
        case .mars: return 2
        case .mercury: return 3
        case .jupiter: return 4
        case .venus: return 5
        case .saturn: return 6
        case .rahu: return 7
        case .kethu: return 8
        case .lagna: return 9
        case .uranus: return 10
        case .neptune: return 11
        case .pluto: return 12
        case .unknown: return 13
        }
    }

}
