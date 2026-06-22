import Foundation

public struct ParsedQuery: Sendable {
    public let originalQuery: String
    public let expandedQuery: String
    public let canonicalQuery: String
    public let expression: QueryExpression
    public let postFilterDescriptors: [QueryPostFilterDescriptor]
    public let expansionNotes: [String]
    public let expansionSteps: [QueryExpansionStep]

    public init(
        originalQuery: String,
        expandedQuery: String,
        canonicalQuery: String? = nil,
        expression: QueryExpression,
        postFilterDescriptors: [QueryPostFilterDescriptor] = [],
        expansionNotes: [String] = [],
        expansionSteps: [QueryExpansionStep] = []
    ) {
        self.originalQuery = originalQuery
        self.expandedQuery = expandedQuery
        self.canonicalQuery = canonicalQuery ?? expandedQuery
        self.expression = expression
        self.postFilterDescriptors = postFilterDescriptors
        self.expansionNotes = expansionNotes
        self.expansionSteps = expansionSteps
    }

    public static func unsugared(query: String, expression: QueryExpression) -> ParsedQuery {
        ParsedQuery(originalQuery: query, expandedQuery: query, expression: expression)
    }

    public var changed: Bool {
        originalQuery.trimmingCharacters(in: .whitespacesAndNewlines) != expandedQuery.trimmingCharacters(in: .whitespacesAndNewlines)
            || originalQuery.trimmingCharacters(in: .whitespacesAndNewlines) != canonicalQuery.trimmingCharacters(in: .whitespacesAndNewlines)
            || !postFilterDescriptors.isEmpty
            || !expansionNotes.isEmpty
            || !expansionSteps.isEmpty
    }
}

public protocol QueryExpansionProviding: QueryParser {
    func parseExpanded(_ query: String) throws -> ParsedQuery
}

public struct QueryExpansionDraft: Sendable {
    public let originalQuery: String
    public let expandedQuery: String
    public let canonicalQuery: String
    public let postFilterDescriptors: [QueryPostFilterDescriptor]
    public let expansionNotes: [String]
    public let expansionSteps: [QueryExpansionStep]

    public init(
        originalQuery: String,
        expandedQuery: String,
        canonicalQuery: String? = nil,
        postFilterDescriptors: [QueryPostFilterDescriptor] = [],
        expansionNotes: [String] = [],
        expansionSteps: [QueryExpansionStep] = []
    ) {
        self.originalQuery = originalQuery
        self.expandedQuery = expandedQuery
        self.canonicalQuery = canonicalQuery ?? expandedQuery
        self.postFilterDescriptors = postFilterDescriptors
        self.expansionNotes = expansionNotes
        self.expansionSteps = expansionSteps
    }
}

public struct QueryExpansionStep: Sendable, Equatable, CustomStringConvertible {
    public let kind: String
    public let input: String
    public let output: String

    public init(kind: String, input: String, output: String) {
        self.kind = kind
        self.input = input
        self.output = output
    }

    public var description: String {
        "\(kind): \(input) -> \(output)"
    }
}

public enum QueryPostFilterDescriptor: Sendable, Equatable, CustomStringConvertible {
    case maleficAfflictionException(
        afflictors: [String],
        targets: [String],
        exception: MaleficAfflictionException
    )
    case dashaIntersection(subjects: [String])
    case manualJudgement(label: String, details: String)

    public var description: String {
        switch self {
        case .maleficAfflictionException(let afflictors, let targets, let exception):
            return "Not automatically applied: reject afflictions from [\(afflictors.joined(separator: ", "))] to [\(targets.joined(separator: ", "))] unless \(exception.description)."
        case .dashaIntersection(let subjects):
            return "Not automatically applied: intersect result intervals with dasha periods of [\(subjects.joined(separator: ", "))]."
        case .manualJudgement(let label, let details):
            return "Not automatically applied: \(label) - \(details)"
        }
    }
}

public enum MaleficAfflictionException: Sendable, Equatable, CustomStringConvertible {
    case ownsFriendlyHouse
    case ownsExaltedHouse
    case functionalBenefic

    public var description: String {
        switch self {
        case .ownsFriendlyHouse:
            return "the afflicting malefic owns a friendly house"
        case .ownsExaltedHouse:
            return "the afflicting malefic owns an exalted house"
        case .functionalBenefic:
            return "the afflicting malefic functions as a benefic"
        }
    }
}

public struct QuerySugarError: Error, CustomStringConvertible, Sendable {
    public let kind: String
    public let snippet: String
    public let message: String
    public let column: Int?
    public let suggestion: String?

    public init(
        kind: String,
        snippet: String,
        message: String,
        column: Int? = nil,
        suggestion: String? = nil
    ) {
        self.kind = kind
        self.snippet = snippet
        self.message = message
        self.column = column
        self.suggestion = suggestion
    }

    public var description: String {
        var parts = ["\(kind): \(message)"]
        if !snippet.isEmpty { parts.append("snippet: \"\(snippet)\"") }
        if let column { parts.append("column: \(column)") }
        if let suggestion { parts.append("try: \(suggestion)") }
        return parts.joined(separator: " | ")
    }
}
