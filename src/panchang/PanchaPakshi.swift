public enum PanchaPakshiBird: Int, CaseIterable, Sendable, Equatable {
    case vulture = 1
    case owl
    case crow
    case cock
    case peacock
}

public enum PanchaPakshiActivity: Int, CaseIterable, Sendable, Equatable {
    case ruling = 1
    case eating
    case walking
    case sleeping
    case dying
}

public struct PanchaPakshiPeriod: Sendable {
    public let window: PanchangTimeWindow
    public let bird: PanchaPakshiBird
    public let activity: PanchaPakshiActivity

    public init(window: PanchangTimeWindow, bird: PanchaPakshiBird, activity: PanchaPakshiActivity) {
        self.window = window
        self.bird = bird
        self.activity = activity
    }
}

public struct PanchaPakshiTimeline {
    public let moment: Moment
    public let context: any Context
    public let birthStar: Nakshatra27.Name

    public init(moment: Moment, context: any Context, birthStar: Nakshatra27.Name) {
        precondition((1...Self.starBirds.count).contains(birthStar.rawValue), "birthStar must be one of the 27 nakshatras")
        self.moment = moment
        self.context = context
        self.birthStar = birthStar
    }

    public func mainBird() -> PanchaPakshiBird {
        let sun = Degree(pos: context.siderealEphemeris.position(for: .sun, at: moment))
        let moon = Degree(pos: context.siderealEphemeris.position(for: .moon, at: moment))
        let tithi = Tithi(sun: sun, moon: moon)
        let starNumber = birthStar.rawValue
        return Self.starBirds[starNumber - 1].bird(forTithiNumber: tithi.number)
    }

    public func periods() -> [PanchaPakshiPeriod] {
        let bird = mainBird()
        let calendar = Panchang(moment: moment, context: context)
        let windows = calendar.fifteenMuhurtas()
        return windows.enumerated().map { index, window in
            let activity = PanchaPakshiActivity(rawValue: index % 5 + 1) ?? .ruling
            return PanchaPakshiPeriod(window: window, bird: bird, activity: activity)
        }
    }

    private struct StarBirds: Sendable {
        let shuklaPaksha: PanchaPakshiBird
        let krishnaPaksha: PanchaPakshiBird

        func bird(forTithiNumber tithiNumber: Int) -> PanchaPakshiBird {
            tithiNumber <= 15 ? shuklaPaksha : krishnaPaksha
        }
    }

    private static let starBirds: [StarBirds] =
        Array(repeating: StarBirds(shuklaPaksha: .vulture, krishnaPaksha: .peacock), count: 5)
        + Array(repeating: StarBirds(shuklaPaksha: .owl, krishnaPaksha: .cock), count: 6)
        + Array(repeating: StarBirds(shuklaPaksha: .crow, krishnaPaksha: .crow), count: 5)
        + Array(repeating: StarBirds(shuklaPaksha: .cock, krishnaPaksha: .owl), count: 5)
        + Array(repeating: StarBirds(shuklaPaksha: .peacock, krishnaPaksha: .vulture), count: 6)
}
