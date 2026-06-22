//
// Finds when a planet transits a target longitude, correctly handling retrograde
// motion (a planet may cross a point three times around a retrograde loop). 

import Foundation

/// Locates transit times for a single moving body. Construct with a closure that
/// yields the body's `BodyState` at any UT (in days).
public struct PlanetMover {

 /// The body's state at a given UT (in days).
    public let state: (Double) -> BodyState

    public init(state: @escaping (Double) -> BodyState) {
        self.state = state
    }

    private func longitude(at ut: Double) -> Degree { state(ut).longitude }
    private func speed(at ut: Double) -> Double { state(ut).numericSpeed }

 // MARK: - Linear (direct-motion) transit

 /// The UT at which the body, assumed in direct motion, reaches `target`.
    public func linearSearch(from approxUT: Double, target: Degree) -> Double {
        EphemerisSearch.crossing(near: approxUT, target: target, longitude: longitude(at:))
    }

 // MARK: - Retrograde-aware transit

 /// The UT at which the body reaches `target`, accounting for stations and
 /// retrograde motion. Walks forward in day-blocks, splitting a day at a
 /// station when the speed changes sign, then refines the motion-consistent
 /// segment that brackets the target.
    public func nonLinearSearch(from startUT: Double, target: Degree) -> Double {
        var current = startUT

        while true {
            let next = current + 1.0
            let speedCurrent = speed(at: current)
            let speedNext = speed(at: next)
            let lonCurrent = longitude(at: current)
            let lonNext = longitude(at: next)

            if speedCurrent >= 0 && speedNext < 0 {
                let station = stationWithinDay(start: current, end: next)
                if let found = transitInSegment(start: current, end: station, target: target, isRetrograde: false) {
                    return found
                }
                if let found = transitInSegment(start: station, end: next, target: target, isRetrograde: true) {
                    return found
                }
            } else if speedCurrent < 0 && speedNext >= 0 {
                let station = stationWithinDay(start: current, end: next)
                if let found = transitInSegment(start: current, end: station, target: target, isRetrograde: true) {
                    return found
                }
                if let found = transitInSegment(start: station, end: next, target: target, isRetrograde: false) {
                    return found
                }
            } else {
                let isRetrograde = speedCurrent < 0 && speedNext < 0
                let containsTarget = isRetrograde
                    ? target.isBetween(start: lonNext, end: lonCurrent)
                    : target.isBetween(start: lonCurrent, end: lonNext)

                if containsTarget {
                    return isRetrograde
                        ? EphemerisSearch.refineRetrograde(start: current, end: next, target: target, longitude: longitude(at:))
                        : EphemerisSearch.refine(start: current, end: next, target: target, longitude: longitude(at:))
                }
            }

            current = next
        }
    }

 // MARK: - Station finding

 /// Advances from `startUT` to the next station (where motion reverses),
 /// reporting via `becomesDirect` whether the body turns direct (was
 /// retrograde) or retrograde (was direct). 
    func forwardToStation(from startUT: Double, becomesDirect: inout Bool) -> Double {
        let step = 1.0
        let startState = state(startUT)

        if startState.numericSpeed >= 0 {
            becomesDirect = false
            var lower = startUT
            var higher = startUT
            while true {
                lower = higher
                higher = lower + step
                let speedLow = speed(at: lower)
                let speedHigh = speed(at: higher)
                if speedLow > 0 && speedHigh < 0 { break }
                if speedLow < 0 && speedHigh < 0 {
                    return forwardToStation(from: lower, becomesDirect: &becomesDirect)
                }
            }
            return stationWithinDay(start: lower, end: higher)
        } else {
            becomesDirect = true
            var lower = startUT
            var higher = startUT
            while true {
                lower = higher
                higher = lower + step
                let speedLow = speed(at: lower)
                let speedHigh = speed(at: higher)
                if speedLow < 0 && speedHigh >= 0 { break }
                if speedLow > 0 && speedHigh > 0 {
                    return forwardToStation(from: lower, becomesDirect: &becomesDirect)
                }
            }
            return stationWithinDay(start: lower, end: higher)
        }
    }

 /// Binary-searches the exact station instant within a one-day bracket where
 /// speed changes sign. 
    func stationWithinDay(start: Double, end: Double) -> Double {
        if abs(end - start) < JulianDayDuration.seconds(1.0 / 60.0) {
            return start
        }

        let middle = (start + end) / 2.0
        let speedStart = speed(at: start)
        let speedEnd = speed(at: end)
        let speedMiddle = speed(at: middle)

        if speedStart > 0 && speedEnd < 0 {
            return speedMiddle > 0
                ? stationWithinDay(start: middle, end: end)
                : stationWithinDay(start: start, end: middle)
        }

        if speedStart < 0 && speedEnd > 0 {
            return speedMiddle < 0
                ? stationWithinDay(start: middle, end: end)
                : stationWithinDay(start: start, end: middle)
        }

        if speedStart == 0 { return start }
        return end
    }

    private func transitInSegment(start: Double, end: Double, target: Degree, isRetrograde: Bool) -> Double? {
        guard end - start >= JulianDayDuration.oneSecond else { return nil }

        let startLongitude = longitude(at: start)
        let endLongitude = longitude(at: end)
        let containsTarget = isRetrograde
            ? target.isBetween(start: endLongitude, end: startLongitude)
            : target.isBetween(start: startLongitude, end: endLongitude)

        guard containsTarget else { return nil }

        return isRetrograde
            ? EphemerisSearch.refineRetrograde(start: start, end: end, target: target, longitude: longitude(at:))
            : EphemerisSearch.refine(start: start, end: end, target: target, longitude: longitude(at:))
    }

 /// Steps in whole days to bracket the closest transit of `target`. 
    public func closestTransitDay(near ut: Double, target: Degree) -> Double {
        var ut = ut
        var lon = longitude(at: ut)

        while lon.isLessThan(target) {
            ut += 1
            lon = longitude(at: ut)
        }
        while target.isLessThan(lon) {
            ut -= 1
            lon = longitude(at: ut)
        }
        return ut
    }
}
