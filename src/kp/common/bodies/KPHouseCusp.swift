public struct KPHouseCusp: CelestialBody, KPSubOccupying {
    public let code: Int

    public var name: String
    public var abbr: String
    public var otherInfo: String = ""
    public var occupiedSub: KPSub?
    public var occupiedSubSub: KPSubSub?

 /// The coordinate for the tropical zodiac.
    public var tropical: ZodiacCoordinate
 /// The coordinate for the sidereal zodiac.
    public var sidereal: ZodiacCoordinate

    public init(_ cusp: ZodiacCuspPoint) {
        self.code = cusp.code
        self.name = cusp.name
        self.abbr = cusp.abbr
        self.tropical = cusp.tropical
        self.sidereal = cusp.sidereal
    }
}
