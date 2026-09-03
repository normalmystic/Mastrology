import Foundation

/// A Julian Day number used as a cusp/boundary value in ephemeris and panchang
/// calculations. Wraps the raw `Double` to make cusp APIs self-documenting.
public struct JulianDay: Sendable, Equatable, Comparable, Hashable, CustomStringConvertible {
    public let value: Double

    public init(_ value: Double) {
        self.value = value
    }

    public var description: String { String(value) }

    public static func < (lhs: JulianDay, rhs: JulianDay) -> Bool {
        lhs.value < rhs.value
    }

    public static func + (lhs: JulianDay, rhs: Double) -> JulianDay {
        JulianDay(lhs.value + rhs)
    }

    public static func - (lhs: JulianDay, rhs: Double) -> JulianDay {
        JulianDay(lhs.value - rhs)
    }

    public static func / (lhs: JulianDay, rhs: Double) -> JulianDay {
        JulianDay(lhs.value / rhs)
    }

    /// Golden-parity projection: raw `[Double]` from `[JulianDay]`.
    public static func asDoubleArray(_ values: [JulianDay]) -> [Double] {
        values.map(\.value)
    }
}
