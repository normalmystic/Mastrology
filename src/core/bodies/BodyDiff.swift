public struct BodyDiff : CelestialBody {
    public let code: String

    private(set) public var name: String
    private(set) public var abbr: String
    public var otherInfo: String = ""

    public let body1: any CelestialBody
    public let body2: any CelestialBody

 /// The coordinate for the tropical zodiac.
	public var tropical: ZodiacCoordinate
	/// The coordinate for the sidereal zodiac.
	public var sidereal: ZodiacCoordinate

    public init(_ body1: any CelestialBody, body2: any CelestialBody) {
        self.body1 = body1;
        self.body2 = body2;

        let tropical = body1.tropical.sub(body2.tropical);
        let sidereal = body1.sidereal.sub(body2.sidereal);
            
        self.name = "\(body1.name) - \(body2.name)"
        self.abbr = "\(body1.abbr) - \(body2.abbr)"
        self.code = "\(body1.code) - \(body2.code)";

        self.tropical = tropical
        self.sidereal = sidereal
    }

    
}