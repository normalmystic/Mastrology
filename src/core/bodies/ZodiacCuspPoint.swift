import Foundation

public struct ZodiacCuspPoint : CelestialPoint {
    let cuspNames: [String] = [
            "", "I", "II", "III", "IV", "V", "VI", "VII", "VIII",
            "IX", "X", "XI", "XII", "XII", "XIV", "XV", "XVI", "XVII", "XVIII", "XIX",
            "XX", "XXI", "XXII", "XXII", "XXIV", "XXV", "XXVI", "XXVII", "XXVIII", "XXIX",
            "XXX", "XXXI", "XXXII", "XXXII", "XXXIV", "XXXV", "XXXVI", "XXXVII", "XXXVIII", "XXXIX"
            ]

    public let code: Int

    private(set) public var name: String
    private(set) public var abbr: String
    public var otherInfo: String = ""
    public var Number : Int { code }

 /// The coordinate for the tropical zodiac.
	public var tropical: ZodiacCoordinate
	/// The coordinate for the sidereal zodiac.
	public var sidereal: ZodiacCoordinate
    
    public func add(_ value: Double) -> ZodiacCuspPoint {
		let tropicalPos = self.tropical.add(value: value).position
        let siderealPos = self.sidereal.add(value: value).position
		return ZodiacCuspPoint(code, tropical: tropicalPos, sidereal: siderealPos)
    }

    public func add(_ z:ZodiacCuspPoint) -> ZodiacCuspPoint {
		let tropicalPos = self.tropical.add(z.tropical).position
        let siderealPos = self.sidereal.add(z.sidereal).position
		return ZodiacCuspPoint(code, tropical: tropicalPos, sidereal: siderealPos)
    }

    public func sub(_ value: Double) -> ZodiacCuspPoint {
		let tropicalPos = self.tropical.sub(value: value).position
        let siderealPos = self.sidereal.sub(value: value).position
		return ZodiacCuspPoint(code, tropical: tropicalPos, sidereal: siderealPos)
    }

	public func sub(_ z:ZodiacCuspPoint) -> ZodiacCuspPoint {
		let tropicalPos = self.tropical.sub(z.tropical).position
        let siderealPos = self.sidereal.sub(z.sidereal).position
		return ZodiacCuspPoint(code, tropical: tropicalPos, sidereal: siderealPos)
	}

    public init(_ id: Int, tropical: Position, sidereal: Position) {
        self.code = id
        self.name = cuspNames[id]
        self.abbr = cuspNames[id]

        self.tropical = ZodiacCoordinate(code: String(id), pos: tropical)
        self.sidereal = ZodiacCoordinate(code: String(id), pos: sidereal)
    }

    public init(_ id: Int, tropical: Degree, sidereal: Degree) {
        self.code = id
        self.name = cuspNames[id]
        self.abbr = cuspNames[id]

        let tropicalPos = Position(longitude: tropical.value)
        let siderealPos = Position(longitude: sidereal.value)

        self.tropical = ZodiacCoordinate(code: String(id), pos: tropicalPos)
        self.sidereal = ZodiacCoordinate(code: String(id), pos: siderealPos)
    }
}
