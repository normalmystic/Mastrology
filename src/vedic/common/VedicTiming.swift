/// Birth moment metadata for Vedic chart display: date, place, ayanamsa, sidereal time.
public struct VedicTiming {
    public let moment: Moment
    public let ayanamsa: Ayanamsa
    public let siderealTime: SiderealTime

    public init(moment: Moment, ephemeris: Ephemeris, ayanamsaType: AyanamshaType) {
        self.moment = moment
        self.ayanamsa = Ayanamsa(at: moment, ephemeris: ephemeris, type: ayanamsaType)
        self.siderealTime = SiderealTime(value: ephemeris.siderealTime(at: moment))
    }

    public init(_ horoscope: Horoscope) {
        self.init(
            moment: horoscope.moment,
            ephemeris: horoscope.ctx.siderealEphemeris,
            ayanamsaType: horoscope.ctx.calcOptions.ayanamsaType
        )
    }

    public func dataSection(labelWidth: Int = 15) -> DataSection {
        let place = moment.place
        return DataSection(labelWidth: labelWidth) {
            ("Date", moment.formattedDate())
            ("Time", moment.formattedTime())
            ("Time Zone", place.formattedTimeZone(at: moment))
            ("Place", place.formattedCoordinates())
            ("Altitude", "\(String(format: "%.2f", place.altitude)) meters")
            Divider()
            ("Ayanamsa", ayanamsa.formatted())
            ("Sidereal Time", siderealTime.formattedTime())
        }
    }
}
