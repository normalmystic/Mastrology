import Foundation

public struct Longitude : CustomStringConvertible, Sendable {
    var value: Double = 0

    public private(set) var degree = 0;
    public private(set) var minutes = 0;
    public private(set) var seconds: Int = 0;
    public private(set) var HundrethofSecond: Int = 0;
    public private(set) var polarity: LongitudePolarity = .East

    init(_ value:String) {
        fromString(value)
    }

    init(_ value:Double) {
        fromDouble(value)
    }

    mutating func fromDouble(_ d: Double) {
        self.value = FixNumber.withinRange_ExcludeUpper(d, lower: 0, upper: 360)

        var hms = HMSInfo(self.value)
        hms.roundOffSeconds = true

        self.degree = hms.hour
        self.minutes = hms.minute
        self.seconds = Int(hms.second)

        self.polarity = self.value < 0 ? .West : .East
    }

    @discardableResult
    mutating func fromString(_ s: String) -> Bool {
        let parts = s.split(separator: ".")
        guard let deg = Int(parts[0]) else { return false }

        var d = Double(deg)
        if parts.count > 1, let min = Int(parts[1]) {
            d += Double(min) / 60.0
        }
        if parts.count > 2, let sec = Int(parts[2]) {
            d += Double(sec) / 3600.0
        }

        fromDouble(d + Numeric.epsilon)
        return true
    }

    public var description: String {
		return "longi: \(value)"
	}

    public func formattedDMS() -> String {
        let dir = polarity == .East ? "E" : "W"
        return String(format: "%d %@ %02d' %02d\"", degree, dir, minutes, seconds)
    }

    public enum LongitudePolarity: Sendable {
        case East, //(positive)
             West //(negative)
    }
}