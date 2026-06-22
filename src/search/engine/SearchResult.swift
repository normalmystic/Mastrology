// One matched time interval: the range it covers, a human message, the expression trace
// that explains why it matched, closeness-over-time, boundary reasons, and a rank index.

public struct SearchResult: Sendable {
 /// The contiguous interval over which the expression matched.
    public var start: Moment
    public var end: Moment
 /// Human-readable summary message (from the matched clause(s)).
    public var message: String
 /// The trace tree captured at the peak (tightest) moment.
    public var trace: ExpressionTrace?
 /// Closeness over the range (peak / average / endpoints).
    public var closeness: ResultCloseness?
 /// Why matching started at `start` (e.g. "Moon entered Aries").
    public var startReason: String?
 /// Why matching ended at `end` (e.g. "Moon left Aries → Taurus").
    public var endReason: String?
 /// 1-based rank index after sorting.
    public var rank: Int

    public init(
        start: Moment,
        end: Moment,
        message: String,
        trace: ExpressionTrace? = nil,
        closeness: ResultCloseness? = nil,
        startReason: String? = nil,
        endReason: String? = nil,
        rank: Int = 0
    ) {
        self.start = start
        self.end = end
        self.message = message
        self.trace = trace
        self.closeness = closeness
        self.startReason = startReason
        self.endReason = endReason
        self.rank = rank
    }

 /// Duration in Julian days (approximate, from the underlying moments).
    public var durationDays: Double {
        end.timeIntervalSince(start) / 86_400.0
    }
}
