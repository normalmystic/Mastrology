import Foundation

public struct Fortuna : CelestialBody, KPSubOccupying {
    public let code: String = "fortuna"

    private(set) public var name = "Fortuna"
    private(set) public var abbr = "F"
    public var otherInfo: String = ""
    public var occupiedSub: KPSub?
    public var occupiedSubSub: KPSubSub?

	public var tropical: ZodiacCoordinate //for the tropical zodiac.
	public var sidereal: ZodiacCoordinate //for the sidereal zodiac.
    
    public init(tropical: Position, sidereal: Position) {
        self.tropical = ZodiacCoordinate(code: code, pos: tropical)
        self.sidereal = ZodiacCoordinate(code: code, pos: sidereal)
    }

    public init?(h: Horoscope) {
        guard let sun = h.graha(.sun),
              let moon = h.graha(.moon),
              let lagna = h.graha(.lagna) else { return nil }

        let (tropicalValue, siderealValue) = lagna.dual.add(moon).sub(sun).positions
        self.tropical = ZodiacCoordinate(code: code, pos: tropicalValue)
        self.sidereal = ZodiacCoordinate(code: code, pos: siderealValue)
    }
}
