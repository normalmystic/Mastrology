//
// Provides the solar day/month/year timeline roles over UT and injected
// longitudes/sunrise calculation.

public struct SolarTimelineScrubber: TransitMoving {
    public enum Name: Sendable {
        case solarDay
        case solarMonth
        case solarYear
    }

    public var solarMoverType: Name
    public var searchStartUT: Double
    public var currentUT: Double?

    public let sunLongitudeAt: PanchangTransitTracker.LongitudeAt
    public let sunriseUT: (Double) -> Double

    public init(searchStartUT: Double,
                solarMoverType: Name = .solarDay,
                sunLongitudeAt: @escaping PanchangTransitTracker.LongitudeAt,
                sunriseUT: @escaping (Double) -> Double) {
        self.searchStartUT = searchStartUT
        self.solarMoverType = solarMoverType
        self.sunLongitudeAt = sunLongitudeAt
        self.sunriseUT = sunriseUT
    }

    public init(searchStartUT: Double,
                solarMoverType: Name = .solarDay,
                context: any Context) {
        let ephemeris = context.siderealEphemeris
        self.init(searchStartUT: searchStartUT,
                  solarMoverType: solarMoverType,
                  sunLongitudeAt: EphemerisSearch.sunLongitude(context: context),
                  sunriseUT: { ut in
                      let moment = ephemeris.momentFromJulianDay(ut, at: context.place)
                      let timings = ephemeris.getDayTimings(at: moment.getNoonMoment())
                      return ephemeris.julianDayUT(timings.SunriseMoment)
                  })
    }

    public func moveNext(from startUT: Double) -> Double {
        switch solarMoverType {
        case .solarDay:
            return sunriseUT(startUT)
        case .solarMonth:
            let target = nextSignCusp(after: sunLongitudeAt(searchStartUT))
            return EphemerisSearch.crossing(near: startUT,
                                            target: target,
                                            longitude: sunLongitudeAt)
        case .solarYear:
            return EphemerisSearch.crossing(near: startUT,
                                            target: Degree(0),
                                            longitude: sunLongitudeAt)
        }
    }

    public mutating func next() -> Double {
        let seed = currentUT ?? searchStartUT
        let found = moveNext(from: seed)
        currentUT = found + (solarMoverType == .solarDay ? 1.0 : JulianDayDuration.seconds(10))
        return found
    }

    private func nextSignCusp(after longitude: Degree) -> Degree {
        let next = FixNumber.withinRange(longitude.toZodiacSignNumber() + 1, lower: 1, upper: 12)
        return Degree(Double(next - 1) * 30.0)
    }
}
