// A generic, lorded arc of the zodiac (not a sign or nakshatra) used for transit
// tracking and proportional subdivision. The Swift `ZodiacRegion` name is a
// display protocol, so this value type is introduced as `ZodiacSpan`.
//
// `Degree` already replicates Reference `Longitude` arithmetic (normalisation to
// [0°, 360°) and wrap-aware add/sub), so span lengths across the 360°/0° seam
// come out correct without special-casing.

import Foundation

/// A lorded arc of the zodiac, directed from ``start`` to ``end``.
public struct ZodiacSpan: Sendable {
 /// 1-based index of this span within its containing series (e.g. KP sub number).
    public var number: Int

 /// The ruling graha of this span.
    public var lord: GrahaId

    public let start: Degree
    public let end: Degree

 /// Angular width in degrees, measured ``start`` → ``end`` with 360° wrap.
    public var length: Double { end.sub(start).value }

 /// Midpoint of the span. // from the reference ZodiacRegionLength.Mid
    public var mid: Degree { start.add(length / 2.0) }

 /// Creates a span starting at `start` and extending `length` degrees forward.
    public init(number: Int, start: Double, length: Double, lord: GrahaId = .unknown) {
        self.number = number
        self.lord = lord
        let startDegree = Degree(start)
        self.start = startDegree
        self.end = startDegree.add(length)
    }

 /// Creates a span with explicit, directed endpoints (no reordering).
    private init(number: Int, lord: GrahaId, start: Degree, end: Degree) {
        self.number = number
        self.lord = lord
        self.start = start
        self.end = end
    }

 // MARK: - Sign-boundary splitting

 /// Whether the span straddles a sign boundary (and so must be split for
 /// per-sign transit work). A span ending exactly on a cusp does not count.
    public func crossesDifferentSigns() -> Bool {
        if end.isZodiacSignBase() { return false }
        return start.toZodiacSignNumber() != end.toZodiacSignNumber()
    }

 /// The leading sub-span from ``start`` up to the end-sign's cusp.
    public func regionTillSignEnd() -> ZodiacSpan {
        let signCusp = Degree(end.toZodiacSignBase())
        return ZodiacSpan(number: number, lord: lord, start: start, end: signCusp)
    }

 /// The trailing sub-span from the end-sign's cusp to ``end``.
    public func regionAfterSignEnd() -> ZodiacSpan {
        let signCusp = Degree(end.toZodiacSignBase())
        return ZodiacSpan(number: number, lord: lord, start: signCusp, end: end)
    }

 // MARK: - Containment

 /// Whether `longitude` falls within `[start, end)`, comparing on the circle so
 /// spans straddling the 360°/0° seam behave correctly.
    public func contains(_ longitude: Degree) -> Bool {
        Self.isGreaterThanOrEqual(longitude.value, start.value)
            && Self.isLessThan(longitude.value, end.value)
    }

 // from the reference Longitude.isLessThan / isGreaterThan wrap adjustment
    private static func wrapAdjusted(_ a: Double, _ b: Double) -> (Double, Double) {
        var a = a, b = b
        if abs(a - b) > 180 {
            if a < 180 && b > 180 { a += 360 }
            if b < 180 && a > 180 { b += 360 }
        }
        return (a, b)
    }

    private static func isEqual(_ a: Double, _ b: Double) -> Bool { abs(a - b) <= .ulpOfOne }

    private static func isGreaterThanOrEqual(_ a: Double, _ b: Double) -> Bool {
        let (x, y) = wrapAdjusted(a, b)
        return x > y || isEqual(a, b)
    }

    private static func isLessThanOrEqual(_ a: Double, _ b: Double) -> Bool {
        let (x, y) = wrapAdjusted(a, b)
        return x < y || isEqual(a, b)
    }

    private static func isLessThan(_ a: Double, _ b: Double) -> Bool {
        let (x, y) = wrapAdjusted(a, b)
        return x < y
    }
}
