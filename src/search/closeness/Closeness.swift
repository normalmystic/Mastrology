// Closeness is the first-class "how exact / how strong is this match, and which way
// is it trending" measure attached to every fact and aggregated across the query AST.
// `normalized` (0…1, 1 = exact/peak) is the rankable score; `metric` + `unit` keep the
// human-readable raw quantity; `direction` distinguishes a tightening match from a
// loosening one at equal metric.

/// The physical/semantic unit behind a closeness `metric`.
public enum ClosenessUnit: String, Sendable, Equatable {
 /// Orb or angular distance, in degrees.
    case degrees
 /// Fractional depth within a sign (0 = cusp, peak mid-sign).
    case signFraction
 /// Fractional depth within a nakshatra / pada span.
    case nakshatraFraction
 /// Fractional depth within a panchang element span (tithi/yoga/karana).
    case panchangFraction
 /// A speed value, in degrees/day.
    case speed
 /// A count (for aggregate/quantifier facts).
    case count
 /// Distance from a numeric threshold (comparison predicates).
    case threshold
 /// A pure 0…1 score with no external unit.
    case dimensionless
 /// No continuous metric (binary fact).
    case none
}

/// Whether a continuous match is tightening, loosening, or momentarily fixed.
public enum ClosenessTrend: String, Sendable, Equatable {
    case applying
    case separating
    case stationary
}

/// A single closeness reading.
public struct Closeness: Sendable, Equatable {
 /// Rankable score in `0...1` (1 = exact / peak).
    public var normalized: Double
 /// Raw human-readable quantity behind the score (e.g. orb in degrees).
    public var metric: Double
 /// Unit of `metric`.
    public var unit: ClosenessUnit
 /// Applying / separating, where a relative speed is available.
    public var direction: ClosenessTrend?
 /// True when the fact has no continuous metric (closeness is 0 or 1 only).
    public var isBinary: Bool
 /// One-line human explanation (e.g. "orb 0.42°, applying").
    public var explanation: String

    public init(
        normalized: Double,
        metric: Double,
        unit: ClosenessUnit,
        direction: ClosenessTrend? = nil,
        isBinary: Bool = false,
        explanation: String = ""
    ) {
        self.normalized = Self.clamp(normalized)
        self.metric = metric
        self.unit = unit
        self.direction = direction
        self.isBinary = isBinary
        self.explanation = explanation
    }

 /// A binary closeness: 1.0 when matched, 0.0 otherwise.
    public static func binary(_ matched: Bool, explanation: String = "") -> Closeness {
        Closeness(
            normalized: matched ? 1.0 : 0.0,
            metric: matched ? 1.0 : 0.0,
            unit: .none,
            direction: nil,
            isBinary: true,
            explanation: explanation
        )
    }

 /// A continuous closeness derived from an orb and a permitted maximum orb.
 /// `normalized = 1 - min(|orb|, maxOrb) / maxOrb` so the exact angle peaks at 1.
    public static func fromOrb(
        _ orb: Double,
        maxOrb: Double,
        direction: ClosenessTrend? = nil,
        unit: ClosenessUnit = .degrees,
        explanation: String = ""
    ) -> Closeness {
        let absOrb = abs(orb)
        let safeMax = maxOrb <= 0 ? 1 : maxOrb
        let normalized = 1.0 - min(absOrb, safeMax) / safeMax
        return Closeness(
            normalized: normalized,
            metric: absOrb,
            unit: unit,
            direction: direction,
            isBinary: false,
            explanation: explanation
        )
    }

 /// A continuous closeness derived from a depth-from-center fraction where the
 /// center of a zone peaks at 1 and the edges fall to 0.
    public static func fromCenterDepth(
        offset: Double,
        span: Double,
        unit: ClosenessUnit,
        direction: ClosenessTrend? = nil,
        explanation: String = ""
    ) -> Closeness {
        let safeSpan = span <= 0 ? 1 : span
 // 0 at either edge, 1 at the center.
        let center = safeSpan / 2
        let distanceFromCenter = abs(offset - center)
        let normalized = 1.0 - min(distanceFromCenter, center) / center
        return Closeness(
            normalized: normalized,
            metric: offset,
            unit: unit,
            direction: direction,
            isBinary: false,
            explanation: explanation
        )
    }

    public static func clamp(_ value: Double) -> Double {
        if value.isNaN { return 0 }
        return Swift.min(1.0, Swift.max(0.0, value))
    }
}
