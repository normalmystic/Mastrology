import Testing
@testable import Mastrology

@Suite("Mutual aspect scrubber")
struct MutualAspectScrubberTests {
    @Test func pureScrubberFindsExactSeparation() {
        var scrubber = MutualAspectScrubber(
            bodyA: .saturn,
            bodyB: .mars,
            targetSeparation: Degree(120),
            stateAt: { body, ut in
                switch body {
                case .saturn:
                    return BodyState(longitude: Degree(0), numericSpeed: 0)
                case .mars:
                    return BodyState(longitude: Degree(ut * 10.0), numericSpeed: 10)
                default:
                    return BodyState(longitude: Degree(0), numericSpeed: 0)
                }
            },
            scanStepDays: 1,
            maxScanDays: 20
        )
        let result = scrubber.moveNext(from: 0)
        #expect(abs(result.foundUT - 12.0) < 0.001)
        #expect(abs(MutualAspectScrubber.directedSeparation(from: result.bodyALongitude, to: result.bodyBLongitude).value - 120) < 0.01)
    }

    @Test func coordinatorAcceptsMutualAspectConfiguration() {
        let place = Place("Test", longitude: 0, latitude: 0, timezoneAbbr: "GMT")
        let options = VedicCalculationOptions()
        options.ayanamsaType = .pushyaPaksha
        var coordinator = TransitCoordinator(context: VedicContext(options: options, place: place))
        let start = Moment(2000, 1, 1, 12, 0, 0, place)
        let configured = coordinator.setMutualAspect(.saturn, .mars, targetSeparation: Degree(180), from: start)
        #expect(configured)
        #expect(coordinator.isMoverInitialised)
    }
}
