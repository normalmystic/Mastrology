import Foundation

public enum Numeric {
    static let epsilon = 0.000000000000001; // a precision to account for Double-storage rounding error

    static func GetMeaningfulRoundedNumber(_ d: Double) -> Double
    {
        return roundToPlaces(d,places: 8);
    }

    static func roundToPlaces(_ d: Double, places:Int) -> Double {
        let divisor = pow(10.0, Double(places))
        return round(d * divisor) / divisor
    }
}

public extension Double {
    func rounded(toPlaces places: Int) -> Double {
        let factor = pow(10.0, Double(places))
        return (self * factor).rounded() / factor
    }
}