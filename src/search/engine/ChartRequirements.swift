// ChartRequirements is derived from the parsed query so the engine can build only the
// chart data each step actually needs (the lightweight-chart optimisation), instead of
// the full VedicCalc.generate pipeline on every step.

public struct ChartRequirements: Sendable, Equatable {
 /// Specific grahas referenced by the query (subjects + operands).
    public var bodies: Set<GrahaId>
 /// Whole-sign house assignment is referenced (e.g. `in 5`, `from <planet>`).
    public var needsHouses: Bool
 /// Body speeds are referenced (retrograde / speed predicates, applying/separating closeness).
    public var needsSpeeds: Bool
 /// Divisional charts referenced by scope prefixes (`in D9`, `in navamsa`).
    public var divisional: Set<DivisionalChartKind>
 /// Panchang elements referenced (tithi/yoga/karana).
    public var needsPanchang: Bool
 /// Sunrise-relative data referenced (horai/kala/day/daytime).
    public var needsSunrise: Bool
 /// A fixed natal chart is referenced (transit-to-natal).
    public var needsNatal: Bool
 /// The query touches data the lightweight builder cannot supply — fall back to full generate.
    public var needsFullChart: Bool
 /// A fact requires a specific astrology system's chart (e.g. KP for sub-lords /
 /// significators). `nil` means the fact is system-neutral and runs in whatever
 /// system the options select. The builder uses `requiredSystem ?? options.system`.
    public var requiredSystem: AstroSystem?

    public init(
        bodies: Set<GrahaId> = [],
        needsHouses: Bool = false,
        needsSpeeds: Bool = false,
        divisional: Set<DivisionalChartKind> = [],
        needsPanchang: Bool = false,
        needsSunrise: Bool = false,
        needsNatal: Bool = false,
        needsFullChart: Bool = false,
        requiredSystem: AstroSystem? = nil
    ) {
        self.bodies = bodies
        self.needsHouses = needsHouses
        self.needsSpeeds = needsSpeeds
        self.divisional = divisional
        self.needsPanchang = needsPanchang
        self.needsSunrise = needsSunrise
        self.needsNatal = needsNatal
        self.needsFullChart = needsFullChart
        self.requiredSystem = requiredSystem
    }

    public static let empty = ChartRequirements()

    public func union(_ other: ChartRequirements) -> ChartRequirements {
        ChartRequirements(
            bodies: bodies.union(other.bodies),
            needsHouses: needsHouses || other.needsHouses,
            needsSpeeds: needsSpeeds || other.needsSpeeds,
            divisional: divisional.union(other.divisional),
            needsPanchang: needsPanchang || other.needsPanchang,
            needsSunrise: needsSunrise || other.needsSunrise,
            needsNatal: needsNatal || other.needsNatal,
            needsFullChart: needsFullChart || other.needsFullChart,
            requiredSystem: AstroSystem.dominant(requiredSystem, other.requiredSystem)
        )
    }

    public static func | (lhs: ChartRequirements, rhs: ChartRequirements) -> ChartRequirements {
        lhs.union(rhs)
    }

    public mutating func formUnion(_ other: ChartRequirements) {
        self = union(other)
    }
}
