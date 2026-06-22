//
// Selects the appropriate locator for Sun, Moon, Lagna, or other planets.

import Foundation

public struct PlanetLocationScrubber: TransitMoving {
    public let searchBody: GrahaId
    public var transitPoint: Degree
    public var startOfDayUT: (Double) -> Double
    public let stateAt: EphemerisSearch.BodyStateAt
    public private(set) var lastResult: TransitLocationResult?

    public var resultFound: Bool { lastResult != nil }

    public init(searchBody: GrahaId,
                transitPoint: Degree,
                stateAt: @escaping EphemerisSearch.BodyStateAt,
                startOfDayUT: @escaping (Double) -> Double = { floor($0) }) {
        self.searchBody = searchBody
        self.transitPoint = transitPoint
        self.stateAt = stateAt
        self.startOfDayUT = startOfDayUT
    }

    public init(searchBody: GrahaId,
                transitPoint: Degree,
                context: any Context) {
        let ephemeris = context.siderealEphemeris
        self.init(searchBody: searchBody,
                  transitPoint: transitPoint,
                  stateAt: EphemerisSearch.bodyState(context: context),
                  startOfDayUT: { ut in
                      let moment = ephemeris.momentFromJulianDay(ut, at: context.place)
                      return ephemeris.julianDayUT(moment.getMidnightMoment())
                  })
    }

    public mutating func moveNext(from startUT: Double) -> TransitLocationResult {
        let locator = TransitLocator(mover: EphemerisSearch.mover(for: searchBody, stateAt: stateAt))
        let result: TransitLocationResult

        switch searchBody {
        case .sun:
            result = locator.directTransit(from: startUT,
                                           target: transitPoint,
                                           approxDirectSpeed: TransitApproximation.approxDirectSpeed_ForSun)
        case .moon:
            result = locator.directTransit(from: startUT,
                                           target: transitPoint,
                                           approxDirectSpeed: TransitApproximation.approxDirectSpeed_ForMoon)
        case .lagna:
            result = locator.dailyTransit(from: startOfDayUT(startUT), target: transitPoint)
        default:
            result = locator.nonlinearTransit(from: startUT, target: transitPoint)
        }

        lastResult = result
        return result
    }
}
