import Foundation

public struct Nakshatra27 : Nakshatra, Equatable, Sendable {
    private let totalStarCount: Int = 27
    public static let arcLength: Double = 360.0 / 27.0
    private static let nakshatraLength = arcLength

    private(set) public var name: String!
    private(set) public var abbr: String!
    public let code: Name
    
    public var lord: (any Graha)!

    public var start: Double { Double(self.code.rawValue - 1) * Self.nakshatraLength }

    var degrees: DegreeRange {
        return DegreeRange(lowerBound: start, size: Self.nakshatraLength)
    }

    public var Number: Int {
        get { self.code.rawValue }
    }

    public var length: Double { Self.nakshatraLength }

    public func Next() -> any Nakshatra
    {
        return self.add(2);
    }
 
    public func add(_ i: Int) -> any Nakshatra
    {
        let znum = FixNumber.withinRange(Number + i - 1, lower: 1, upper: totalStarCount);
        return Nakshatra27(znum)
    }
        
    public func addReverse(_ i: Int) -> any Nakshatra
    {
        let znum = FixNumber.withinRange(Number - i + 1, lower: 1, upper: totalStarCount);
        return  Nakshatra27(znum)
    }
        
    public func sub(_ i: Int) -> any Nakshatra
    {
        let znum = FixNumber.withinRange(Number - i, lower: 1, upper: totalStarCount);
        return Nakshatra27(znum)
    }
        
    public func numStarsBetweenReverse(_ star: any Nakshatra) -> Int
    {
        return FixNumber.withinRange((29 - self.numStarsBetween(star)), lower: 1, upper: totalStarCount);
    }
        
    public func numStarsBetween(_ star: any Nakshatra) -> Int
    {
        let ret = FixNumber.withinRange(star.Number - Number + 1, lower: 1, upper: totalStarCount);
 //Trace.Assert(ret >= 1 && ret <= 27, "ZodiacStar.numHousesBetween failed");
        return ret;
    }

    static func + (lhs: Nakshatra27, rhs: Int) -> any Nakshatra {
        let nak: any Nakshatra = Nakshatra27(lhs.code)
        return nak.add(rhs)
    }

    static func - (lhs: Nakshatra27, rhs: Int) -> any Nakshatra {
        let nak: any Nakshatra = Nakshatra27(lhs.code)
        return nak.sub(rhs)
    }

    public var rawValue: Name { code }

    public init(_ id: Name) {
        self.code = id

        setNames()
    }

    public init(_ id: Int) {
        self.code = Name(rawValue: id)!

        setNames()
    }

    mutating func setDisplay(name: String, abbr: String) {
        self.name = name
        self.abbr = abbr
    }

    fileprivate mutating func setNames() {
        let number = "\(Number)"
        setDisplay(name: number, abbr: number)
    }
     
    public enum Name: Int, CaseIterable, Sendable {
    case Unknown = 0,
         Aswini, Bharani, Krittika, 
         Rohini, Mrigarirsa, Aridra, 
         Punarvasu, Pushya, Aslesha, 
         Makha, PoorvaPhalguni, UttaraPhalguni, 
         Hasta, Chittra, Swati, 
         Vishaka, Anuradha, Jyestha, 
         Moola, PoorvaShada, UttaraShada, 
         Sravana, Dhanishta, Satabisha, 
         PoorvaBhadra, UttaraBhadra, Revati
    }

    public static func == (lhs: Nakshatra27, rhs: Nakshatra27) -> Bool {
        lhs.code == rhs.code
    }
}

public protocol Nakshatra : ZodiacRegion, Sendable {
    var Number : Int {get}
    var lord: (any Graha)! {get set}

    func Next() -> any Nakshatra
    func add(_ i: Int) -> any Nakshatra
    func addReverse(_ i: Int) -> any Nakshatra
    func sub(_ i: Int) -> any Nakshatra
    func numStarsBetweenReverse(_ star: any Nakshatra) -> Int
    func numStarsBetween(_ star: any Nakshatra) -> Int

}