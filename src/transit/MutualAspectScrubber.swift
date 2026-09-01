import Foundation

public struct MutualAspectResult: Sendable {
    public let bodyA: GrahaId
    public let bodyB: GrahaId
    public let targetSeparation: Degree
    public let foundUT: Double
    public let bodyALongitude: Degree
    public let bodyBLongitude: Degree

    public init(
        bodyA: GrahaId,
        bodyB: GrahaId,
        targetSeparation: Degree,
        foundUT: Double,
        bodyALongitude: Degree,
        bodyBLongitude: Degree
    ) {
        self.bodyA = bodyA
        self.bodyB = bodyB
        self.targetSeparation = targetSeparation
        self.foundUT = foundUT
        self.bodyALongitude = bodyALongitude
        self.bodyBLongitude = bodyBLongitude
    }
}

public struct MutualAspectScrubber: TransitMoving {
    public let bodyA: GrahaId
    public let bodyB: GrahaId
    public let targetSeparation: Degree
    public let stateAt: EphemerisSearch.BodyStateAt
    public let scanStepDays: Double
    public let maxScanDays: Double

    public private(set) var lastResult: MutualAspectResult?

    public init(
        bodyA: GrahaId,
        bodyB: GrahaId,
        targetSeparation: Degree,
        stateAt: @escaping EphemerisSearch.BodyStateAt,
        scanStepDays: Double = 0.25,
        maxScanDays: Double = 4_000
    ) {
        self.bodyA = bodyA
        self.bodyB = bodyB
        self.targetSeparation = targetSeparation
        self.stateAt = stateAt
        self.scanStepDays = scanStepDays
        self.maxScanDays = maxScanDays
    }

    public init(
        bodyA: GrahaId,
        bodyB: GrahaId,
        targetSeparation: Degree,
        context: any Context,
        scanStepDays: Double = 0.25,
        maxScanDays: Double = 4_000
    ) {
        self.init(
            bodyA: bodyA,
            bodyB: bodyB,
            targetSeparation: targetSeparation,
            stateAt: EphemerisSearch.bodyState(context: context),
            scanStepDays: scanStepDays,
            maxScanDays: maxScanDays
        )
    }

    public mutating func moveNext(from seed: Double) -> MutualAspectResult {
        let foundUT = nextExactAspect(from: seed)
        let result = MutualAspectResult(
            bodyA: bodyA,
            bodyB: bodyB,
            targetSeparation: targetSeparation,
            foundUT: foundUT,
            bodyALongitude: stateAt(bodyA, foundUT).longitude,
            bodyBLongitude: stateAt(bodyB, foundUT).longitude
        )
        lastResult = result
        return result
    }

    private func nextExactAspect(from seed: Double) -> Double {
        var lower = seed
        var lowerError = error(at: lower)
        if abs(lowerError) < 0.000_001 { return lower }

        var elapsed = 0.0
        while elapsed <= maxScanDays {
            let upper = lower + scanStepDays
            let upperError = error(at: upper)
            if bracketed(lowerError, upperError) {
                return refine(start: lower, end: upper)
            }
            lower = upper
            lowerError = upperError
            elapsed += scanStepDays
        }

        return lower
    }

    private func refine(start: Double, end: Double) -> Double {
        if abs(end - start) < JulianDayDuration.oneSecond {
            return abs(error(at: start)) <= abs(error(at: end)) ? start : end
        }

        let middle = (start + end) / 2.0
        let startError = error(at: start)
        let middleError = error(at: middle)

        if bracketed(startError, middleError) {
            return refine(start: start, end: middle)
        }
        return refine(start: middle, end: end)
    }

    private func bracketed(_ lhs: Double, _ rhs: Double) -> Bool {
        if lhs == 0 || rhs == 0 { return true }
        guard abs(lhs - rhs) <= 180.0 else { return false }
        return (lhs < 0 && rhs > 0) || (lhs > 0 && rhs < 0)
    }

    private func error(at ut: Double) -> Double {
        let separation = Self.directedSeparation(
            from: stateAt(bodyA, ut).longitude,
            to: stateAt(bodyB, ut).longitude
        )
        return Self.signedAngularDifference(separation.value, targetSeparation.value)
    }

    public static func directedSeparation(from source: Degree, to target: Degree) -> Degree {
        Degree(target.value - source.value)
    }

    public static func signedAngularDifference(_ value: Double, _ target: Double) -> Double {
        var difference = (value - target).truncatingRemainder(dividingBy: 360.0)
        if difference > 180.0 { difference -= 360.0 }
        if difference < -180.0 { difference += 360.0 }
        return difference
    }
}
