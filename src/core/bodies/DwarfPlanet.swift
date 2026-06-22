import Foundation

public struct DwarfPlanet : CelestialBody {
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
        let label = id.rawValue
        self.name = label
        self.abbr = label

        self.tropical = ZodiacCoordinate(code: String(describing: code), pos: tropical)
        self.sidereal = ZodiacCoordinate(code: String(describing: code), pos: sidereal)
    }

	public enum Name: String, Sendable {
	case transPluto
	}

}