import Foundation

// Typed domain model for divisional chart sign placements.
// Replaces the primitive `[GrahaId: Int]` return type with a self-documenting
// struct. Signs are typed as `ZodiacSign.Name` (1…12 raw values).

public struct DivisionalSignChart: Sendable, Equatable {
    public let chart: DivisionalChart
    public let placements: [GrahaId: ZodiacSign.Name]

    public init(chart: DivisionalChart, placements: [GrahaId: ZodiacSign.Name]) {
        self.chart = chart
        self.placements = placements
    }

    public subscript(_ graha: GrahaId) -> ZodiacSign.Name? {
        placements[graha]
    }

    /// Typed projection: `[GrahaId: ZodiacSign.Name]` keyed by graha.
    public var asObject: [GrahaId: ZodiacSign.Name] {
        placements
    }

    /// Golden-parity projection: `[GrahaId: Int]` keyed by graha, values are
    /// 1-based sign numbers. Use only at wire-format/golden boundaries.
    public var asSignNumbers: [GrahaId: Int] {
        placements.mapValues(\.rawValue)
    }

    public var count: Int { placements.count }
}
