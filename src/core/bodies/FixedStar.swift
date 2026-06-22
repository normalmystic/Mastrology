import Foundation

public struct FixedStar : CelestialPoint {
    public let code: Name

    private(set) public var name: String
    private(set) public var abbr: String
	public var otherInfo: String = ""

 /// The coordinate for the tropical zodiac.
	public var tropical: ZodiacCoordinate
	/// The coordinate for the sidereal zodiac.
	public var sidereal: ZodiacCoordinate
    
	public init(_ id: Name, tropical: Position, sidereal: Position) {
        self.code = id
        self.name = id.rawValue
        self.abbr = id.rawValue

        self.tropical = ZodiacCoordinate(code: code, pos: tropical)
        self.sidereal = ZodiacCoordinate(code: code, pos: sidereal)
    }

	public enum Name: String, CaseIterable, Sendable {
		case galacticCenter
		case aldebaran
		case antares
		case regulus
		case sirius
		case spica
		case algol
		case rigel
		case altair
		case capella
		case arcturus
		case procyon
		case castor
		case pollux
		case betelgeuse
	}
}


