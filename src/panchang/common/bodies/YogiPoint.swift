//
// Yogi and Avayogi are special panchang points derived from the Sun/Moon
// longitude sum. The source's YogiSecondary branch is still a TODO.

/// A panchang special point derived from the Sun and Moon longitudes.
public struct YogiPoint: CelestialBody {
    public let code: Name

    public var name: String
    public var abbr: String
    public var otherInfo: String = ""

    public var tropical: ZodiacCoordinate
    public var sidereal: ZodiacCoordinate

    public init?(_ id: Name, h: Horoscope) {
        guard let sun = h.graha(.sun),
              let moon = h.graha(.moon),
              let tropical = Self.longitude(for: id, sun: sun.tropical.longitude, moon: moon.tropical.longitude),
              let sidereal = Self.longitude(for: id, sun: sun.sidereal.longitude, moon: moon.sidereal.longitude) else {
            return nil
        }

        self.code = id
        self.name = id.rawValue
        self.abbr = id.rawValue
        self.tropical = ZodiacCoordinate(code: id.rawValue, deg: tropical)
        self.sidereal = ZodiacCoordinate(code: id.rawValue, deg: sidereal)
    }

 /// from the reference `YogiPoint` constructor.
    public static func longitude(for id: Name, sun: Degree, moon: Degree) -> Degree? {
        let yogi = sun.add(moon).add(pushyaStarDegree)

        switch id {
        case .yogiPoint:
            return yogi
        case .avayogiPoint:
            return yogi.add(14.0 * Nakshatra27.arcLength)
        case .yogiSecondary:
            return nil
        }
    }

    private static let pushyaStarDegree = 93.3333

    public enum Name: String, Sendable {
        case yogiPoint
        case avayogiPoint
        case yogiSecondary

    }
}
