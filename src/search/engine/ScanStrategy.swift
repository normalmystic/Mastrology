// The brute-force backbone: step the range, build a per-step chart, evaluate the AST, and
// coalesce consecutive matching steps into MomentRange results. Closeness is sampled per
// step so each result carries a peak/average/endpoint reading.

import Foundation

public struct ScanStrategy {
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

 /// One evaluated step.
    struct Sample: Sendable {
        let moment: Moment
        let outcome: ExpressionOutcome
        var score: Double { outcome.closeness?.normalized ?? (outcome.matched ? 1 : 0) }
    }

    public func run(from start: Moment, to end: Moment) async -> [SearchResult] {
        let moments = Self.steppedMoments(from: start, to: end, step: options.step)
        let samples = options.parallelism <= 1
            ? serialSamples(moments)
            : await parallelSamples(moments)

        let results = coalesce(samples)
        return SearchSorting.apply(options.sort, to: results)
    }

 // MARK: - Sampling

    private func serialSamples(_ moments: [Moment]) -> [Sample] {
        let builder = SearchChartBuilder(requirements: expression.requirements, system: system)
        var samples: [Sample] = []
        samples.reserveCapacity(moments.count)
        for moment in moments {
            samples.append(evaluateStep(moment, builder: builder, natal: natalChart))
        }
        return samples
    }

 /// Parallel chunked scan. The range is split into contiguous chunks, one per task in a
 /// `TaskGroup`, and each task builds **its own** chart context. Swiss Ephemeris keeps all
 /// its global state in thread-local storage (`TLS __thread`, see
 /// `CSwissEphemeris/include/sweodef.h`) and our wrapper re-establishes the ephemeris path
 /// (`EphemerisDataManager.loadFiles`) and per-call topo/sidereal mode (`initialiseFor`) on
 /// each thread, so concurrent tasks compute independently with no shared mutable state —
 /// no serialization needed. The result is identical to the serial path (`parallel == serial`).
    private func parallelSamples(_ moments: [Moment]) async -> [Sample] {
        let workers = min(options.parallelism, max(1, moments.count))
        let chunks = Self.chunked(moments, into: workers)
        let requirements = expression.requirements
        let expr = expression
        let opts = options
        let disp = display
        let sys = system
        let natalBox = UnsafeSendableBox(natalChart)

        var byIndex = [Int: [Sample]](minimumCapacity: chunks.count)
        await withTaskGroup(of: (Int, [Sample]).self) { group in
            for (idx, chunk) in chunks.enumerated() {
                group.addTask {
 // Per-task context: its init loads the ephemeris path on this thread, and
 // every calc re-applies thread-local topo/sidereal state. Safe to run
 // concurrently with the other tasks' contexts.
                    let builder = SearchChartBuilder(requirements: requirements, system: sys)
                    var out: [Sample] = []
                    out.reserveCapacity(chunk.count)
                    for moment in chunk {
                        let chart = builder.build(at: moment)
                        let ctx = SearchContext(transit: chart, natal: natalBox.value, moment: moment,
                                                display: disp, divisionalScope: nil, orb: opts.defaultOrb, system: sys)
                        let outcome = expr.evaluate(ctx, policy: opts.closenessPolicy)
                        out.append(Sample(moment: moment, outcome: outcome))
                    }
                    return (idx, out)
                }
            }
            for await (idx, samples) in group { byIndex[idx] = samples }
        }
        return (0..<chunks.count).flatMap { byIndex[$0] ?? [] }
    }

    private func evaluateStep(_ moment: Moment, builder: SearchChartBuilder, natal: VedicChart?) -> Sample {
        let chart = builder.build(at: moment)
        let ctx = SearchContext(transit: chart, natal: natal, moment: moment,
                                display: display, divisionalScope: nil, orb: options.defaultOrb, system: system)
        let outcome = expression.evaluate(ctx, policy: options.closenessPolicy)
        return Sample(moment: moment, outcome: outcome)
    }

 /// Split into `n` contiguous chunks preserving order.
    static func chunked(_ moments: [Moment], into n: Int) -> [[Moment]] {
        guard n > 1, moments.count > 1 else { return [moments] }
        let size = Int((Double(moments.count) / Double(n)).rounded(.up))
        guard size > 0 else { return [moments] }
        return stride(from: 0, to: moments.count, by: size).map {
            Array(moments[$0..<min($0 + size, moments.count)])
        }
    }

 // MARK: - Coalescing

    private func coalesce(_ samples: [Sample]) -> [SearchResult] {
        var results: [SearchResult] = []
        var runStart: Int?

        func flush(_ lo: Int, _ hi: Int) {
            let run = Array(samples[lo...hi])
            guard let result = makeResult(run) else { return }
            if let minDur = options.minDurationDays, result.durationDays < minDur, run.count == 1 {
 // Single-step instantaneous matches still count unless below min-duration.
                if result.durationDays < minDur { return }
            }
            if let minDur = options.minDurationDays, result.durationDays < minDur { return }
            results.append(result)
        }

        for (i, s) in samples.enumerated() {
            if s.outcome.matched {
                if runStart == nil { runStart = i }
            } else if let lo = runStart {
                flush(lo, i - 1)
                runStart = nil
            }
        }
        if let lo = runStart { flush(lo, samples.count - 1) }
        return results
    }

    private func makeResult(_ run: [Sample]) -> SearchResult? {
        guard let first = run.first, let last = run.last else { return nil }
 // Peak = the sample with the highest closeness.
        var peak = first
        for s in run where s.score > peak.score { peak = s }

 // Sub-step refinement: parabolic interpolation around the discrete peak.
        let refinedPeak = refinePeak(run, builder: SearchChartBuilder(requirements: expression.requirements, system: system))

        let avg = run.reduce(0.0) { $0 + $1.score } / Double(run.count)
        let closeness = ResultCloseness(
            peak: .init(moment: refinedPeak.moment, score: refinedPeak.score),
            average: avg,
            atStart: first.score,
            atEnd: last.score
        )

        let trace = options.traceLevel > .off ? peak.outcome.trace : nil
        return SearchResult(
            start: first.moment,
            end: last.moment,
            message: peak.outcome.message,
            trace: trace,
            closeness: closeness,
            startReason: BoundaryReason.start(from: peak.outcome.trace),
            endReason: BoundaryReason.end(from: peak.outcome.trace),
            rank: 0
        )
    }

 /// Refine the discrete peak to a sub-step instant via parabolic interpolation.
    private func refinePeak(_ run: [Sample], builder: SearchChartBuilder) -> (moment: Moment, score: Double) {
        guard run.count >= 3 else {
            var peak = run[0]
            for s in run where s.score > peak.score { peak = s }
            return (peak.moment, peak.score)
        }
        let readings = run.map { PeakRefiner.Reading(date: $0.moment.date, score: $0.score) }
        let place = run[0].moment.place
        let refined = PeakRefiner.refine(readings: readings) { date in
            let moment = Moment(date, location: place)
            let chart = builder.build(at: moment)
            let ctx = SearchContext(transit: chart, natal: natalChart, moment: moment,
                                    display: display, divisionalScope: nil, orb: options.defaultOrb, system: system)
            let outcome = expression.evaluate(ctx, policy: options.closenessPolicy)
            return outcome.closeness?.normalized ?? (outcome.matched ? 1 : 0)
        }
        return (Moment(refined.date, location: place), refined.score)
    }

 // MARK: - Stepping

    static func steppedMoments(from start: Moment, to end: Moment, step: SearchStep) -> [Moment] {
        var moments: [Moment] = []
        let unit = step.calendarUnit
        let value = step.rangeStepValue
        var date = start.date
        let endDate = end.date
        let cal = Calendar.current
        while date <= endDate {
            moments.append(Moment(date, location: start.place))
            guard let next = cal.date(byAdding: unit, value: value, to: date) else { break }
            date = next
        }
        return moments
    }
}

extension SearchStep {
    var calendarUnit: Calendar.Component {
        switch self {
        case .minutes: return .minute
        case .hours: return .hour
        case .days: return .day
        case .months: return .month
        }
    }
}

/// Sorting helper shared by the strategies / facade.
public enum SearchSorting {
    public static func apply(_ sort: SearchSort, to results: [SearchResult]) -> [SearchResult] {
        var sorted = results
        switch sort {
        case .byTime:
            sorted.sort { $0.start.date < $1.start.date }
        case .byPeakCloseness:
            sorted.sort { ($0.closeness?.peak.score ?? 0) > ($1.closeness?.peak.score ?? 0) }
        case .byAverageCloseness:
            sorted.sort { ($0.closeness?.average ?? 0) > ($1.closeness?.average ?? 0) }
        case .byDuration:
            sorted.sort { $0.durationDays > $1.durationDays }
        }
        for i in sorted.indices { sorted[i].rank = i + 1 }
        return sorted
    }
}
