import Foundation

public struct DegreeRange: CustomStringConvertible, Sendable {
    let lowerBound: Double
    let size: Double
    let upperBound: Double
    let midValue: Double

    public var description: String { "[\(lowerBound), \(upperBound))" }

    public init(lowerBound: Double, size: Double) {
        self.lowerBound = lowerBound
        self.size = size
        self.midValue = (lowerBound + size/2).truncatingRemainder(dividingBy: 360)
        self.upperBound = (lowerBound + size).truncatingRemainder(dividingBy: 360)
    }
    
    public func contains(_ degree: Degree) -> Bool {
        return contains(degree.value)
    }

    public func contains(_ degree: Double) -> Bool {
        if lowerBound < upperBound { return (lowerBound <= degree) && (degree < upperBound) }
        else { return (degree >= lowerBound) || (degree < upperBound) }
    }
    
 //public func inverted() -> DegreeRange { DegreeRange(lowerBound: upperBound, size: 360 - size) }
}