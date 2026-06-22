
/// A graha placed for Sarvato Bhadra Chakra calculations.
///
/// SBC uses the 28-star system, so its occupied star is read as `Nakshatra28`
/// rather than the 27-star nakshatra attached by the Vedic/KP pipelines.
public struct SBCGraha: Graha {
    public let code: GrahaId

    public var name: String
    public var abbr: String
    public var otherInfo: String = ""

 /// The coordinate for the tropical zodiac.
    public var tropical: ZodiacCoordinate
 /// The coordinate for the sidereal zodiac.
    public var sidereal: ZodiacCoordinate

    public var star28: Nakshatra28 {
        get {
            (sidereal.star as? Nakshatra28) ?? Nakshatra28(longitude: sidereal.longitude)
        }
        set {
            sidereal.set(star: newValue)
        }
    }

    public var nakshatraPada: Int {
        let star = star28
        let traversed = sidereal.longitude.value - star.start
        let rawPada = Int((traversed / (star.length / 4.0)).rounded(.down)) + 1
        return FixNumber.withinRange(rawPada, lower: 1, upper: 4)
    }

    public var sign: ZodiacSign? {
        get { sidereal.sign }
        set {
            if let newValue {
                sidereal.set(sign: newValue)
            }
        }
    }

    public init(_ id: GrahaId, tropical: Position, sidereal: Position) {
        self.code = id
        self.name = id.rawValue
        self.abbr = id.rawValue

        self.tropical = ZodiacCoordinate(code: code, pos: tropical)
        self.sidereal = ZodiacCoordinate(code: code, pos: sidereal)
    }

    public init(from graha: any Graha) {
        self.code = graha.code
        self.name = graha.name
        self.abbr = graha.abbr
        self.otherInfo = graha.otherInfo
        self.tropical = graha.tropical
        self.sidereal = graha.sidereal
    }
}
