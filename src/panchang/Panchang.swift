import Foundation

public struct Panchang {
    public let moment: Moment
    public let context: any Context
    public let sunTime: SunTime
    public let day: PanchangDinaDivisions
    public let tamilCalendar: TamilCalendar
    public let nakshatraGadiya: NakshatraGadiya
    public let sun: Degree
    public let moon: Degree

    public init(moment: Moment, context: any Context) {
        let sunTime = SunTime(moment: moment, context: context)
        let sun = Degree(pos: context.siderealEphemeris.position(for: .sun, at: moment))
        let moon = Degree(pos: context.siderealEphemeris.position(for: .moon, at: moment))
        self.moment = moment
        self.context = context
        self.sunTime = sunTime
        self.day = PanchangDinaDivisions(suntime: sunTime, sunTimings: context.calcOptions.SunTimings)
        self.tamilCalendar = TamilCalendar(moment: moment, context: context)
        self.nakshatraGadiya = NakshatraGadiya(moment: moment, moon: moon, context: context)
        self.sun = sun
        self.moon = moon
    }

    public func trikalam() -> [PanchangWindowKind: PanchangTimeWindow] {
        Kaalam(divisions: day).trikalam()
    }

    public func durmuhurta() -> [PanchangTimeWindow] {
        DurMuhurta(day: day).windows()
    }

    public func abhijitMuhurta() -> PanchangTimeWindow {
        let slots = localHourSlots(dayParts: Self.muhurtasPerHalfDay)
        let period = slots.daySlots[Muhurta.abhijit.rawValue]
        return PanchangTimeWindow(kind: .abhijit, start: period.start, end: period.end)
    }

    public func brahmaMuhurta() -> PanchangTimeWindow {
        let slots = localHourSlots(dayParts: Self.muhurtasPerHalfDay)
        let sunrise = slots.daySlots.first?.start ?? sunTime.sunriseMoment
        let nightMuhurtaSeconds = slots.nightSlots.first.map { $0.end.timeIntervalSince($0.start) } ?? 0
        return PanchangTimeWindow(
            kind: .brahma,
            start: sunrise.removeSeconds(2.0 * nightMuhurtaSeconds),
            end: sunrise.removeSeconds(nightMuhurtaSeconds)
        )
    }

    public func godhuliMuhurta() -> PanchangTimeWindow {
        let slots = localHourSlots(dayParts: Self.muhurtasPerHalfDay)
        let dayMuhurtaSeconds = slots.daySlots.first.map { $0.end.timeIntervalSince($0.start) } ?? 0
        let nightMuhurtaSeconds = slots.nightSlots.first.map { $0.end.timeIntervalSince($0.start) } ?? 0
        let sunset = slots.daySlots.last?.end ?? sunTime.sunsetMoment
        return PanchangTimeWindow(
            kind: .godhuli,
            start: sunset.removeSeconds(dayMuhurtaSeconds / 4.0),
            end: sunset.addSeconds(nightMuhurtaSeconds / 4.0)
        )
    }

    public func sandhyaPeriods() -> [PanchangTimeWindow] {
        let slots = localHourSlots(dayParts: Self.ghatisPerHalfDay)
        let ghatiSeconds = slots.daySlots.first.map { $0.end.timeIntervalSince($0.start) } ?? 0
        let sunrise = slots.daySlots.first?.start ?? sunTime.sunriseMoment
        let noon = slots.daySlots[Self.ghatisPerHalfDay / 2].end
        let sunset = slots.daySlots.last?.end ?? sunTime.sunsetMoment
        return [
            PanchangTimeWindow(
                kind: .pratahSandhya,
                start: sunrise.removeSeconds(2.0 * ghatiSeconds),
                end: sunrise.addSeconds(ghatiSeconds)
            ),
            PanchangTimeWindow(
                kind: .madhyahnaSandhya,
                start: noon.removeSeconds(1.5 * ghatiSeconds),
                end: noon.addSeconds(1.5 * ghatiSeconds)
            ),
            PanchangTimeWindow(
                kind: .sayamSandhya,
                start: sunset.removeSeconds(ghatiSeconds),
                end: sunset.addSeconds(2.0 * ghatiSeconds)
            ),
        ]
    }

    public func fifteenMuhurtas() -> [PanchangTimeWindow] {
        localHourSlots(dayParts: Self.muhurtasPerHalfDay).daySlots.periods.enumerated().map { index, period in
            PanchangTimeWindow(kind: .muhurta, start: period.start, end: period.end, index: index + 1)
        }
    }

    public func choghadiya() -> [PanchangTimeWindow] {
        let weekday = sunTime.wday.panchangIndex
        let slots = localHourSlots(dayParts: Self.choghadiyaPartsPerHalfDay)
        let day = slots.daySlots.periods.enumerated().map { index, period in
            PanchangTimeWindow(
                kind: .choghadiya,
                start: period.start,
                end: period.end,
                index: index + 1,
                choghadiya: ChoghadiyaType(rawValue: Self.choghadiyaDay[weekday][index])
            )
        }
        let night = slots.nightSlots.periods.enumerated().map { index, period in
            PanchangTimeWindow(
                kind: .choghadiya,
                start: period.start,
                end: period.end,
                index: index + 9,
                choghadiya: ChoghadiyaType(rawValue: Self.choghadiyaNight[weekday][index])
            )
        }
        return day + night
    }

    public func solarLunarDate() -> PanchangSolarLunarDate? {
        tamilCalendar.solarLunarDate()
    }

    public func nextSankranti() -> PanchangSankranti {
        tamilCalendar.nextSankranti()
    }

    public func chandrabalam(from natalMoonSign: Int) -> Bool? {
        [1, 3, 6, 7, 10, 11].contains(Self.countRasis(natalMoonSign, moon.toZodiacSignNumber()))
    }

    public func tharabalam(from birthStar: Nakshatra27.Name) -> Bool? {
        let currentStar = PanchangNakshatra(moon: moon).number
        return [2, 4, 6, 8, 0].contains(Self.countStars(birthStar.rawValue, currentStar) % 9)
    }

    public func panchakaRahitha(lagnaSign: Int) -> Bool? {
        let tithi = Tithi(sun: sun, moon: moon).number
        let nakshatra = PanchangNakshatra(moon: moon).number
        let remainder = (sunTime.wday.panchangIndex + tithi + nakshatra + max(1, min(12, lagnaSign))) % 9
        return ![1, 2, 4, 6, 8].contains(remainder)
    }

    public func amritaGadiya() -> PanchangTimeWindow? {
        nakshatraGadiya.amritaGadiya()
    }

    public func varjyam() -> [PanchangTimeWindow] {
        nakshatraGadiya.varjyam()
    }

 /// JHora `utils.panchanga_date_diff` — sidereal-year months/days, date-only endpoints.
    public static func panchangaDateDiff(from start: Moment, to end: Moment, ephemeris: Ephemeris) -> (year: Int, month: Int, day: Int) {
        let from = start.dateOnly
        let till = end.dateOnly
        var daysDiff = ephemeris.julianDayUT(till) - ephemeris.julianDayUT(from)
        let yearsDiff = Int(daysDiff / AstroConstants.meanSiderealYear)
        daysDiff = daysDiff.truncatingRemainder(dividingBy: AstroConstants.meanSiderealYear)
        let monthsDiff = Int(daysDiff / (AstroConstants.meanSiderealYear / 12.0))
        daysDiff = daysDiff.truncatingRemainder(dividingBy: AstroConstants.meanSiderealYear / 12.0)
        return (yearsDiff, monthsDiff, Int(daysDiff.rounded()))
    }

    private func localHourSlots(dayParts: Int) -> WholeDaySlots {
        day.getPeriodsForWholeDay(dayParts: dayParts, type: .SunrisetLocalHour)
    }

    private func window(_ kind: PanchangWindowKind, startUT: Double, endUT: Double, index: Int? = nil, choghadiya: ChoghadiyaType? = nil) -> PanchangTimeWindow {
        PanchangTimeWindow(
            kind: kind,
            start: context.siderealEphemeris.momentFromJulianDay(startUT, at: moment.place),
            end: context.siderealEphemeris.momentFromJulianDay(endUT, at: moment.place),
            index: index,
            choghadiya: choghadiya
        )
    }

    private static func countStars(_ from: Int, _ to: Int) -> Int {
        ((to - from + 27) % 27) + 1
    }

    private static func countRasis(_ from: Int, _ to: Int) -> Int {
        ((to - from + 12) % 12) + 1
    }

    private static let muhurtasPerHalfDay = Muhurta.allCases.count / 2
    private static let ghatisPerHalfDay = 30
    private static let choghadiyaPartsPerHalfDay = 8

    private static let choghadiyaDay = [
        [0, 1, 2, 3, 4, 5, 6, 0],
        [3, 4, 5, 6, 0, 1, 2, 3],
        [6, 0, 1, 2, 3, 4, 5, 6],
        [2, 3, 4, 5, 6, 0, 1, 2],
        [5, 6, 0, 1, 2, 3, 4, 5],
        [1, 2, 3, 4, 5, 6, 0, 1],
        [4, 5, 6, 0, 1, 2, 3, 4],
    ]

    private static let choghadiyaNight = [
        [5, 3, 1, 6, 4, 2, 0, 5],
        [1, 6, 4, 2, 0, 5, 3, 1],
        [4, 2, 0, 5, 3, 1, 6, 4],
        [0, 5, 3, 1, 6, 4, 2, 0],
        [3, 1, 6, 4, 2, 0, 5, 3],
        [6, 4, 2, 0, 5, 3, 1, 6],
        [2, 0, 5, 3, 1, 6, 4, 2],
    ]

}
