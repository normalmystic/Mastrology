import Testing
import Foundation
@testable import Mastrology

/// A controllable fact for testing AST closeness aggregation in isolation.
private struct StubFact: SearchFact {
    let id: String
    let isMatch: Bool
    let score: Double
    var description: String { id }
    var factKind: FactKind { .custom("stub.\(id)") }
    var requirements: ChartRequirements { .empty }

    func evaluate(_ ctx: SearchContext) -> FactOutcome {
        FactOutcome(matched: isMatch, message: id,
                    trace: FactTrace(predicate: id, matched: isMatch, closeness: cl))
    }
    func closeness(_ ctx: SearchContext) -> Closeness? { cl }
    private var cl: Closeness {
        Closeness(normalized: score, metric: score, unit: .dimensionless)
    }
}

@Suite("Closeness")
struct ClosenessTests {
    let place = Places.defaultPlace

    private func context() -> SearchContext {
        let moment = Moment(2024, 1, 1, 12, 0, 0, place)
        let chart = VedicChart(VedicCalc().generate(for: moment))
        return SearchContext(transit: chart, moment: moment)
    }

    @Test func orbMonotonicity() {
        let tight = Closeness.fromOrb(0.5, maxOrb: 5)
        let loose = Closeness.fromOrb(2.0, maxOrb: 5)
        #expect(tight.normalized > loose.normalized)
 // Exact angle peaks at 1.
        #expect(Closeness.fromOrb(0, maxOrb: 5).normalized == 1.0)
    }

    @Test func normalizationBounds() {
        #expect(Closeness(normalized: 5, metric: 0, unit: .none).normalized == 1.0)
        #expect(Closeness(normalized: -3, metric: 0, unit: .none).normalized == 0.0)
        #expect(Closeness(normalized: .nan, metric: 0, unit: .none).normalized == 0.0)
    }

    @Test func andIsMin() {
        let ctx = context()
        let expr = QueryExpression.and(.fact(StubFact(id: "a", isMatch: true, score: 0.8)),
                                       .fact(StubFact(id: "b", isMatch: true, score: 0.3)))
        let out = expr.evaluate(ctx, policy: ClosenessPolicy(combiner: .min))
        #expect(out.matched)
        #expect(out.closeness?.normalized == 0.3)
    }

    @Test func orIsMax() {
        let ctx = context()
        let expr = QueryExpression.or(.fact(StubFact(id: "a", isMatch: false, score: 0.2)),
                                      .fact(StubFact(id: "b", isMatch: true, score: 0.9)))
        let out = expr.evaluate(ctx)
        #expect(out.matched)
        #expect(out.closeness?.normalized == 0.9)
    }

    @Test func notIsInverse() {
        let ctx = context()
        let expr = QueryExpression.not(.fact(StubFact(id: "a", isMatch: false, score: 0.25)))
        let out = expr.evaluate(ctx)
        #expect(out.matched)
        #expect(abs((out.closeness?.normalized ?? 0) - 0.75) < 1e-9)
    }

    @Test func productCombiner() {
        let ctx = context()
        let expr = QueryExpression.and(.fact(StubFact(id: "a", isMatch: true, score: 0.5)),
                                       .fact(StubFact(id: "b", isMatch: true, score: 0.5)))
        let out = expr.evaluate(ctx, policy: ClosenessPolicy(combiner: .product))
        #expect(abs((out.closeness?.normalized ?? 0) - 0.25) < 1e-9)
    }

    @Test func weightedAverageUsesTypedFactKinds() {
        let ctx = context()
        let expr = QueryExpression.and(.fact(StubFact(id: "a", isMatch: true, score: 0.2)),
                                       .fact(StubFact(id: "b", isMatch: true, score: 0.8)))
        let policy = ClosenessPolicy(
            combiner: .weightedAverage,
            weights: [.custom("stub.a"): 1, .custom("stub.b"): 3]
        )
        let out = expr.evaluate(ctx, policy: policy)
        #expect(abs((out.closeness?.normalized ?? 0) - 0.65) < 1e-9)
        #expect(ClosenessPolicy(weights: [.aspectDegree: 2]).weight(for: .aspectDegree) == 2)
    }

    @Test func parabolicVertex() {
 // Symmetric peak → no shift.
        #expect(PeakRefiner.parabolicVertexOffset(1, 2, 1) == 0)
 // Higher right neighbour → shift toward +.
        #expect(PeakRefiner.parabolicVertexOffset(1, 3, 2) > 0)
 // Higher left neighbour → shift toward −.
        #expect(PeakRefiner.parabolicVertexOffset(2, 3, 1) < 0)
    }

    @Test func deepExaltationTable() {
 // Sun exalts at 10° Aries = sidereal longitude 10.
        #expect(ExaltationDegrees.exaltationLongitude(of: .sun) == 10)
 // Debilitation is the opposite sign, same degree: 10° Libra = 190.
        #expect(ExaltationDegrees.debilitationLongitude(of: .sun) == 190)
    }
}
