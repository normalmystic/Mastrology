//
// Tracks the next panchang boundary from longitude functions supplied by the
// caller. 

import Foundation

public struct PanchangTransitTracker: TransitMoving {
    public enum Movement: Sendable {
        case tithi
        case karana
        case yoga
        case nakshatra
    }

    public enum Boundary {
        case tithi(TransitBoundaryResult<Tithi>)
        case karana(TransitBoundaryResult<Karana>)
        case yoga(TransitBoundaryResult<PanchangYoga>)
        case nakshatra(TransitBoundaryResult<Nakshatra27>)

        public var foundUT: Double {
            switch self {
            case .tithi(let result): return result.foundUT
            case .karana(let result): return result.foundUT
            case .yoga(let result): return result.foundUT
            case .nakshatra(let result): return result.foundUT
            }
        }

        public var targetLongitude: Degree {
            switch self {
            case .tithi(let result): return result.targetLongitude
            case .karana(let result): return result.targetLongitude
            case .yoga(let result): return result.targetLongitude
            case .nakshatra(let result): return result.targetLongitude
            }
        }
    }

    public typealias LongitudeAt = (Double) -> Degree
    public typealias Result = Boundary?

    public var movement: Movement
    public let longitude: LongitudeAt

    public init(movement: Movement, longitude: @escaping LongitudeAt) {
        self.movement = movement
        self.longitude = longitude
    }

    public init(movement: Movement, context: any Context) {
        let longitude: LongitudeAt
        switch movement {
        case .tithi, .karana:
            longitude = Self.tithiLongitude(context: context)
        case .yoga:
            longitude = Self.yogaLongitude(context: context)
        case .nakshatra:
            longitude = EphemerisSearch.moonLongitude(context: context)
        }
        self.init(movement: movement, longitude: longitude)
    }

    public mutating func moveNext(from startUT: Double) -> Result {
        switch movement {
        case .tithi:
            return .tithi(Self.nextTithi(from: startUT, relativeLongitude: longitude))
        case .karana:
            return Self.nextKarana(from: startUT, relativeLongitude: longitude).map(Boundary.karana)
        case .yoga:
            return Self.nextYoga(from: startUT, yogaLongitude: longitude).map(Boundary.yoga)
        case .nakshatra:
            return Self.nextNakshatra(from: startUT, moonLongitude: longitude).map(Boundary.nakshatra)
        }
    }

    public static func tithiLongitude(sun: Degree, moon: Degree) -> Degree {
        moon.sub(sun)
    }

    public static func yogaLongitude(sun: Degree, moon: Degree) -> Degree {
        moon.add(sun)
    }

    public static func tithiLongitude(sunAt: @escaping LongitudeAt,
                                      moonAt: @escaping LongitudeAt) -> LongitudeAt {
        { ut in tithiLongitude(sun: sunAt(ut), moon: moonAt(ut)) }
    }

    public static func yogaLongitude(sunAt: @escaping LongitudeAt,
                                     moonAt: @escaping LongitudeAt) -> LongitudeAt {
        { ut in yogaLongitude(sun: sunAt(ut), moon: moonAt(ut)) }
    }

    public static func tithiLongitude(context: any Context) -> LongitudeAt {
        tithiLongitude(sunAt: EphemerisSearch.sunLongitude(context: context),
                       moonAt: EphemerisSearch.moonLongitude(context: context))
    }

    public static func yogaLongitude(context: any Context) -> LongitudeAt {
        yogaLongitude(sunAt: EphemerisSearch.sunLongitude(context: context),
                      moonAt: EphemerisSearch.moonLongitude(context: context))
    }

    public static func tithi(at ut: Double, context: any Context) -> Tithi {
        Tithi(number: number(at: tithiLongitude(context: context)(ut), count: 30))
    }

 ///
 /// The source always searches for the next tithi boundary inside the next day;
 /// it does not guard on `tithi_start != tithi_end`, so this port preserves
 /// that behaviour.
    public static func nextTithi(from startUT: Double,
                                 relativeLongitude: LongitudeAt) -> TransitBoundaryResult<Tithi> {
        let current = number(at: relativeLongitude(startUT), count: 30)
        let next = nextNumber(after: current, count: 30)
        let target = boundaryLongitude(for: next, count: 30)
        let foundUT = EphemerisSearch.refine(start: startUT,
                                             end: startUT + 1.0,
                                             target: target,
                                             longitude: relativeLongitude)
        return TransitBoundaryResult(foundUT: foundUT,
                                     value: Tithi(number: next),
                                     targetLongitude: target)
    }

    public static func nextKarana(from startUT: Double,
                                  relativeLongitude: LongitudeAt) -> TransitBoundaryResult<Karana>? {
        nextBoundary(from: startUT,
                     longitude: relativeLongitude,
                     count: 60,
                     makeValue: Karana.init(number:))
    }

    public static func nextYoga(from startUT: Double,
                                yogaLongitude: LongitudeAt) -> TransitBoundaryResult<PanchangYoga>? {
        nextBoundary(from: startUT,
                     longitude: yogaLongitude,
                     count: 27,
                     makeValue: PanchangYoga.init(number:))
    }

    public static func nextNakshatra(from startUT: Double,
                                     moonLongitude: LongitudeAt) -> TransitBoundaryResult<Nakshatra27>? {
        nextBoundary(from: startUT,
                     longitude: moonLongitude,
                     count: 27,
                     makeValue: { Nakshatra27($0) })
    }

    private static func nextBoundary<Value>(from startUT: Double,
                                            longitude: LongitudeAt,
                                            count: Int,
                                            makeValue: (Int) -> Value) -> TransitBoundaryResult<Value>? {
        let endUT = startUT + 1.0
        let current = number(at: longitude(startUT), count: count)
        let end = number(at: longitude(endUT), count: count)
        guard current != end else { return nil }

        let next = nextNumber(after: current, count: count)
        let target = boundaryLongitude(for: next, count: count)
        let foundUT = EphemerisSearch.refine(start: startUT,
                                             end: endUT,
                                             target: target,
                                             longitude: longitude)
        return TransitBoundaryResult(foundUT: foundUT,
                                     value: makeValue(next),
                                     targetLongitude: target)
    }

    private static func number(at longitude: Degree, count: Int) -> Int {
        let width = 360.0 / Double(count)
        let raw = Int(floor(longitude.value / width)) + 1
        return FixNumber.withinRange(raw, lower: 1, upper: count)
    }

    private static func nextNumber(after number: Int, count: Int) -> Int {
        FixNumber.withinRange(number + 1, lower: 1, upper: count)
    }

    private static func boundaryLongitude(for number: Int, count: Int) -> Degree {
        Degree(Double(number - 1) * 360.0 / Double(count))
    }
}
