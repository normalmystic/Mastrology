// High-level facade over the whole query-search stack. `SearchSystem` wraps `QuerySearch`
// and exposes every explainability facet — results, plan, traces, fact-leaves, closeness,
// boundary reasons, rendered trace text/Markdown — through separate, focused methods, plus
// one-call rendering to a `QuerySearchReport`. Run once with `run(...)` to get the whole
// `SearchExplanation` bundle, or call a facet method when you only need one slice.

import Foundation

public final class SearchSystem {
 /// The underlying engine. Exposed for advanced use (custom strategies, sample queries).
    public let engine: QuerySearch

    public init(options: SearchOptions = .default,
                natal: Moment? = nil,
                lexicon: SearchLexicon = .shared,
                sugarLexicon: QuerySugarLexicon = .default,
                display: DisplayContext = DisplayContext()) {
        self.engine = QuerySearch(options: options, natal: natal, lexicon: lexicon, sugarLexicon: sugarLexicon, display: display)
    }

 /// Wrap an already-configured engine.
    public init(engine: QuerySearch) {
        self.engine = engine
    }

 // MARK: - Plan (no scan)

 /// Dry-run: parse + analyse the query and report the chosen strategy, system and chart
 /// requirements, without running a scan.
    public func plan(_ query: String) throws -> QueryPlan {
        try engine.explain(query)
    }

 // MARK: - Run once, get everything

 /// Run the search and return the full explanation bundle (plan + results + every facet).
 /// Prefer this when you need more than one facet, so the scan runs only once.
    public func run(_ query: String, from start: Moment, to end: Moment) async throws -> SearchExplanation {
        let plan = try engine.explain(query)
        let results = try await engine.search(query, from: start, to: end)
        return SearchExplanation(query: query, start: start, end: end, plan: plan, results: results)
    }

 // MARK: - Individual facets (each runs the search once)

 /// Just the matched intervals.
    public func results(_ query: String, from start: Moment, to end: Moment) async throws -> [SearchResult] {
        try await run(query, from: start, to: end).results
    }

 /// The per-result expression-trace trees (the AST audit).
    public func traces(_ query: String, from start: Moment, to end: Moment) async throws -> [ExpressionTrace] {
        try await run(query, from: start, to: end).traces
    }

 /// The leaf `FactTrace`s per result — structured per-clause expected/observed data.
    public func factTraces(_ query: String, from start: Moment, to end: Moment) async throws -> [[FactTrace]] {
        try await run(query, from: start, to: end).factTraces
    }

 /// Closeness-over-time (peak / average / endpoints) per result.
    public func closeness(_ query: String, from start: Moment, to end: Moment) async throws -> [ResultCloseness] {
        try await run(query, from: start, to: end).closenesses
    }

 /// Why each result's window opened and closed.
    public func boundaries(_ query: String, from start: Moment, to end: Moment) async throws -> [SearchBoundary] {
        try await run(query, from: start, to: end).boundaries
    }

 /// All results' traces rendered as an indented plain-text report.
    public func traceText(_ query: String, from start: Moment, to end: Moment) async throws -> String {
        try await run(query, from: start, to: end).traceText()
    }

 /// All results' traces rendered as a Markdown document.
    public func traceMarkdown(_ query: String, from start: Moment, to end: Moment) async throws -> String {
        try await run(query, from: start, to: end).traceMarkdown()
    }

 // MARK: - Report

 /// Run the search and wrap it in a renderable `QuerySearchReport`
 /// (ranked table + closeness bars + optional per-result trace).
    public func report(_ query: String, from start: Moment, to end: Moment,
                       showTrace: Bool = true) async throws -> QuerySearchReport {
        try await run(query, from: start, to: end).report(showTrace: showTrace)
    }
}

/// Why one result's interval began and ended.
public struct SearchBoundary: Sendable, Equatable {
 /// 1-based rank index of the result this boundary belongs to.
    public let rank: Int
 /// Why matching started (e.g. "Matched: Moon … in sign Aries").
    public let start: String?
 /// Why matching ended (e.g. "Held while: Moon … in sign").
    public let end: String?

    public init(rank: Int, start: String?, end: String?) {
        self.rank = rank
        self.start = start
        self.end = end
    }
}

/// A completed search plus every explainability facet, computed from a single scan.
public struct SearchExplanation: Sendable {
    public let query: String
    public let start: Moment
    public let end: Moment
 /// How the query executed (strategy / system / requirements).
    public let plan: QueryPlan
 /// The matched intervals, ranked.
    public let results: [SearchResult]

    public init(query: String, start: Moment, end: Moment, plan: QueryPlan, results: [SearchResult]) {
        self.query = query
        self.start = start
        self.end = end
        self.plan = plan
        self.results = results
    }

 /// `true` when the search produced no matches.
    public var isEmpty: Bool { results.isEmpty }

 /// The per-result expression-trace trees, in result order. Empty when `traceLevel` is `.off`.
    public var traces: [ExpressionTrace] { results.compactMap(\.trace) }

 /// The leaf `FactTrace`s per result (one inner array per result).
    public var factTraces: [[FactTrace]] {
        results.map { $0.trace.map(Self.leaves) ?? [] }
    }

 /// Closeness-over-time per result.
    public var closenesses: [ResultCloseness] { results.compactMap(\.closeness) }

 /// Why each result's window opened and closed.
    public var boundaries: [SearchBoundary] {
        results.map { SearchBoundary(rank: $0.rank, start: $0.startReason, end: $0.endReason) }
    }

 /// Every leaf `FactTrace` of every result, flattened.
    public var allFactTraces: [FactTrace] { factTraces.flatMap { $0 } }

 /// All results' traces rendered as indented plain text.
    public func traceText() -> String {
        guard !results.isEmpty else { return "No matches found." }
        var lines: [String] = []
        for r in results {
            lines.append("#\(r.rank) — \(Self.format(r.start)) → \(Self.format(r.end))")
            if let s = r.startReason { lines.append("  Start: \(s)") }
            if let e = r.endReason { lines.append("  End:   \(e)") }
            if let trace = r.trace {
                lines.append(contentsOf: SearchTraceReport.tree(trace, indent: 1))
            }
            lines.append("")
        }
        return lines.joined(separator: "\n")
    }

 /// All results' traces rendered as a Markdown document.
    public func traceMarkdown() -> String {
        SearchTraceReport.markdown(results, query: plan.expandedQuery)
    }

 /// Build a renderable report (ranked table + optional per-result trace).
    public func report(showTrace: Bool = true) -> QuerySearchReport {
        QuerySearchReport(self, showTrace: showTrace)
    }

 // MARK: - Helpers

 /// Collect every leaf `FactTrace` from an expression trace, left to right.
    public static func leaves(_ trace: ExpressionTrace) -> [FactTrace] {
        switch trace {
        case .fact(let f):
            return [f]
        case .and(let l, let r, _, _), .or(let l, let r, _, _):
            return leaves(l) + leaves(r)
        case .not(let c, _, _):
            return leaves(c)
        }
    }

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd HH:mm"
        f.timeZone = TimeZone(identifier: "UTC")
        return f
    }()

    private static func format(_ moment: Moment) -> String {
        dateFormatter.string(from: moment.date)
    }
}
