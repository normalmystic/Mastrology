import Foundation

public struct HypotheticalBody : CelestialBody {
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

        self.tropical = ZodiacCoordinate(code: String(describing: id), pos: tropical)
        self.sidereal = ZodiacCoordinate(code: String(describing: id), pos: sidereal)
    }

	public enum Name: String, CaseIterable, Sendable {
	case LilithDarkMoon,
        TrueDarkMoon,
        WhiteMoon,
        Other
	}

}