import Foundation

public struct GenericKPBody : CelestialBody, KPSubOccupying {
    public let code: Name

    private(set) public var name: String
    private(set) public var abbr: String
    public var otherInfo: String = ""
    public var occupiedSub: KPSub?
    public var occupiedSubSub: KPSubSub?

	public var tropical: ZodiacCoordinate //for the tropical zodiac.
	public var sidereal: ZodiacCoordinate //for the sidereal zodiac.

    public init(_ id: Name, tropical: Position, sidereal: Position) {
        self.code = id
        let label = id.rawValue
        self.name = label
        self.abbr = label

        self.tropical = ZodiacCoordinate(code: String(describing: id), pos: tropical)
        self.sidereal = ZodiacCoordinate(code: String(describing: id), pos: sidereal)
    }

    public enum Name: String, Sendable {
	case todo
	}
}
