import Foundation

public struct YogaDefinition: Identifiable, Sendable {
    public let id: String
    public let name: String
    public let definition: String
    public let benefit: String
    public let applicableVargas: Set<DivisionalChartKind>
    public let query: String?
    public let evaluator: @Sendable (NatalDivisionalChart) -> YogaEvaluation

    public init(
        id: String,
        name: String,
        definition: String,
        benefit: String,
        applicableVargas: Set<DivisionalChartKind> = [],
        query: String? = nil,
        evaluator: @escaping @Sendable (NatalDivisionalChart) -> YogaEvaluation
    ) {
        self.id = id
        self.name = name
        self.definition = definition
        self.benefit = benefit
        self.applicableVargas = applicableVargas
        self.query = query
        self.evaluator = evaluator
    }

    public init(
        id: String,
        name: String,
        definition: String,
        benefit: String,
        applicableVargas: Set<DivisionalChartKind> = [],
        query: String
    ) {
        self.init(
            id: id,
            name: name,
            definition: definition,
            benefit: benefit,
            applicableVargas: applicableVargas,
            query: query,
            evaluator: Self.queryEvaluator(query)
        )
    }

    public func applies(to chart: DivisionalChart) -> Bool {
        applicableVargas.isEmpty || applicableVargas.contains(chart.kind)
    }

    private static func queryEvaluator(_ query: String) -> @Sendable (NatalDivisionalChart) -> YogaEvaluation {
        { chart in
            do {
                let expression = try PegexQueryParser().parse(query)
                let scope = chart.chart.kind == .rasi ? nil : chart.chart.kind
                let context = SearchContext(
                    transit: VedicChart(chart.horoscope),
                    moment: chart.horoscope.moment,
                    display: chart.horoscope.ctx.display,
                    divisionalScope: scope
                )
                let outcome = expression.evaluate(context)
                return YogaEvaluation(
                    matched: outcome.matched,
                    trace: SearchTraceReport.tree(outcome.trace, indent: 0)
                )
            } catch {
                return YogaEvaluation(
                    matched: false,
                    trace: ["✗ Query parse/evaluation failed for `\(query)`: \(error)"]
                )
            }
        }
    }
}

public struct YogaEvaluation: Sendable {
    public let matched: Bool
    public let trace: [String]

    public init(matched: Bool, trace: [String]) {
        self.matched = matched
        self.trace = trace
    }
}

public struct YogaMatch: Identifiable, Sendable {
    public let id: String
    public let definition: YogaDefinition
    public let trace: [String]

    public init(definition: YogaDefinition, trace: [String]) {
        self.id = definition.id
        self.definition = definition
        self.trace = trace
    }
}

public protocol YogaProvider: Sendable {
    var definitions: [YogaDefinition] { get }
}

public struct YogaCatalog: Sendable {
    public static let defaultProviders: [any YogaProvider] = [DefaultYogaProvider()]
    public static let `default` = YogaCatalog(providers: defaultProviders)

    public let definitions: [YogaDefinition]

    public init(providers: [any YogaProvider] = YogaCatalog.defaultProviders) {
        self.definitions = providers.flatMap(\.definitions)
    }

    public func filtered(for chart: DivisionalChart) -> [YogaDefinition] {
        definitions.filter { $0.applies(to: chart) }
    }
}

public struct YogaScanner: Sendable {
    public let catalog: YogaCatalog

    public init(catalog: YogaCatalog = .default) {
        self.catalog = catalog
    }

    public func scan(_ chart: NatalDivisionalChart) -> [YogaMatch] {
        catalog.filtered(for: chart.chart).compactMap { definition in
            let evaluation = definition.evaluator(chart)
            guard evaluation.matched else { return nil }
            return YogaMatch(definition: definition, trace: evaluation.trace)
        }
    }

    public func rajaYogaMatch(between first: GrahaId, and second: GrahaId, in chart: NatalDivisionalChart) -> YogaMatch? {
        let roles = NatalRoles(chart: chart)
        guard let houses = roles.rajaYogaPair(first, second) else { return nil }
        let definition = YogaDefinition(
            id: "raja-yoga-\(first.rawValue)-\(second.rawValue)",
            name: "Raja Yoga",
            definition: "A kendra lord and trikona lord are associated.",
            benefit: "Auspicious support for elevation and success."
        ) { _ in YogaEvaluation(matched: true, trace: []) }
        return YogaMatch(
            definition: definition,
            trace: [
                "✓ \(NatalDivisionalChart.displayName(first)) and \(NatalDivisionalChart.displayName(second)) form a kendra-trikona lord pair",
                "✓ kendra house \(houses.kendraHouse), trikona house \(houses.trikonaHouse)",
            ]
        )
    }
}

public struct DefaultYogaProvider: YogaProvider {
    public init() {}

    public var definitions: [YogaDefinition] {
        [
            YogaDefinition(
                id: "dharma-karmadhipati",
                name: "Dharma Karmadhipati Yoga",
                definition: "The 9th and 10th lords are joined, exchanged, or mutually aspecting.",
                benefit: "Links fortune and action/status for career, fame, and power readings.",
                query: "9th lord with 10th lord or 9th lord exchanges 10th lord or 9th lord mutual aspects 10th lord"
            ),
            YogaDefinition(
                id: "gaja-kesari",
                name: "Gaja Kesari Yoga",
                definition: "Jupiter and Moon are joined or in mutual aspect.",
                benefit: "Supports prominence, learning, counsel, and protection.",
                query: "jupiter with moon or jupiter mutual aspects moon"
            ),
            YogaDefinition(
                id: "guru-mangala",
                name: "Guru Mangala Yoga",
                definition: "Jupiter and Mars are joined or in mutual aspect.",
                benefit: "Combines initiative with wisdom and constructive force.",
                query: "jupiter with mars or jupiter mutual aspects mars"
            ),
            YogaDefinition(
                id: "dignity-support",
                name: "Dignity Support",
                definition: "Key lords are protected from debilitation in the active varga.",
                benefit: "A positive support screen for auspicious event signatures.",
                query: "not 9th lord is debilitated and not 10th lord is debilitated"
            ),
            YogaDefinition(
                id: "raja-yoga",
                name: "Raja Yoga",
                definition: "A lord of a kendra combines with a lord of a trikona.",
                benefit: "Supports auspicious rise, success, and fortunate outcomes."
            ) { chart in
                let pairs = chart.rajaYogaLordPairs().filter { $0.kendraLord != $0.trikonaLord }
                return YogaEvaluation(
                    matched: !pairs.isEmpty,
                    trace: pairs.prefix(8).map {
                        "✓ \($0.kendraHouse.ordinalLabel) lord \(NatalDivisionalChart.displayName($0.kendraLord)) + \($0.trikonaHouse.ordinalLabel) lord \(NatalDivisionalChart.displayName($0.trikonaLord))"
                    }
                )
            },
            YogaDefinition(
                id: "maraka",
                name: "Maraka",
                definition: "Second and seventh lords are death/accident-sensitive maraka influences.",
                benefit: "Explains difficult event signatures when activated."
            ) { chart in
                let marakas = VedicChart.standardBodies.filter { !Set(chart.housesOwned(by: $0)).intersection([2, 7]).isEmpty }
                return YogaEvaluation(
                    matched: !marakas.isEmpty,
                    trace: marakas.map { "✓ \(NatalDivisionalChart.displayName($0)) owns \(chart.housesOwned(by: $0).map(\.ordinalLabel).joined(separator: ", "))" }
                )
            },
            YogaDefinition(
                id: "trikona-karaka",
                name: "Trikona / Karaka Support",
                definition: "A trinal lord or natural karaka is prominent in the event varga.",
                benefit: "Supplies event-domain support for positive outcomes."
            ) { chart in
                let trinal = VedicChart.standardBodies.filter { !Set(chart.housesOwned(by: $0)).intersection([1, 5, 9]).isEmpty }
                return YogaEvaluation(
                    matched: !trinal.isEmpty,
                    trace: trinal.map { "✓ \(NatalDivisionalChart.displayName($0)) owns a trinal house: \(chart.housesOwned(by: $0).map(\.ordinalLabel).joined(separator: ", "))" }
                )
            }
        ]
    }
}

private extension Int {
    var ordinalLabel: String {
        let suffix: String
        switch self {
        case 11, 12, 13: suffix = "th"
        default:
            switch self % 10 {
            case 1: suffix = "st"
            case 2: suffix = "nd"
            case 3: suffix = "rd"
            default: suffix = "th"
            }
        }
        return "\(self)\(suffix)"
    }
}
