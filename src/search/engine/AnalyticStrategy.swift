// The analytic fast-path. Instead of stepping a fine grid, it asks the transit layer for
// the exact instants where the analytically-solvable facts change truth value, partitions
// the range at those boundaries, and evaluates the full expression once per segment. The
// segment edges are exact, so results line up with (and are more precise than) scan.

import Foundation

public struct AnalyticStrategy {
    public let expression: QueryExpression
    public let options: SearchOptions
    public let system: AstroSystem
    public let natalChart: VedicChart?
    public let display: DisplayContext

    public init(expression: QueryExpression, options: SearchOptions,
                system: AstroSystem = .vedic,
                natalChart: VedicChart? = nil, display: DisplayContext = DisplayContext()) {
        self.expression = expression
        self.options = options
        self.system = system
        self.natalChart = natalChart
        self.display = display
    }

 /// How many closeness samples to take within each matched segment for the peak finder.
    private let samplesPerSegment = 5

 /// Returns results, or `nil` if the expression is not analytically solvable
 /// (the caller then falls back to scan).
    public func run(from start: Moment, to end: Moment) async -> [SearchResult]? {
 // Only single facts or OR-trees of facts with supported plans qualify.
        guard let leaves = analyticLeaves(expression) else { return nil }
        let builder = SearchChartBuilder(requirements: expression.requirements, system: system)

 // Probe context (at start) to read each fact's analytic plan.
        let probeCtx = makeCtx(at: start, builder: builder)
        var plans: [AnalyticPlan] = []
        for leaf in leaves {
            guard let plan = leaf.analyticPlan(probeCtx), Self.isSupported(plan) else { return nil }
            plans.append(plan)
        }

 // Collect all boundary instants, then partition.
        let ctx = VedicContext()
        var edges: [Date] = [start.date, end.date]
        for plan in plans {
            edges.append(contentsOf: Self.boundaries(for: plan, context: ctx, from: start, to: end))
        }
        edges = Array(Set(edges)).sorted()

 // Evaluate the full expression at each segment.
        var results: [SearchResult] = []
        var i = 0
        while i + 1 < edges.count {
            let a = edges[i], b = edges[i + 1]
            guard b > a else { i += 1; continue }
            let samples = sampleSegment(a: a, b: b, place: start.place, builder: builder)
            if let matched = samples.first(where: { $0.outcome.matched }) ?? samples.first, matched.outcome.matched {
                let peak = samples.filter { $0.outcome.matched }.max(by: { $0.score < $1.score }) ?? matched
                let avg = samples.reduce(0.0) { $0 + ($1.outcome.matched ? $1.score : 0) } / Double(max(samples.count, 1))
                let closeness = ResultCloseness(
                    peak: .init(moment: peak.moment, score: peak.score),
                    average: avg,
                    atStart: samples.first?.score ?? peak.score,
                    atEnd: samples.last?.score ?? peak.score
                )
                let trace = options.traceLevel > .off ? peak.outcome.trace : nil
                results.append(SearchResult(
                    start: Moment(a, location: start.place),
                    end: Moment(b, location: start.place),
                    message: peak.outcome.message,
                    trace: trace,
                    closeness: closeness,
                    startReason: BoundaryReason.start(from: peak.outcome.trace),
                    endReason: BoundaryReason.end(from: peak.outcome.trace),
                    rank: 0
                ))
            }
            i += 1
        }

        let merged = mergeAdjacent(results)
        let filtered = options.minDurationDays.map { md in merged.filter { $0.durationDays >= md } } ?? merged
        return SearchSorting.apply(options.sort, to: filtered)
    }

 // MARK: - Segment sampling

    private struct Sample {
        let moment: Moment
        let outcome: ExpressionOutcome
        var score: Double { outcome.closeness?.normalized ?? (outcome.matched ? 1 : 0) }
    }

    private func sampleSegment(a: Date, b: Date, place: Place, builder: SearchChartBuilder) -> [Sample] {
        let span = b.timeIntervalSince(a)
        var out: [Sample] = []
        for k in 0..<samplesPerSegment {
 // Sample strictly inside the open segment so we read its constant truth value.
            let frac = (Double(k) + 1.0) / Double(samplesPerSegment + 1)
            let date = a.addingTimeInterval(span * frac)
            let moment = Moment(date, location: place)
            let ctx = makeCtx(at: moment, builder: builder)
            out.append(Sample(moment: moment, outcome: expression.evaluate(ctx, policy: options.closenessPolicy)))
        }
        return out
    }

    private func makeCtx(at moment: Moment, builder: SearchChartBuilder) -> SearchContext {
        let chart = builder.build(at: moment)
        return SearchContext(transit: chart, natal: natalChart, moment: moment,
                             display: display, divisionalScope: nil, orb: options.defaultOrb, system: system)
    }

 // MARK: - Analytic eligibility

 /// The leaf facts if the expression is a single fact or an OR-tree of facts; else nil.
    private func analyticLeaves(_ expr: QueryExpression) -> [any SearchFact]? {
        switch expr {
        case .fact(let f): return [f]
        case .or(let l, let r):
            guard let a = analyticLeaves(l), let b = analyticLeaves(r) else { return nil }
            return a + b
        case .and, .not:
            return nil
        }
    }

    static func isSupported(_ plan: AnalyticPlan) -> Bool {
        switch plan {
        case .planetTouchesSign, .planetChangesDirection, .panchang: return true
        case .planetTouchesLongitude, .solarTimeline, .lunarTithi, .eclipse: return false
        }
    }

 // MARK: - Boundary collection

    static func boundaries(for plan: AnalyticPlan, context: any Context, from start: Moment, to end: Moment) -> [Date] {
        switch plan {
        case .planetTouchesSign(let id, let sign):
 // Truth of `in <sign>` changes at this sign's start cusp and the next sign's cusp.
            let startCusp = Double(sign.rawValue - 1) * 30.0
            let endCusp = Double(sign.rawValue % 12) * 30.0
            return crossings(of: id, longitudes: [startCusp, endCusp], context: context, from: start, to: end)
        case .planetChangesDirection(let id):
            return stations(of: id, context: context, from: start, to: end)
        case .panchang(let movement):
            return panchangBoundaries(movement, context: context, from: start, to: end)
        default:
            return []
        }
    }

    private static let maxBoundaryIterations = 5000

    private static func crossings(of id: GrahaId, longitudes: [Double], context: any Context,
                                  from start: Moment, to end: Moment) -> [Date] {
        var dates: [Date] = []
        for lon in longitudes {
            var coord = TransitCoordinator(context: context)
            guard coord.setTouchesLongitude(id, Degree(lon), from: start) else { continue }
            var iter = 0
            while iter < maxBoundaryIterations, let info = coord.moveNext() {
                iter += 1
                let d = info.foundMoment.date
                if d > end.date { break }
                if d >= start.date { dates.append(d) }
            }
        }
        return dates
    }

    private static func stations(of id: GrahaId, context: any Context, from start: Moment, to end: Moment) -> [Date] {
        var coord = TransitCoordinator(context: context)
        guard coord.setChangesDirection(id, from: start) else { return [] }
        var dates: [Date] = []
        var iter = 0
        while iter < maxBoundaryIterations, let info = coord.moveNext() {
            iter += 1
            let d = info.foundMoment.date
            if d > end.date { break }
            if d >= start.date { dates.append(d) }
        }
        return dates
    }

    private static func panchangBoundaries(_ movement: PanchangTransitTracker.Movement, context: any Context,
                                           from start: Moment, to end: Moment) -> [Date] {
        var coord = TransitCoordinator(context: context)
        guard coord.setPanchangTransit(movement, from: start) else { return [] }
        var dates: [Date] = []
        var iter = 0
        while iter < maxBoundaryIterations, let info = coord.moveNext() {
            iter += 1
            let d = info.foundMoment.date
            if d > end.date { break }
            if d >= start.date { dates.append(d) }
        }
        return dates
    }

 // MARK: - Merge

    private func mergeAdjacent(_ results: [SearchResult]) -> [SearchResult] {
        let sorted = results.sorted { $0.start.date < $1.start.date }
        var merged: [SearchResult] = []
        for r in sorted {
            if var last = merged.last, r.start.date <= last.end.addSeconds(1).date {
                if r.end.date > last.end.date {
                    last.end = r.end
                    last.endReason = r.endReason
                    if (r.closeness?.peak.score ?? 0) > (last.closeness?.peak.score ?? 0) {
                        last.closeness = r.closeness
                        last.message = r.message
                        last.trace = r.trace
                    }
                    merged[merged.count - 1] = last
                }
            } else {
                merged.append(r)
            }
        }
        return merged
    }
}
