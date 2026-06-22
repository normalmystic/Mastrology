import Foundation
 
public struct ZodiacCoordinate: CustomStringConvertible, Sendable {
	public let code: String

	public let position: Position
    public var longitude: Degree { position.longitude}

	public var NumericSpeed: Double { position.speedLongitude }

	private(set) public var sign: ZodiacSign!
	private(set) public var house: ZodiacHouse!
	private(set) public var star: (any Nakshatra)!

	/// The degree within the sign. Between 0 - 30.
	public var degree: Int { longitude.degree }
	/// The minute value for the degree.
	public var minutes: Int { longitude.minutes }
	/// The second value for the degree.
	public var seconds: Int { longitude.seconds }
	
	mutating public func set(sign: ZodiacSign) {
		self.sign = sign
	}

	mutating public func set(star: any Nakshatra) {
		self.star = star
	}

	mutating public func set(house: ZodiacHouse) {
		self.house = house
	}

	public func add(value: Double) -> ZodiacCoordinate {
		let newDeg = self.longitude.add(value)
		return ZodiacCoordinate(code: code, deg: newDeg)
	}

	public func add(_ z:ZodiacCoordinate) -> ZodiacCoordinate {
		let newDeg = self.longitude.add(z.longitude)
		return ZodiacCoordinate(code: code, deg: newDeg)
	}

	public func sub(value: Double) -> ZodiacCoordinate {
		let newDeg = self.longitude.sub(value)
		return ZodiacCoordinate(code: code, deg: newDeg)
	}

	public func sub(_ z:ZodiacCoordinate) -> ZodiacCoordinate {
		let newDeg = self.longitude.sub(z.longitude)
		return ZodiacCoordinate(code: code, deg: newDeg)
	}

	public init(code: String, pos: Position) {
		self.code = code
		self.position = pos
	}

	public init<Code: RawRepresentable>(code: Code, pos: Position) where Code.RawValue == String {
		self.init(code: code.rawValue, pos: pos)
	}

 /// An internal initializer for creating a `ZodiacCoordinate`.
	/// - Parameter value: Must be between 0-360.
	public init(code: String, value: Double) {
		self.init(code: code, pos: Position(longitude: value))
	}

	public init<Code: RawRepresentable>(code: Code, value: Double) where Code.RawValue == String {
		self.init(code: code.rawValue, value: value)
	}
	
	public init(code: String, deg value: Degree) {
		self.init(code: code, pos: Position(deg: value))
	}

	public init<Code: RawRepresentable>(code: Code, deg value: Degree) where Code.RawValue == String {
		self.init(code: code.rawValue, deg: value)
	}

	/// An internal initializer for creating a `ZodiacCoordinate` with an offset.
	/// - Parameters:
	/// - value: Must be between 0-360.
	/// - offset: The offset to set.
	public init(code: String, value: Double, offset: Double) {
		let valueToset = value - offset >= 0 ? value - offset : 360.0 + value - offset
		self.init(code: code, pos: Position(longitude: valueToset))
	}

	public init<Code: RawRepresentable>(code: Code, value: Double, offset: Double) where Code.RawValue == String {
		self.init(code: code.rawValue, value: value, offset: offset)
	}

    public var description: String {
		"\(Int(degree)) Degrees " +
		"\(Int(minutes))' " +
		"\(Int(seconds))''"
	}

    public func formattedLongitude(in sign: ZodiacSign) -> String {
        let offset = longitude.value - sign.start
        let hms = HMSInfo(offset)
        return String(
            format: "%2d %@ %2d' %05.2f\"",
            hms.hour, sign.abbr ?? "--", hms.minute, hms.second
        )
    }
}
