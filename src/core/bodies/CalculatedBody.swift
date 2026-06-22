import Foundation

public struct CalculatedBody : CelestialBody {
    public let code: String
	
    private(set) public var name: String
    private(set) public var abbr: String
	public var otherInfo: String = ""

 /// The coordinate for the tropical zodiac.
	public var tropical: ZodiacCoordinate
	/// The coordinate for the sidereal zodiac.
	public var sidereal: ZodiacCoordinate
    
	public init(code: String, name: String, abbr: String, tropical: Position, sidereal: Position) {
        self.code = code
        self.name = name
        self.abbr = abbr

        self.tropical = ZodiacCoordinate(code: code, pos: tropical)
        self.sidereal = ZodiacCoordinate(code: code, pos: sidereal)
    }

}