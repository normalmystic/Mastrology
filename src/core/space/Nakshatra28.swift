import Foundation

public struct Nakshatra28 : Nakshatra, Equatable, Sendable {
    private let totalStarCount: Int = 28
    private static let nakshatraLength = 360.0 / Double(27)
    private static let abhijitStart = 270.0 + 6.0 + 40.0 / 60.0
    private static let abhijitEnd = 270.0 + 10.0 + 53.0 / 60.0 + 20.0 / 3600.0

    private(set) public var name: String!
    private(set) public var abbr: String!
    public let code: Name
    
    public var lord: (any Graha)!

    public var start: Double {
        switch code {
        case .Abhijit:
            return Self.abhijitStart
        case .Sravana:
            return Self.abhijitEnd
        case .Unknown:
            return 0.0
        default:
            return Double(nakshatra27Number - 1) * Self.nakshatraLength
        }
    }
    
    var degrees: DegreeRange {
        return DegreeRange(lowerBound: start, size: length)
    }

    public var Number: Int {
        get { self.code.rawValue }
    }

    public var length: Double {
        switch code {
        case .UttaraShada:
            return Self.abhijitStart - start
        case .Abhijit:
            return Self.abhijitEnd - Self.abhijitStart
        case .Sravana:
            return Double(nakshatra27Number) * Self.nakshatraLength - Self.abhijitEnd
        default:
            return Self.nakshatraLength
        }
    }

 /// The underlying 27-nakshatra number used for longitude boundaries.
 /// `Number` remains the 28-star enum number with Abhijit inserted.
    private var nakshatra27Number: Int {
        switch code {
        case .Unknown:
            return 1
        case .Abhijit:
            return 22
        case .Sravana, .Dhanishta, .Satabisha, .PoorvaBhadra, .UttaraBhadra, .Revati:
            return code.rawValue - 1
        default:
            return code.rawValue
        }
    }

    public func Next() -> any Nakshatra
    {
        return self.add(2);
    }

    public func add(_ i: Int) -> any Nakshatra
    {
        let znum = FixNumber.withinRange(Number + i - 1, lower: 1, upper: totalStarCount);
        return Nakshatra28(znum)
    }
        
    public func addReverse(_ i: Int) -> any Nakshatra
    {
        let znum = FixNumber.withinRange(Number - i + 1, lower: 1, upper: totalStarCount);
        return  Nakshatra28(znum)
    }
        
    public func sub(_ i: Int) -> any Nakshatra
    {
        let znum = FixNumber.withinRange(Number - i, lower: 1, upper: totalStarCount);
        return Nakshatra28(znum)
    }
        
    public func numStarsBetweenReverse(_ star: any Nakshatra) -> Int
    {
        return FixNumber.withinRange((30 - self.numStarsBetween(star)), lower: 1, upper: totalStarCount);
    }
        
    public func numStarsBetween(_ star: any Nakshatra) -> Int
    {
        let ret = FixNumber.withinRange(star.Number - Number + 1, lower: 1, upper: totalStarCount);
 //Trace.Assert(ret >= 1 && ret <= 27, "ZodiacStar.numHousesBetween failed");
        return ret;
    }

 /// Count of stars from `source` to `target` inclusive, on the 28-star ring
 /// (1...28).
    public static func starsCount(from source: Name, to target: Name) -> Int {
        let span = target.rawValue - source.rawValue + 1
        return ((span - 1) % 28 + 28) % 28 + 1
    }

    static func + (lhs: Nakshatra28, rhs: Int) -> any Nakshatra {
        let nak: any Nakshatra = Nakshatra28(lhs.code)
        return nak.add(rhs)
    }

    static func - (lhs: Nakshatra28, rhs: Int) -> any Nakshatra {
        let nak: any Nakshatra = Nakshatra28(lhs.code)
        return nak.sub(rhs)
    }

    public var rawValue: Name { code }

 /// The graha ruling this 28-star slot. 
    public var lordCode: GrahaId {
        Self.lord(of: code)
    }

    public static func lord(of name: Name) -> GrahaId {
        let lords: [GrahaId] = [
            .mercury,
            .kethu, .venus, .sun,
            .moon, .mars, .rahu,
            .jupiter, .saturn,
        ]

        return lords[name.rawValue % lords.count]
    }

    public init(_ id: Name) {
        self.code = id

        setNames()
    }

    public init(_ id: Int) {
        self.code = Name(rawValue: id)!

        setNames()
    }

    public init(longitude deg: Degree) {
        self.init(longitude: deg.value)
    }
    
    mutating func setDisplay(name: String, abbr: String) {
        self.name = name
        self.abbr = abbr
    }

    fileprivate mutating func setNames() {
        let number = "\(Number)"
        setDisplay(name: number, abbr: number)
    }

    public init(longitude  deg: Double) {
        let nakshatra27Number = Int((floor(deg / Self.nakshatraLength)) + 1.0);

        if deg >= Self.abhijitStart && deg <= Self.abhijitEnd {
            self.code = .Abhijit
        } else {
            let starNumber = nakshatra27Number >= Name.Abhijit.rawValue
                ? nakshatra27Number + 1
                : nakshatra27Number
            self.code = Name(rawValue: starNumber)!
        }

        setNames()
    }



    public enum Name: Int, CaseIterable, Sendable {
    case Unknown = 0,
        Aswini = 1, Bharani = 2, Krittika = 3, Rohini = 4, Mrigarirsa = 5,
        Aridra = 6, Punarvasu = 7, Pushya = 8, Aslesha = 9,
        Makha = 10, PoorvaPhalguni = 11, UttaraPhalguni = 12, Hasta = 13,
        Chittra = 14, Swati = 15, Vishaka = 16, Anuradha = 17, Jyestha = 18,
        Moola = 19, PoorvaShada = 20, UttaraShada = 21, Abhijit = 22, Sravana = 23, Dhanishta = 24,
        Satabisha = 25, PoorvaBhadra = 26, UttaraBhadra = 27, Revati = 28
    }
}

public extension Nakshatra28 {
    static func == (lhs: Nakshatra28, rhs: Nakshatra28) -> Bool {
        lhs.code == rhs.code
    }
}
