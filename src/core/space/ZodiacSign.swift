import Foundation

public struct ZodiacSign : ZodiacRegion, Sendable {
    public let totalSigns : Int = 12

    private(set) public var name: String!
    private(set) public var abbr: String!
    public let code: Name
    public var start: Double { Double(self.code.rawValue - 1) * 30.0 }

    public var lord: (any Graha)!

    private(set) public var ctx: DisplayContext!

    var degrees: DegreeRange {
        return DegreeRange(lowerBound: start , size: 30)
    }

    public func NextSign() -> ZodiacSign
    {
        return self.add(2);
    }
        
    public func PreviousSign() -> ZodiacSign
    {
        return self.sub(2);
    }
        
    public func add(_ i: Int) -> ZodiacSign
    {
        let znum = FixNumber.withinRange(Number + i - 1, lower: 1, upper: totalSigns);
        return ZodiacSign(znum, with: self.ctx)
    }

    public func addReverse(_ i: Int) -> ZodiacSign
    {
        let znum = FixNumber.withinRange(Number - i + 1, lower: 1, upper: totalSigns);
        return ZodiacSign(znum, with: self.ctx)
    }
        
    public func sub(_ i: Int) -> ZodiacSign {
        let znum = FixNumber.withinRange(Number - i, lower: 1, upper: totalSigns);
        return ZodiacSign(znum, with: self.ctx)
    }

    public func numHousesBetweenReverse(_ zrel:ZodiacSign) -> Int
    {
        return FixNumber.withinRange((14 - self.numHousesBetween(zrel)), lower: 1, upper: totalSigns);
    }

    public func numHousesBetween(_ zrel:ZodiacSign) -> Int
    {
        let ret = FixNumber.withinRange(zrel.Number - Number + 1, lower: 1, upper: totalSigns);
 //Trace.Assert(ret >= 1 && ret <= 12, "ZodiacSign.numHousesBetween failed");
        return ret;
    }

    static func + (lhs: ZodiacSign, rhs: Int) -> ZodiacSign {
        let sign = ZodiacSign(lhs.code, with: lhs.ctx)
        return sign.add(rhs)
    }

    static func - (lhs: ZodiacSign, rhs: Int) -> ZodiacSign {
        let sign = ZodiacSign(lhs.code, with: lhs.ctx)
        return sign.sub(rhs)
    }

    public var Number: Int {
        get { self.code.rawValue }
    }

    public var rawValue: Name { code }

    public init(_ id: Name, with display: DisplayContext) {
        self.code = id
        self.ctx = display

        setNames(with: display)
    }
    
    public init(_ deg: Degree, with display: DisplayContext) {
        let no = Int(deg.degree / 30)
        self.code = Name(rawValue: no)!
        self.ctx = display

        setNames(with: display)
    }
 
    public init(_ id: Int, with display: DisplayContext) {
        self.code = Name(rawValue: id)!
        self.ctx = display

        setNames(with: display)
    }

    fileprivate mutating func setNames(with ctx: DisplayContext) {
        let language = ctx.Bodies.DisplayLanguage;

        switch(language) {
            case .English : 
            self.name = Name_English()
            self.abbr = Abbr_English()

            case .Tamil : 
            self.name =  Name_Tamil()
            self.abbr = Abbr_English()
        }
    }

    fileprivate func Name_Tamil() -> String
    {
        switch self.code
        {
            case .aries : return "மேஷம்"
            case .taurus : return "ரிஷபம்"
            case .gemini : return "மிதுனம்"
            case .cancer : return "கடகம்"
            case .leo : return "சிம்மம்"
            case .virgo : return "கன்னி"
            case .libra : return "துலாம்"
            case .scorpio : return "விரிச்சகம்"
            case .sagittarius : return "தனுசு"
            case .capricorn : return "மகரம்"
            case .aquarius : return "கும்பம்"
            case .pisces : return "மீனம்"
            default : return "---"
        };
    }

    fileprivate func Abbr_Tamil() -> String
    {
        switch self.code
        {
            case .aries : return "மேஷ"
            case .taurus : return "ரிஷப"
            case .gemini : return "மிதுன"
            case .cancer : return "கடக"
            case .leo : return "சிம்ம"
            case .virgo : return "கன்னி"
            case .libra : return "துலா"
            case .scorpio : return "விரிச்"
            case .sagittarius : return "தனுசு"
            case .capricorn : return "மகர"
            case .aquarius : return "கும்ப"
            case .pisces : return "மீனம்"
            default : return "---"
        };
    }

    fileprivate func Name_English() -> String
    {
        switch self.code
        {
            case .aries : return "Aries"
            case .taurus : return "Taurus"
            case .gemini : return "Gemini"
            case .cancer : return "Cancer"
            case .leo : return "Leo"
            case .virgo : return "Virgo"
            case .libra : return "Libra"
            case .scorpio : return "Scorpio"
            case .sagittarius : return "Sagittarius"
            case .capricorn : return "Capricorn"
            case .aquarius : return "Aquarius"
            case .pisces : return "Pisces"
            default : return "---"
        };
    }

    fileprivate func Abbr_English() -> String
    {
        switch self.code
        {
            case .aries : return "Ar"
            case .taurus : return "Ta"
            case .gemini : return "Ge"
            case .cancer : return "Cn"
            case .leo : return "Le"
            case .virgo : return "Vi"
            case .libra : return "Li"
            case .scorpio : return "Sc"
            case .sagittarius : return "Sg"
            case .capricorn : return "Cp"
            case .aquarius : return "Aq"
            case .pisces : return "Pi"
            default : return "--"
        };
    }


    public enum Name: Int, CaseIterable, Sendable {
    case Unknown = 0,
         aries, taurus, gemini,
         cancer, leo, virgo,
         libra, scorpio, sagittarius,
         capricorn, aquarius, pisces

        /// 1-based sign number (1 = Aries … 12 = Pisces), same as `rawValue`.
        public var number: Int { rawValue }

        /// 0-based sign index (0 = Aries … 11 = Pisces).
        public var zeroBased: Int { rawValue - 1 }

        /// Create from a 1-based sign number (1…12). Returns `nil` for out-of-range.
        public init?(oneBased value: Int) {
            self.init(rawValue: value)
        }

        /// Create from a 0-based sign index (0…11). Returns `nil` for out-of-range.
        public init?(zeroBased value: Int) {
            self.init(rawValue: value + 1)
        }

        /// Advance `houses` signs forward, counting the current sign as the 1st.
        /// Mirrors `Varga.add(sign, houses)` but returns a typed `Name`.
        public func advanced(by houses: Int) -> ZodiacSign.Name {
            let n = FixNumber.withinRange(rawValue + houses - 1, lower: 1, upper: 12)
            return ZodiacSign.Name(rawValue: n) ?? .Unknown
        }

        /// Count `houses` signs backward, counting the current sign as the 1st.
        /// Mirrors `Varga.addReverse(sign, houses)` but returns a typed `Name`.
        public func reversed(by houses: Int) -> ZodiacSign.Name {
            let n = FixNumber.withinRange(rawValue - houses + 1, lower: 1, upper: 12)
            return ZodiacSign.Name(rawValue: n) ?? .Unknown
        }

        /// Number of houses from `self` to `other` (inclusive, 1…12).
        public func houses(to other: ZodiacSign.Name) -> Int {
            FixNumber.withinRange(other.rawValue - rawValue + 1, lower: 1, upper: 12)
        }

        public var isOdd: Bool { rawValue % 2 == 1 }
    }

}