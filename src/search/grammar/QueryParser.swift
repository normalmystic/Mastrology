// The parser-agnostic seam. The engine only ever sees `QueryParser`, so the backend is
// invisible downstream. The committed primary backend is `PegexQueryParser`, which uses
// the pegex PegexBuilder result builders for the boolean layer (and/or/not + grouping)
// and hands fact atoms (space-separated word runs) to `FactFactory`.

import Foundation
import Parsing
import PegexBuilder

/// A parse failure carrying a human-readable message (and column where known).
public struct QueryParseError: Error, CustomStringConvertible, Sendable {
    public let message: String
    public let column: Int?
    public init(_ message: String, column: Int? = nil) {
        self.message = message
        self.column = column
    }
    public var description: String {
        if let c = column { return "Parse error at column \(c): \(message)" }
        return "Parse error: \(message)"
    }
}

/// A query-string → AST parser.
public protocol QueryParser: Sendable {
    func parse(_ query: String) throws -> QueryExpression
}

/// The pegex-backed parser (committed primary backend).
public struct PegexQueryParser: QueryExpansionProviding {
    public let factory: FactFactory
    public let sugarLexicon: QuerySugarLexicon

    public init(lexicon: SearchLexicon = .shared,
                sugarLexicon: QuerySugarLexicon = .default,
                defaultOrb: Double = 3.0) {
        self.factory = FactFactory(lexicon: lexicon, defaultOrb: defaultOrb)
        self.sugarLexicon = sugarLexicon
    }

    public init(factory: FactFactory, sugarLexicon: QuerySugarLexicon = .default) {
        self.factory = factory
        self.sugarLexicon = sugarLexicon
    }

    public func parse(_ query: String) throws -> QueryExpression {
        try parseExpanded(query).expression
    }

    public func parseExpanded(_ query: String) throws -> ParsedQuery {
        let draft = try QuerySugarExpander(lexicon: factory.lexicon, sugarLexicon: sugarLexicon).expand(query)
        do {
            let expression = try parseCanonical(draft.canonicalQuery)
            return ParsedQuery(
                originalQuery: draft.originalQuery,
                expandedQuery: draft.expandedQuery,
                canonicalQuery: draft.canonicalQuery,
                expression: expression,
                postFilterDescriptors: draft.postFilterDescriptors,
                expansionNotes: draft.expansionNotes,
                expansionSteps: draft.expansionSteps
            )
        } catch let e as QueryParseError {
            throw QueryParseError(
                "\(e.description) | original: \"\(draft.originalQuery)\" | expanded: \"\(draft.expandedQuery)\" | canonical: \"\(draft.canonicalQuery)\"",
                column: e.column
            )
        }
    }

    private func parseCanonical(_ query: String) throws -> QueryExpression {
        let factory = self.factory
        let expr = makeExpression(factory: factory)
        var input = Substring(query)
        do {
            let result = try expr.parse(&input)
 // Anything left must be whitespace.
            let rest = input.drop(while: { $0.isWhitespace })
            if !rest.isEmpty {
                throw QueryParseError("unexpected trailing input '\(rest)'", column: query.count - rest.count)
            }
            return result
        } catch let e as QueryParseError {
            throw e
        } catch let e as FactParseError {
            throw QueryParseError(e.description)
        } catch {
            throw QueryParseError("\(error)")
        }
    }

 // MARK: - Grammar

    private func makeExpression(factory: FactFactory) -> AnyParser<Substring, QueryExpression> {
        Recursive<Substring, QueryExpression> { ref in
            let atom = AnyParser<Substring, QueryExpression> { input in
                var s = input
                Self.skipWS(&s)
                guard let firstChar = s.first else {
                    throw FactParseError("expected a predicate")
                }
 // Parenthesized sub-expression.
                if firstChar == "(" {
                    s.removeFirst()
                    let inner = try ref.parse(&s)
                    Self.skipWS(&s)
                    guard s.first == ")" else { throw FactParseError("expected ')'") }
                    s.removeFirst()
                    input = s
                    return inner
                }
 // Aggregate: count(...) / any(...) / all(...).
                if let agg = try Self.parseAggregate(&s, factory: factory) {
                    input = s
                    return .fact(agg)
                }
 // Fact atom = a run of words up to a reserved keyword / paren.
                let atomString = Self.scanFactAtom(&s)
                guard !atomString.isEmpty else { throw FactParseError("expected a predicate") }
                let fact = try factory.make(atomString)
                input = s
                return .fact(fact)
            }

            return PrecedenceGroup<Substring, QueryExpression>(atom: atom) {
                AtomLevel { atom }
                PrefixLevel(precedence: 3, Skip { OptionalWhitespace<Substring>(); Keyword<Substring>("not") }) { (e: QueryExpression) in
                    .not(e)
                }
                InfixLeftLevel(precedence: 2, Skip { OptionalWhitespace<Substring>(); Keyword<Substring>("and") }) { (l: QueryExpression, r: QueryExpression) in
                    .and(l, r)
                }
                InfixLeftLevel(precedence: 1, Skip { OptionalWhitespace<Substring>(); Keyword<Substring>("or") }) { (l: QueryExpression, r: QueryExpression) in
                    .or(l, r)
                }
            }.eraseToAnyParser()
        }.eraseToAnyParser()
    }

 // MARK: - Scanners

    private static let reserved: Set<String> = ["and", "or", "not"]

    static func skipWS(_ s: inout Substring) {
        while let c = s.first, c.isWhitespace { s.removeFirst() }
    }

    static func readWord(_ s: inout Substring) -> String {
        var w = ""
        while let c = s.first, !c.isWhitespace, c != "(", c != ")" {
            w.append(c)
            s.removeFirst()
        }
        return w
    }

    static func peekWordLower(_ s: Substring) -> String {
        var copy = s
        skipWS(&copy)
        return readWord(&copy).lowercased()
    }

 /// Consume a maximal run of fact words, stopping before a reserved keyword/paren.
    static func scanFactAtom(_ s: inout Substring) -> String {
        var words: [String] = []
        while true {
            var work = s
            skipWS(&work)
            guard let c = work.first else { break }
            if c == "(" || c == ")" { break }
            let word = readWord(&work)
            if word.isEmpty { break }
            if reserved.contains(word.lowercased()) { break }
            words.append(word)
            s = work
        }
        return words.joined(separator: " ")
    }

 /// Try to parse a count/any/all aggregate. Returns nil if the input is not an aggregate.
    static func parseAggregate(_ s: inout Substring, factory: FactFactory) throws -> (any SearchFact)? {
        var work = s
        skipWS(&work)
        let kw = peekWordLower(work)
        guard kw == "count" || kw == "any" || kw == "all" else { return nil }
        _ = readWord(&work)
        skipWS(&work)
        guard work.first == "(" else { return nil }
        work.removeFirst()

        var depth = 1
        var inner = ""
        while let c = work.first {
            work.removeFirst()
            if c == "(" { depth += 1 }
            else if c == ")" { depth -= 1; if depth == 0 { break } }
            if depth > 0 { inner.append(c) }
        }
        guard depth == 0 else { throw FactParseError("unbalanced parentheses in \(kw)()") }

        let innerTokens = inner.split(whereSeparator: { $0 == " " || $0 == "\t" }).map(String.init)
        guard let groupTok = innerTokens.first, let group = factory.parseGroup(groupTok) else {
            throw FactParseError("\(kw)(...) needs a group: benefics, malefics, or planets")
        }
        let predicateTokens = Array(innerTokens.dropFirst())

        let mode: AggregateMode
        switch kw {
        case "any": mode = .any
        case "all": mode = .all
        default:
            skipWS(&work)
            let opWord = readWord(&work)
            guard let op = ComparisonOp.from(opWord) else {
                throw FactParseError("count(...) needs a comparison, e.g. count(malefics in 8) >= 2")
            }
            skipWS(&work)
            let numWord = readWord(&work)
            guard let n = Int(numWord) else { throw FactParseError("count(...) needs a number") }
            mode = .count(op, n)
        }

        s = work
        return AggregateFact(group: group, predicateTokens: predicateTokens, mode: mode, factory: factory)
    }
}
