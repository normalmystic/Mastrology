// The extensibility seam for adding new astrology systems to the query grammar. Each
// system contributes a provider that recognises its own predicate verbs / state keywords /
// standalone heads and builds the corresponding facts. The built-in Vedic, panchang, SBC
// and comparison predicates are handled directly by `FactFactory`; KP (and any future
// system) plugs in here so no core grammar code needs to change.

/// The shared parsing utilities a provider needs to turn tokens into facts. `FactFactory`
/// is the concrete implementation.
public protocol FactParsing: Sendable {
    var lexicon: SearchLexicon { get }
    var defaultOrb: Double { get }
 /// Parse exactly one operand (handles transit/natal + lord-of chains).
    func parseSingleOperand(_ tokens: [String]) throws -> PlanetOperand
 /// Parse a derived lord operand such as `starlordof 10th` or `sublordof moon`.
 /// House arguments resolve to house/cusp lords directly; body/derived arguments
 /// wrap the parsed inner operand.
    func parseDerivedOperand(keyword: String, rest: [String]) throws -> PlanetOperand
    func requireInt(_ token: String?, _ what: String) throws -> Int
    func requireBody(_ token: String?) throws -> GrahaId
    func suggestion(for word: String) -> String?
}

/// Contributes the predicates of one astrology system to the grammar. Return `nil` from any
/// hook to defer to the next provider / built-in handling.
public protocol SearchFactProvider: Sendable {
 /// A label for diagnostics (e.g. "kp").
    var name: String { get }

 /// A subject-led predicate: `<subject> <verb> <rest...>`.
    func makeFact(verb: String, subject: PlanetOperand, rest: [String], parsing: any FactParsing) throws -> (any SearchFact)?

 /// A state keyword after `is` (or a bare state verb): `<subject> is <keyword> <rest...>`.
    func makeState(keyword: String, subject: PlanetOperand, rest: [String], parsing: any FactParsing) throws -> (any SearchFact)?

 /// A standalone, subject-free predicate led by `head`: `<head> <tokens...>`.
    func makeStandalone(head: String, tokens: [String], parsing: any FactParsing) throws -> (any SearchFact)?
}

public extension SearchFactProvider {
    func makeFact(verb: String, subject: PlanetOperand, rest: [String], parsing: any FactParsing) throws -> (any SearchFact)? { nil }
    func makeState(keyword: String, subject: PlanetOperand, rest: [String], parsing: any FactParsing) throws -> (any SearchFact)? { nil }
    func makeStandalone(head: String, tokens: [String], parsing: any FactParsing) throws -> (any SearchFact)? { nil }
}
