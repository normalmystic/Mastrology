import Foundation

public struct ZodiacHouse : RawRepresentable, Sendable {
    public var rawValue: Int {
        get { self.houseNo}
        set {self.houseNo = newValue}
    }

    private(set) public var houseNo : Int = 1
    private(set) public var size : Double  = 30
    private(set) public var lowerBound: Degree
    private(set) public var upperBound: Degree 

    public func contains(deg: ZodiacCoordinate) -> Bool
    {
        return degrees.contains(deg.longitude);
    }

    public func contains(deg: Degree) -> Bool
    {
        return degrees.contains(deg);
    }

    public init(rawValue:Int) {
        self.houseNo = rawValue
        self.lowerBound = Degree(Double(self.houseNo * 30))
        self.upperBound = self.lowerBound.add(size)
    }

    init(_ value:Int, lower:Position, upper: Position) {
        self.houseNo = value
        self.lowerBound = lower.longitude
        self.upperBound = upper.longitude
    }

    init(_ value:Int, lower:Degree, upper: Degree) {
        self.houseNo = value
        self.lowerBound = lower
        self.upperBound = upper
    }

    var value: Int { return houseNo}
    
    var degrees: DegreeRange {
        return DegreeRange(lowerBound: self.lowerBound.value, size: self.size)
    }
}

extension ZodiacHouse: Equatable {
    public static func == (lhs: ZodiacHouse, rhs: ZodiacHouse) -> Bool {
        lhs.houseNo == rhs.houseNo
    }
}

extension ZodiacHouse: Hashable {
    public func hash(into hasher: inout Hasher) {
        hasher.combine(houseNo)
    }
}