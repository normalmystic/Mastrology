// The public entry point. Parses a query once, picks a strategy per SearchOptions.mode
// (scan / analytic / auto), runs it over a time range, and returns ranked SearchResults.
// Also offers `explain` (parse + requirements + chosen strategy, no scan) and a
// discoverable sample-query catalog.

import Foundation

/// A dry-run description of how a query would execute.
public struct QueryPlan: Sendable {
    public let originalQuery: String
    public let expandedQuery: String
    public let canonicalQuery: String
    public let expression: QueryExpression
    public let requirements: ChartRequirements
    public let strategy: SearchMode
    public let system: AstroSystem
    public let postFilterDescriptors: [QueryPostFilterDescriptor]
    public let expansionNotes: [String]
    public let expansionSteps: [QueryExpansionStep]

    public var query: String { originalQuery }

    public init(
        query: String,
        expandedQuery: String? = nil,
        canonicalQuery: String? = nil,
        expression: QueryExpression,
        requirements: ChartRequirements,
        strategy: SearchMode,
        system: AstroSystem,
        postFilterDescriptors: [QueryPostFilterDescriptor] = [],
        expansionNotes: [String] = [],
        expansionSteps: [QueryExpansionStep] = []
    ) {
        self.originalQuery = query
        self.expandedQuery = expandedQuery ?? query
        self.canonicalQuery = canonicalQuery ?? expandedQuery ?? query
        self.expression = expression
        self.requirements = requirements
        self.strategy = strategy
        self.system = system
        self.postFilterDescriptors = postFilterDescriptors
        self.expansionNotes = expansionNotes
        self.expansionSteps = expansionSteps
    }

    public var description: String {
        var lines = [
            "Query: \(originalQuery)",
        ]
        if expandedQuery.trimmingCharacters(in: .whitespacesAndNewlines) != originalQuery.trimmingCharacters(in: .whitespacesAndNewlines) {
            lines.append("Expanded: \(expandedQuery)")
        }
        if canonicalQuery.trimmingCharacters(in: .whitespacesAndNewlines) != expandedQuery.trimmingCharacters(in: .whitespacesAndNewlines) {
            lines.append("Canonical: \(canonicalQuery)")
        }
        if !expansionNotes.isEmpty {
            lines.append("Expansion notes: \(expansionNotes.joined(separator: " | "))")
        }
        if !postFilterDescriptors.isEmpty {
            lines.append("Post-filters: \(postFilterDescriptors.map(\.description).joined(separator: " | "))")
        }
        lines.append(contentsOf: [
            "AST: \(expression.description)",
            "Strategy: \(strategy.rawValue)",
            "System: \(system.rawValue)",
            "Bodies: \(requirements.bodies.map { $0.rawValue }.sorted().joined(separator: ", "))",
            "Needs: houses=\(requirements.needsHouses) speeds=\(requirements.needsSpeeds) panchang=\(requirements.needsPanchang) sunrise=\(requirements.needsSunrise) divisional=\(requirements.divisional.count) natal=\(requirements.needsNatal)",
        ])
        return lines.joined(separator: "\n")
    }
}

public struct QuerySearch {
    public let parser: QueryParser
    public let options: SearchOptions
    public let natalMoment: Moment?
    public let display: DisplayContext

    public init(options: SearchOptions = .default,
                natal: Moment? = nil,
                lexicon: SearchLexicon = .shared,
                sugarLexicon: QuerySugarLexicon = .default,
                display: DisplayContext = DisplayContext()) {
        self.parser = PegexQueryParser(lexicon: lexicon, sugarLexicon: sugarLexicon, defaultOrb: options.defaultOrb)
        self.options = options
        self.display = display
        self.natalMoment = natal
    }

 /// Build a chart for a moment in the given system.
    static func buildChart(_ moment: Moment, system: AstroSystem) -> VedicChart {
        switch system {
        case .kp: return VedicChart(KPCalc().generate(for: moment))
        case .vedic: return VedicChart(VedicCalc().generate(for: moment))
        }
    }

 /// The system a parsed query runs in: a KP-requiring fact forces KP, else the option.
    func effectiveSystem(for expr: QueryExpression) -> AstroSystem {
        expr.requirements.requiredSystem ?? options.system
    }

 /// Parse + analyse a query without scanning.
    public func explain(_ query: String) throws -> QueryPlan {
        let parsed = try parseExpanded(query)
        let expr = parsed.expression
        let strategy = chooseStrategy(for: expr)
        return QueryPlan(
            query: parsed.originalQuery,
            expandedQuery: parsed.expandedQuery,
            canonicalQuery: parsed.canonicalQuery,
            expression: expr,
            requirements: expr.requirements,
            strategy: strategy,
            system: effectiveSystem(for: expr),
            postFilterDescriptors: parsed.postFilterDescriptors,
            expansionNotes: parsed.expansionNotes,
            expansionSteps: parsed.expansionSteps
        )
    }

 /// Run a search over `[start, end]`.
    public func search(_ query: String, from start: Moment, to end: Moment) async throws -> [SearchResult] {
        let parsed = try parseExpanded(query)
        let expr = parsed.expression
        let system = effectiveSystem(for: expr)
        let natalChart = natalMoment.map { Self.buildChart($0, system: system) }
        switch options.mode {
        case .scan:
            return await scan(expr, from: start, to: end, system: system, natal: natalChart)
        case .analytic, .auto:
            if let r = await analytic(expr, from: start, to: end, system: system, natal: natalChart) { return r }
            return await scan(expr, from: start, to: end, system: system, natal: natalChart)
        }
    }

 /// Run a search and wrap the results in a renderable report.
    public func report(_ query: String, from start: Moment, to end: Moment,
                       showTrace: Bool = true) async throws -> QuerySearchReport {
        let plan = try explain(query)
        let results = try await search(query, from: start, to: end)
        let explanation = SearchExplanation(query: query, start: start, end: end, plan: plan, results: results)
        return QuerySearchReport(explanation, showTrace: showTrace)
    }

    private func parseExpanded(_ query: String) throws -> ParsedQuery {
        if let expanding = parser as? any QueryExpansionProviding {
            return try expanding.parseExpanded(query)
        }
        let expression = try parser.parse(query)
        return ParsedQuery.unsugared(query: query, expression: expression)
    }

    private func scan(_ expr: QueryExpression, from start: Moment, to end: Moment,
                      system: AstroSystem, natal: VedicChart?) async -> [SearchResult] {
        await ScanStrategy(expression: expr, options: options, system: system, natalChart: natal, display: display)
            .run(from: start, to: end)
    }

    private func analytic(_ expr: QueryExpression, from start: Moment, to end: Moment,
                          system: AstroSystem, natal: VedicChart?) async -> [SearchResult]? {
        await AnalyticStrategy(expression: expr, options: options, system: system, natalChart: natal, display: display)
            .run(from: start, to: end)
    }

    private func chooseStrategy(for expr: QueryExpression) -> SearchMode {
        switch options.mode {
        case .scan: return .scan
        case .analytic: return .analytic
        case .auto:
            return isAnalyticallySolvable(expr) ? .analytic : .scan
        }
    }

    private func isAnalyticallySolvable(_ expr: QueryExpression) -> Bool {
        switch expr {
        case .fact(let f):
 // analyticPlan needs a context; check the static support of any plan it could emit.
            return SampleProbe.supports(f)
        case .or(let l, let r):
            return isAnalyticallySolvable(l) && isAnalyticallySolvable(r)
        case .and, .not:
            return false
        }
    }

 /// A catalog of representative queries in the natural spaced syntax.
    public static let sampleQueries: [String] = [
        "moon in aries",
        "sun in leo and moon in cancer",
        "(moon in aries or moon in taurus) and not saturn is retrograde",
        "jupiter is exalted",
        "mars is debilitated",
        "saturn is retrograde",
        "moon with sun",
        "mars samestar saturn",
        "venus ahead sun",
        "mercury speed fast",
        "jupiter aspects moon",
        "sun conjoins moon within 5",
        "mars afflicts venus",
        "saturn longitude > 280",
        "moon pada == 2",
        "sun house in 1..3",
        "count(malefics in 8) >= 2",
        "any(benefics in 1)",
        "in navamsa moon in aries",
        "moon changes star",
        "tithi 5",
        "yoga 3 changes",
        "horai sun",
        "day monday",
        "transit saturn aspects natal moon",
 // KP (auto-runs on a KP chart)
        "saturn signifies 5",
        "moon is sublordof sun",
        "jupiter is ruling",
 // SBC vedha (system-neutral overlay)
        "mars starvedha saturn",
        "saturn signvedha aries",
    ]
}

/// Helper that probes a fact's analytic plan support using a throwaway context-free check.
enum SampleProbe {
 /// Best-effort static check: facts that declare a supported analytic plan kind.
    static func supports(_ fact: any SearchFact) -> Bool {
 // We can't read analyticPlan without a context, so approximate by kindKey.
        switch fact.kindKey {
        case "position.sign", "dignity.retrograde", "dignity.exalted", "dignity.debilitated",
             "panchang.tithi", "panchang.karana", "panchang.yoga",
             "changes.panchang.tithi", "changes.panchang.karana", "changes.panchang.yoga":
            return true
        case "position.star":
            return true   // moon-in-star maps to nakshatra tracker; others fall back at runtime
        default:
            return false
        }
    }
}
