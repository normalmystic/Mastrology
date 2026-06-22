// Plugs KP predicates into the grammar via the SearchFactProvider seam. Recognises KP
// verbs / state keywords; everything else defers to the next provider / built-in handling.
//
// Vocabulary:
// <planet> is sublordof <X> / <planet> sublordof <X> — planet is X's KP sub-lord
// <planet> is subsublordof <X> / <planet> subsublordof <X> — planet is X's sub-sub-lord
// <planet> signifies <house> — planet signifies a house
// <planet> is ruling / <planet> rulingplanet — planet is a ruling planet

public struct KPFactProvider: SearchFactProvider {
    public init() {}
    public var name: String { "kp" }

    public func makeFact(verb: String, subject: PlanetOperand, rest: [String],
                         parsing: any FactParsing) throws -> (any SearchFact)? {
        switch verb {
        case "signifies", "signifieshouse":
            return KPSignifiesFact(subject: subject, house: try parsing.requireInt(rest.first, "house"))
        case "rulingplanet":
            return KPRulingPlanetFact(subject: subject)
 // Allow the `is` to be omitted on the lordship-identity forms.
        case "sublordof":
            return LordshipIdentityFact(subject: subject, derived: try parsing.parseDerivedOperand(keyword: verb, rest: rest))
        case "subsublordof":
            return LordshipIdentityFact(subject: subject, derived: try parsing.parseDerivedOperand(keyword: verb, rest: rest))
        default:
            return nil
        }
    }

    public func makeState(keyword: String, subject: PlanetOperand, rest: [String],
                          parsing: any FactParsing) throws -> (any SearchFact)? {
        switch keyword {
        case "sublordof":
            return LordshipIdentityFact(subject: subject, derived: try parsing.parseDerivedOperand(keyword: keyword, rest: rest))
        case "subsublordof":
            return LordshipIdentityFact(subject: subject, derived: try parsing.parseDerivedOperand(keyword: keyword, rest: rest))
        case "ruling", "rulingplanet":
            return KPRulingPlanetFact(subject: subject)
        default:
            return nil
        }
    }
}
