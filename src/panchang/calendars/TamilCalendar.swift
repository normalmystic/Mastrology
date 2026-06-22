public struct TamilCalendar {
    public let moment: Moment
    public let context: any Context
    public let sun: Degree
    public let moon: Degree

    public init(moment: Moment, context: any Context) {
        self.moment = moment
        self.context = context
        let sun = Degree(pos: context.siderealEphemeris.position(for: .sun, at: moment))
        let moon = Degree(pos: context.siderealEphemeris.position(for: .moon, at: moment))
        self.sun = sun
        self.moon = moon
    }

    public func solarLunarDate() -> PanchangSolarLunarDate? {
        let tithi = Tithi(sun: sun, moon: moon)
        let solarMonth = sun.toZodiacSignNumber()
        let lunarMonth = FixNumber.withinRange(solarMonth + (tithi.isShuklaPaksha ? 1 : 0), lower: 1, upper: 12)
        return PanchangSolarLunarDate(
            solarMonth: solarMonth,
            lunarMonth: lunarMonth,
            tithi: tithi.number,
            isShuklaPaksha: tithi.isShuklaPaksha
        )
    }

    public func nextSankranti() -> PanchangSankranti {
        let jd = context.siderealEphemeris.julianDayUT(moment)
        var scrubber = SolarTimelineScrubber(searchStartUT: jd, solarMoverType: .solarMonth, context: context)
        let found = scrubber.next()
        let foundMoment = context.siderealEphemeris.momentFromJulianDay(found, at: moment.place)
        let month = sun.toZodiacSignNumber()
        return PanchangSankranti(moment: foundMoment, solarMonth: month)
    }

}
