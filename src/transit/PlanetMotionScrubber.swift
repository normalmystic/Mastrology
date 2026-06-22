// Thin stateful facade over `PlanetMover.forwardToStation`, preserving the "last result" and `BecomesDirect` surface.

public struct PlanetStationResult {
    public let foundUT: Double
    public let becomesDirect: Bool

    public init(foundUT: Double, becomesDirect: Bool) {
        self.foundUT = foundUT
        self.becomesDirect = becomesDirect
    }
}

public struct PlanetMotionScrubber: TransitMoving {
    public let searchBody: GrahaId
    public let stateAt: EphemerisSearch.BodyStateAt
    public private(set) var lastResult: PlanetStationResult?

    public var becomesDirect: Bool {
        lastResult?.becomesDirect ?? false
    }

    public init(searchBody: GrahaId, stateAt: @escaping EphemerisSearch.BodyStateAt) {
        self.searchBody = searchBody
        self.stateAt = stateAt
    }

    public init(searchBody: GrahaId, context: any Context) {
        self.init(searchBody: searchBody,
                  stateAt: EphemerisSearch.bodyState(context: context))
    }

 /// station (where motion reverses)
    public mutating func moveNext(from startUT: Double) -> PlanetStationResult {
        let result = nextStation(from: startUT)
        lastResult = result
        return result
    }

    private func nextStation(from startUT: Double) -> PlanetStationResult {
        var becomesDirect = false
        let foundUT = EphemerisSearch.mover(for: searchBody, stateAt: stateAt)
            .forwardToStation(from: startUT, becomesDirect: &becomesDirect)
        return PlanetStationResult(foundUT: foundUT, becomesDirect: becomesDirect)
    }
}
