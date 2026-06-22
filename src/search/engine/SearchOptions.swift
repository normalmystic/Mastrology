// Configuration for a search run.

import Foundation

/// Which execution strategy to use.
public enum SearchMode: String, Sendable, Equatable {
 /// Brute-force step the range, build a chart per step, evaluate the AST.
    case scan
 /// Jump directly to event instants using the transit scrubbers.
    case analytic
 /// Use analytic when the whole expression is analytically solvable, else scan.
    case auto
}

/// How much trace detail to record.
public enum TraceLevel: Int, Sendable, Equatable, Comparable {
 /// No trace.
    case off = 0
 /// Per-result expression trace + boundary reasons.
    case summary = 1
 /// Adds near-misses for non-matching steps and a full scan log.
    case verbose = 2

    public static func < (lhs: TraceLevel, rhs: TraceLevel) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

/// How results are ordered before being returned.
public enum SearchSort: String, Sendable, Equatable {
    case byTime
    case byPeakCloseness
    case byAverageCloseness
    case byDuration
}

/// Step granularity for scan mode (mirrors `MomentRange.MomentRangeStepType`).
public enum SearchStep: Sendable, Equatable {
    case minutes(Int)
    case hours(Int)
    case days(Int)
    case months(Int)

    var rangeStepType: MomentRange.MomentRangeStepType {
        switch self {
        case .minutes: return .Minutes
        case .hours: return .Hours
        case .days: return .Days
        case .months: return .Months
        }
    }

    var rangeStepValue: Int {
        switch self {
        case .minutes(let v), .hours(let v), .days(let v), .months(let v): return v
        }
    }

 /// Approximate length of one step in Julian days (for peak refinement / min-duration).
    var approximateDays: Double {
        switch self {
        case .minutes(let v): return Double(v) / (24.0 * 60.0)
        case .hours(let v): return Double(v) / 24.0
        case .days(let v): return Double(v)
        case .months(let v): return Double(v) * 30.0
        }
    }
}

public struct SearchOptions: Sendable {
    public var mode: SearchMode
 /// The astrology system charts are built in (Vedic by default). KP-specific facts
 /// (sub-lords, significators, ruling planets) force a KP chart regardless of this.
    public var system: AstroSystem
    public var step: SearchStep
    public var traceLevel: TraceLevel
 /// Default aspect orb (degrees) when a fact does not specify `within N`.
    public var defaultOrb: Double
 /// Minimum result duration (Julian days); shorter coalesced runs are dropped. `nil` = keep all.
    public var minDurationDays: Double?
    public var sort: SearchSort
    public var closenessPolicy: ClosenessPolicy
 /// Parallel scan worker count; 1 = serial.
    public var parallelism: Int

    public init(
        mode: SearchMode = .auto,
        system: AstroSystem = .vedic,
        step: SearchStep = .days(1),
        traceLevel: TraceLevel = .summary,
        defaultOrb: Double = 3.0,
        minDurationDays: Double? = nil,
        sort: SearchSort = .byTime,
        closenessPolicy: ClosenessPolicy = .default,
        parallelism: Int = 1
    ) {
        self.mode = mode
        self.system = system
        self.step = step
        self.traceLevel = traceLevel
        self.defaultOrb = defaultOrb
        self.minDurationDays = minDurationDays
        self.sort = sort
        self.closenessPolicy = closenessPolicy
        self.parallelism = max(1, parallelism)
    }

    public static let `default` = SearchOptions()
}
