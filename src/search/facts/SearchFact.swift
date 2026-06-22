// The clean replacement for the reference FactBase/VedicFact hierarchy. A fact is a pure
// function of the built chart: it never mutates anything, and negation lives in the AST
// (`.not`), not inside the fact. Every fact also scores its own closeness and declares
// the chart data it needs.

/// A detailed record of how one fact evaluated against a chart.
public struct FactTrace: Sendable, Equatable {
 /// Human-readable subject (e.g. "Moon @ 12°34' Aries (★ Bharani, house 5)").
    public var subject: String
 /// The predicate verb (e.g. "in sign", "is exalted", "aspects").
    public var predicate: String
 /// What the predicate required (e.g. "Aries").
    public var expected: String
 /// What the chart actually showed (e.g. "Taurus").
    public var observed: String
 /// Whether the (un-negated) fact matched.
    public var matched: Bool
 /// Which chart the subject was read from.
    public var source: ChartSource
 /// The fact's closeness reading, if any.
    public var closeness: Closeness?
 /// One-line explanation.
    public var explanation: String

    public init(
        subject: String = "",
        predicate: String = "",
        expected: String = "",
        observed: String = "",
        matched: Bool = false,
        source: ChartSource = .transit,
        closeness: Closeness? = nil,
        explanation: String = ""
    ) {
        self.subject = subject
        self.predicate = predicate
        self.expected = expected
        self.observed = observed
        self.matched = matched
        self.source = source
        self.closeness = closeness
        self.explanation = explanation
    }
}

/// The result of evaluating a fact.
public struct FactOutcome: Sendable, Equatable {
    public var matched: Bool
    public var message: String
    public var trace: FactTrace

    public init(matched: Bool, message: String, trace: FactTrace) {
        self.matched = matched
        self.message = message
        self.trace = trace
    }
}

/// A single, atomic search predicate.
public protocol SearchFact: Sendable {
 /// Canonical text form (natural spaced syntax), e.g. "moon in aries".
    var description: String { get }
 /// Stable key identifying the predicate kind, used for closeness weighting.
    var kindKey: String { get }
 /// The chart data this fact references.
    var requirements: ChartRequirements { get }

 /// Evaluate the (un-negated) fact against the chart.
    func evaluate(_ ctx: SearchContext) -> FactOutcome

 /// Score how exact/strong the match is. Binary facts return `Closeness.binary`.
    func closeness(_ ctx: SearchContext) -> Closeness?

 /// An analytic plan that jumps to event instants, if this fact supports one.
    func analyticPlan(_ ctx: SearchContext) -> AnalyticPlan?
}

public extension SearchFact {
    func analyticPlan(_ ctx: SearchContext) -> AnalyticPlan? { nil }

 /// Default closeness: binary off the evaluation result.
    func closeness(_ ctx: SearchContext) -> Closeness? {
        Closeness.binary(evaluate(ctx).matched)
    }
}
