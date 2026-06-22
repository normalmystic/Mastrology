public struct KPGraha : Graha, KPSubOccupying {
    public let code: GrahaId

    public var name: String
    public var abbr: String
    public var otherInfo: String = ""
    public var occupiedSub: KPSub?
    public var occupiedSubSub: KPSubSub?

 /// The coordinate for the tropical zodiac.
	public var tropical: ZodiacCoordinate
	/// The coordinate for the sidereal zodiac.
	public var sidereal: ZodiacCoordinate

    public init(_ id: GrahaId, tropical: Position, sidereal: Position) {
        self.code = id
        self.name = id.rawValue
        self.abbr = id.rawValue

        self.tropical = ZodiacCoordinate(code: code, pos: tropical)
        self.sidereal = ZodiacCoordinate(code: code, pos: sidereal)
    }

    public init(from: any Graha) {
        self.code = from.code
        self.name = from.name
        self.abbr = from.abbr

        self.tropical = from.tropical
        self.sidereal = from.sidereal

        if let kpBody = from as? any KPSubOccupying {
            self.occupiedSub = kpBody.occupiedSub
            self.occupiedSubSub = kpBody.occupiedSubSub
        }
    }
}