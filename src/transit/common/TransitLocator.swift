
public struct TransitLocationResult {
    public let foundUT: Double
    public let foundLongitude: Degree

    public init(foundUT: Double, foundLongitude: Degree) {
        self.foundUT = foundUT
        self.foundLongitude = foundLongitude
    }
}

public enum TransitApproximation {
    public static let approxDirectSpeed_ForSun = 365.2425
    public static let approxDirectSpeed_ForMoon = 28.0
}

public struct TransitLocator {
    public let mover: PlanetMover

    public init(mover: PlanetMover) {
        self.mover = mover
    }

    public func directTransit(from startUT: Double,
                              target: Degree,
                              approxDirectSpeed: Double) -> TransitLocationResult {
        let current = mover.state(startUT).longitude
        let approximateOffset = target.sub(current).value / 360.0 * approxDirectSpeed
        let foundUT = mover.linearSearch(from: startUT + approximateOffset, target: target)
        return TransitLocationResult(foundUT: foundUT, foundLongitude: mover.state(foundUT).longitude)
    }

    public func nonlinearTransit(from startUT: Double, target: Degree) -> TransitLocationResult {
        let foundUT = mover.nonLinearSearch(from: startUT, target: target)
        return TransitLocationResult(foundUT: foundUT, foundLongitude: mover.state(foundUT).longitude)
    }

    public func dailyTransit(from startOfDayUT: Double, target: Degree) -> TransitLocationResult {
        let foundUT = EphemerisSearch.refine(start: startOfDayUT,
                                             end: startOfDayUT + 1.0,
                                             target: target,
                                             longitude: { mover.state($0).longitude })
        return TransitLocationResult(foundUT: foundUT, foundLongitude: mover.state(foundUT).longitude)
    }
}
