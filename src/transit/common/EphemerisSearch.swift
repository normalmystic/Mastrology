//
// Finds the universal time (UT, in days) at which a body reaches a target
// zodiacal longitude, by combining a day-resolution linear scan with a binary
// refinement. Here the body's longitude is supplied as a closure, so the algorithm is pure 
// and testable without an ephemeris.

import Foundation

public enum EphemerisSearch {

 /// A body's zodiacal longitude at a given UT (in days).
    public typealias LongitudeAt = (Double) -> Degree
    public typealias BodyStateAt = (_ body: GrahaId, _ ut: Double) -> BodyState

 // MARK: - Ephemeris-backed longitude helpers

    public static func sunLongitude(context: any Context) -> LongitudeAt {
        let stateAt = bodyState(context: context)
        return { ut in stateAt(.sun, ut).longitude }
    }

    public static func moonLongitude(context: any Context) -> LongitudeAt {
        let stateAt = bodyState(context: context)
        return { ut in stateAt(.moon, ut).longitude }
    }

    public static func bodyState(context: any Context) -> BodyStateAt {
        bodyState(ephemeris: context.siderealEphemeris, place: context.place)
    }

    public static func bodyState(ephemeris: any Ephemeris, place: Place) -> BodyStateAt {
        { body, ut in bodyState(for: body, at: ut, ephemeris: ephemeris, place: place) }
    }

    public static func bodyState(for body: GrahaId,
                                 at ut: Double,
                                 ephemeris: any Ephemeris,
                                 place: Place) -> BodyState {
        let moment = ephemeris.momentFromJulianDay(ut, at: place)
        let position: Position

        if body == .lagna {
            position = ephemeris.ascendant(at: moment)
        } else {
            position = ephemeris.position(for: ephemerisBody(for: body), at: moment)
        }

        return BodyState(longitude: position.longitude,
                         numericSpeed: position.speedLongitude)
    }

    public static func mover(for body: GrahaId, stateAt: @escaping BodyStateAt) -> PlanetMover {
        PlanetMover { ut in stateAt(body, ut) }
    }

    private static func ephemerisBody(for body: GrahaId) -> EphemerisBodyId {
        let ephemerisBody = body.toEphemerisBody()
        precondition(ephemerisBody != .unknown, "Unsupported transit body: \(body)")
        return ephemerisBody
    }

 // MARK: - Crossing search

 /// The UT at which `longitude` first reaches `target`, searching forward from
 /// `approxUT`. Combines a coarse day scan with a one-second binary refinement.
    public static func crossing(near approxUT: Double, target: Degree, longitude: LongitudeAt) -> Double {
        let dayStart = approachDay(near: approxUT, target: target, longitude: longitude)
        return refine(start: dayStart, end: dayStart + 1.0, target: target, longitude: longitude)
    }

 /// The integer UT day just before the body reaches `target`. 
 /// walk one day at a time until the target is bracketed.
    public static func approachDay(near approxUT: Double, target: Degree, longitude: LongitudeAt) -> Double {
        var ut = floor(approxUT)
        var lon = longitude(ut)

        if lon.isLessThan(target) {
            while lon.isLessThan(target) {
                ut += 1.0
                lon = longitude(ut)
            }
            ut -= 1.0
        } else {
            while !lon.isLessThan(target) {
                ut -= 1.0
                lon = longitude(ut)
            }
        }
        return ut
    }

 /// Binary-refines the crossing time inside `[start, end]` for a body in direct
 /// motion. 
    public static func refine(start: Double, end: Double, target: Degree, longitude: LongitudeAt) -> Double {
        precondition(start <= end, "start UT must be <= end UT")

        if abs(end - start) < JulianDayDuration.oneSecond {
            return longitude(start).isLessThan(target) ? start : end
        }

        let middle = (start + end) / 2.0
        return longitude(middle).isLessThan(target)
            ? refine(start: middle, end: end, target: target, longitude: longitude)
            : refine(start: start, end: middle, target: target, longitude: longitude)
    }

 /// Binary refinement for a body in retrograde motion.
    public static func refineRetrograde(start: Double, end: Double, target: Degree, longitude: LongitudeAt) -> Double {
        precondition(start <= end, "start UT must be <= end UT")

        if abs(end - start) < JulianDayDuration.oneSecond {
            return longitude(start).isLessThan(target) ? end : start
        }

        let middle = (start + end) / 2.0
        return longitude(middle).isLessThan(target)
            ? refineRetrograde(start: start, end: middle, target: target, longitude: longitude)
            : refineRetrograde(start: middle, end: end, target: target, longitude: longitude)
    }
}
