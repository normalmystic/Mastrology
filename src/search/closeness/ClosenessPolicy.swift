// How per-fact closeness scores combine up the AST, plus per-fact weighting.

public struct ClosenessPolicy: Sendable, Equatable {
 /// How an `and` node folds its children's closeness.
    public enum Combiner: String, Sendable, Equatable {
 /// Weakest clause wins — a chain is only as strong as its loosest link.
        case min
 /// Weighted average of clause closeness.
        case weightedAverage
 /// Product of clause closeness (strongly penalises any loose clause).
        case product
    }

    public var combiner: Combiner
 /// Optional per-fact-kind weight (keyed by `SearchFact.kindKey`); default weight is 1.
    public var weights: [String: Double]

    public init(combiner: Combiner = .min, weights: [String: Double] = [:]) {
        self.combiner = combiner
        self.weights = weights
    }

    public static let `default` = ClosenessPolicy()

    public func weight(for kindKey: String) -> Double {
        weights[kindKey] ?? 1.0
    }
}
