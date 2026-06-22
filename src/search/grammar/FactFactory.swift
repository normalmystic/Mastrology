// Turns a fact atom (a run of space-separated words) into a concrete SearchFact. The
// boolean structure (and/or/not/grouping) is handled by the parser; this factory owns the
// interior token grammar for every predicate family.

import Foundation

/// A parse failure with an optional "did you mean" suggestion.
public struct FactParseError: Error, CustomStringConvertible, Sendable {
    public let message: String
    public let suggestion: String?
    public init(_ message: String, suggestion: String? = nil) {
        self.message = message
        self.suggestion = suggestion
    }
    public var description: String {
        if let s = suggestion { return "\(message) — did you mean \"\(s)\"?" }
        return message
    }
}

public struct FactFactory: Sendable, FactParsing {
    public let lexicon: SearchLexicon
    public let defaultOrb: Double
 /// System-specific predicate providers, consulted before built-in handling so new
 /// systems (KP today; others later) extend the grammar without editing it.
    public let providers: [any SearchFactProvider]

    public init(lexicon: SearchLexicon = .shared,
                defaultOrb: Double = 3.0,
                providers: [any SearchFactProvider] = FactFactory.defaultProviders) {
        self.lexicon = lexicon
        self.defaultOrb = defaultOrb
        self.providers = providers
    }

 /// Providers registered out of the box. KP plugs in here.
    public static let defaultProviders: [any SearchFactProvider] = [KPFactProvider()]

 // MARK: - Entry

 /// Build a fact from a raw atom string.
    public func make(_ atom: String) throws -> any SearchFact {
        let atomTokens = atom.split(whereSeparator: { $0 == " " || $0 == "\t" }).map(String.init)
        guard !atomTokens.isEmpty else { throw FactParseError("empty predicate") }
        return try make(tokens: atomTokens)
    }

    public func make(tokens rawTokens: [String]) throws -> any SearchFact {
        let tokens = rawTokens

 // Divisional scope prefix: `in <division> <fact...>`.
        if tokens.count >= 3, tokens[0].lowercased() == "in", let div = lexicon.division(tokens[1]) {
            let inner = try make(tokens: Array(tokens.dropFirst(2)))
            return ScopedFact(scope: div, inner: inner)
        }

        let head = tokens[0].lowercased()

 // System providers get first refusal on standalone heads.
        for provider in providers {
            if let f = try provider.makeStandalone(head: head, tokens: tokens, parsing: self) { return f }
        }

 // Standalone panchang / changes verbs (no subject operand).
        if let f = try panchangFact(head: head, tokens: tokens) { return f }

 // Subject-led predicates.
        var i = 0
        let subject = try parseOperand(tokens, &i)
        guard i < tokens.count else { throw FactParseError("'\(tokens[0])' needs a predicate") }
        return try makePredicate(subject: subject, tokens: Array(tokens[i...]))
    }

 // MARK: - Subject-led predicate

 /// Build a predicate for an already-resolved subject from the remaining tokens.
    public func makePredicate(subject: PlanetOperand, tokens: [String]) throws -> any SearchFact {
        guard let verbRaw = tokens.first else { throw FactParseError("missing predicate verb") }
        let verb = verbRaw.lowercased()
        var rest = Array(tokens.dropFirst())

 // System providers get first refusal on subject-led verbs.
        for provider in providers {
            if let f = try provider.makeFact(verb: verb, subject: subject, rest: rest, parsing: self) { return f }
        }

        switch verb {
        case "in":
            return try positionFact(subject: subject, rest: &rest)

        case "is":
            return try stateFact(subject: subject, stateTokens: rest)

        case "exalted", "exalt", "exa", "debilitated", "debilitate", "deb",
             "retrograde", "retro", "malefic", "benefic", "starlordof", "signlordof":
 // Allow the `is` to be omitted.
            return try stateFact(subject: subject, stateTokens: [verb] + rest)

        case "with", "samesign", "conjunct1":
            return SameSignFact(subject: subject, other: try parseSingleOperand(rest))
        case "samestar":
            return SameStarFact(subject: subject, other: try parseSingleOperand(rest))
        case "samestar28":
            return SameStar28Fact(subject: subject, other: try parseSingleOperand(rest))
        case "ahead":
            return AheadFact(subject: subject, other: try parseSingleOperand(rest))
        case "behind":
            return BehindFact(subject: subject, other: try parseSingleOperand(rest))

        case "speed":
            return SpeedFact(subject: subject, speedClass: try speedClass(rest.first))

        case "aspects":
            return try aspectFact(subject: subject, rest: rest, verb: "aspects")
        case "degaspects":
            return try degreeAspectFact(subject: subject, rest: rest, verb: "degaspects", defaultMode: .any)
        case "conjoins", "conjunct", "conj":
            return try degreeAspectFact(subject: subject, rest: rest, verb: "conjoins", defaultMode: .conjunction)
        case "afflicts":
            return try degreeAspectFact(subject: subject, rest: rest, verb: "afflicts", defaultMode: .affliction)
        case "star28aspects":
            return Star28AspectFact(subject: subject, other: try parseSingleOperand(rest))

        case "vedha", "starvedha":
            return StarVedhaFact(subject: subject, other: try parseSingleOperand(rest))
        case "signvedha":
            return SignVedhaFact(subject: subject, sign: try requireSign(rest.first))

        case "changes":
            return try changesFact(subject: subject, rest: rest)

        default:
 // Numeric comparison / range on a property.
            if let property = FactProperty.from(verb) {
                return try comparisonFact(subject: subject, property: property, rest: rest)
            }
            throw FactParseError("unknown predicate '\(verbRaw)'", suggestion: suggestion(for: verbRaw))
        }
    }

 // MARK: - Position

    private func positionFact(subject: PlanetOperand, rest: inout [String]) throws -> any SearchFact {
        guard let first = rest.first?.lowercased() else { throw FactParseError("'in' needs a target") }
        switch first {
        case "decanate", "drekkana", "dec":
            return DecanateFact(subject: subject, decanate: try requireInt(rest.dropFirst().first, "decanate"))
        case "half", "signhalf":
            return SignHalfFact(subject: subject, half: try requireInt(rest.dropFirst().first, "half"))
        case "moolatrikona", "mt", "moolthrikona":
            return MoolaTrikonaFact(subject: subject)
        case "own", "ownsign", "swakshetra":
            return OwnSignFact(subject: subject)
        case "friendly", "friendlysign", "friend", "friendsign":
            return SignRelationshipFact(subject: subject, relationship: .friend)
        case "enemy", "enemysign":
            return SignRelationshipFact(subject: subject, relationship: .enemy)
        case "neutral", "neutralsign":
            return SignRelationshipFact(subject: subject, relationship: .neutral)
        default:
            break
        }
        if let sign = lexicon.sign(first) {
 // Optional explicit degree range: `in aries 15 30`.
            let nums = rest.dropFirst().compactMap { Double($0) }
            if nums.count >= 2 {
                return SignFact(subject: subject, sign: sign, degreeRange: nums[0]...nums[1])
            }
            return SignFact(subject: subject, sign: sign)
        }
        if let star = lexicon.star27(first) {
            return StarFact(subject: subject, star: star)
        }
        if let house = lexicon.house(first) {
 // Optional `from <ref>`.
            var ref: PlanetOperand = .body(.lagna, subject.source)
            let tail = Array(rest.dropFirst())
            if let idx = tail.firstIndex(where: { $0.lowercased() == "from" }), idx + 1 < tail.count {
                ref = try parseSingleOperand(Array(tail[(idx + 1)...]))
            }
            return HouseFact(subject: subject, house: house, reference: ref)
        }
        throw FactParseError("unknown position target '\(rest.first ?? "")'", suggestion: suggestion(for: rest.first ?? ""))
    }

 // MARK: - State / dignity / lordship

    private func stateFact(subject: PlanetOperand, stateTokens: [String]) throws -> any SearchFact {
        guard let kw = stateTokens.first?.lowercased() else { throw FactParseError("'is' needs a state") }
        let tail = Array(stateTokens.dropFirst())

 // System providers get first refusal on state keywords.
        for provider in providers {
            if let f = try provider.makeState(keyword: kw, subject: subject, rest: tail, parsing: self) { return f }
        }

        if let compactHouseDerived = parseHousePrefixedDerived(kw, source: subject.source) {
            return LordshipIdentityFact(subject: subject, derived: compactHouseDerived)
        }
        if let house = lexicon.house(kw),
           let (derived, consumed) = parseHouseDerivedSuffix(tokens: stateTokens, start: 1, house: house, source: subject.source),
           consumed == tail.count {
            return LordshipIdentityFact(subject: subject, derived: derived)
        }

        switch kw {
        case "exalted", "exalt", "exa":
            return DignityFact(subject: subject, kind: .exalted)
        case "debilitated", "debilitate", "deb":
            return DignityFact(subject: subject, kind: .debilitated)
        case "retrograde", "retro":
            return DignityFact(subject: subject, kind: .retrograde)
        case "malefic":
            return MaleficBeneficFact(subject: subject, wantBenefic: false)
        case "benefic":
            return MaleficBeneficFact(subject: subject, wantBenefic: true)
        case "starlordof":
            return LordshipIdentityFact(subject: subject, derived: try parseDerivedOperand(keyword: kw, rest: tail))
        case "signlordof":
            return LordshipIdentityFact(subject: subject, derived: try parseDerivedOperand(keyword: kw, rest: tail))
        default:
            throw FactParseError("unknown state '\(stateTokens.first ?? "")'", suggestion: suggestion(for: stateTokens.first ?? ""))
        }
    }

 // MARK: - Aspects

    private func aspectFact(subject: PlanetOperand, rest: [String], verb: String) throws -> any SearchFact {
        guard let first = rest.first else { throw FactParseError("'aspects' needs a target") }
 // `aspects <aspectKind> <body>` = specific degree aspect.
        if let kind = aspectKind(first.lowercased()) {
            let (orb, operandTokens) = extractOrb(Array(rest.dropFirst()))
            return DegreeAspectFact(subject: subject, other: try parseSingleOperand(operandTokens),
                                    mode: .specific(kind), verb: verb, orbOverride: orb)
        }
 // `aspects <body>` = Vedic sign graha-drishti.
        return GrahaDristiFact(subject: subject, other: try parseSingleOperand(rest))
    }

    private func degreeAspectFact(subject: PlanetOperand, rest: [String], verb: String,
                                  defaultMode: DegreeAspectFact.Mode) throws -> any SearchFact {
        var tokens = rest
        var mode = defaultMode
        if let first = tokens.first?.lowercased() {
            if first == "major" { mode = .major; tokens = Array(tokens.dropFirst()) }
            else if first == "minor" { mode = .minor; tokens = Array(tokens.dropFirst()) }
            else if let kind = aspectKind(first) { mode = .specific(kind); tokens = Array(tokens.dropFirst()) }
        }
        let (orb, operandTokens) = extractOrb(tokens)
        return DegreeAspectFact(subject: subject, other: try parseSingleOperand(operandTokens),
                                mode: mode, verb: verb, orbOverride: orb)
    }

 /// Pulls a trailing `within N` orb override out of the token list.
    private func extractOrb(_ tokens: [String]) -> (Double?, [String]) {
        if let idx = tokens.firstIndex(where: { $0.lowercased() == "within" }), idx + 1 < tokens.count,
           let v = Double(tokens[idx + 1]) {
            var remaining = tokens
            remaining.removeSubrange(idx...(idx + 1))
            return (v, remaining)
        }
        return (nil, tokens)
    }

    private func aspectKind(_ token: String) -> DegreeAspect.Kind? {
        switch token {
        case "conjunction", "conjunct", "conj": return .conjunction
        case "semisextile": return .semiSextile
        case "semiquintile": return .semiQuintile
        case "semisquare": return .semiSquare
        case "sextile": return .sextile
        case "quintile": return .quintile
        case "square": return .square
        case "tredecile": return .tredecile
        case "trine": return .trine
        case "sesquare": return .sesquare
        case "biquintile": return .biQuintile
        case "quincunx": return .quincunx
        case "opposition", "oppose": return .opposition
        default: return nil
        }
    }

 // MARK: - Changes

    private func changesFact(subject: PlanetOperand, rest: [String]) throws -> any SearchFact {
        guard case .body(let id, _) = subject else {
            throw FactParseError("'changes' requires a planet subject")
        }
        guard let kw = rest.first?.lowercased() else { throw FactParseError("'changes' needs sign|star|pada") }
        switch kw {
        case "sign": return PlanetChangesFact(body: id, kind: .sign)
        case "star", "nakshatra": return PlanetChangesFact(body: id, kind: .star)
        case "pada": return PlanetChangesFact(body: id, kind: .pada)
        default: throw FactParseError("'changes' expects sign|star|pada, got '\(rest.first ?? "")'")
        }
    }

 // MARK: - Comparison / range

    private func comparisonFact(subject: PlanetOperand, property: FactProperty, rest: [String]) throws -> any SearchFact {
        guard let opTok = rest.first?.lowercased() else { throw FactParseError("'\(property.rawValue)' needs a comparison") }
        if opTok == "in" {
            guard let rangeTok = rest.dropFirst().first, let (lo, hi) = parseRange(rangeTok) else {
                throw FactParseError("expected a range like 1..3 after '\(property.rawValue) in'")
            }
            return RangeFact(subject: subject, property: property, lower: lo, upper: hi)
        }
        guard let op = ComparisonOp.from(opTok) else {
            throw FactParseError("unknown comparison operator '\(rest.first ?? "")'")
        }
        guard let valTok = rest.dropFirst().first, let value = Double(valTok) else {
            throw FactParseError("expected a number after '\(opTok)'")
        }
        return ComparisonFact(subject: subject, property: property, op: op, value: value)
    }

    private func parseRange(_ token: String) -> (Double, Double)? {
        let parts = token.components(separatedBy: "..")
        guard parts.count == 2, let a = Double(parts[0]), let b = Double(parts[1]) else { return nil }
        return (a, b)
    }

 // MARK: - Panchang / standalone

    private func panchangFact(head: String, tokens: [String]) throws -> (any SearchFact)? {
        func isChanges(_ t: [String]) -> Bool { t.dropFirst().first?.lowercased() == "changes" }
        switch head {
        case "tithi":
            if isChanges(tokens) { return PanchangChangesFact(kind: .tithi) }
            return TithiFact(number: try requireInt(tokens.dropFirst().first, "tithi"))
        case "karana":
            if isChanges(tokens) { return PanchangChangesFact(kind: .karana) }
            return KaranaFact(number: try requireInt(tokens.dropFirst().first, "karana"))
        case "yoga":
            if isChanges(tokens) { return PanchangChangesFact(kind: .yoga) }
            return YogaFact(number: try requireInt(tokens.dropFirst().first, "yoga"))
        case "horai", "hora":
            if isChanges(tokens) { return DayDivisionChangesFact(kind: .horai) }
            return HoraiFact(lord: try requireBody(tokens.dropFirst().first))
        case "kala", "kaala", "kaalam":
            if isChanges(tokens) { return DayDivisionChangesFact(kind: .kala) }
            return KalaFact(lord: try requireBody(tokens.dropFirst().first))
        case "day", "weekday":
            return WeekdayFact(weekdayRaw: try requireWeekday(tokens.dropFirst().first))
        case "daytime":
            let v = tokens.dropFirst().first?.lowercased() ?? "day"
            return DaytimeFact(isDay: v != "night")
        default:
            return nil
        }
    }

 // MARK: - Operand parsing

 /// Parse an operand starting at `i`, advancing `i` past the consumed tokens.
    func parseOperand(_ tokens: [String], _ i: inout Int) throws -> PlanetOperand {
        guard i < tokens.count else { throw FactParseError("expected a planet") }
        var source: ChartSource = .transit
        let lw = tokens[i].lowercased()
        if lw == "transit" { source = .transit; i += 1 }
        else if lw == "natal" { source = .natal; i += 1 }

        guard i < tokens.count else { throw FactParseError("expected a planet after '\(tokens[i - 1])'") }
        let word = tokens[i].lowercased()

        if word == "starlordof" {
            i += 1
            if let house = parseHouseOperand(tokens, &i) {
                return .houseStarLordOf(house, source)
            }
            let inner = try parseOperand(tokens, &i)
            return .starLordOf(inner)
        }
        if word == "signlordof" {
            i += 1
            if let house = parseHouseOperand(tokens, &i) {
                return .houseSignLordOf(house, source)
            }
            let inner = try parseOperand(tokens, &i)
            return .signLordOf(inner)
        }
        if word == "lordof" || word == "houselordof" {
            i += 1
            guard let house = parseHouseOperand(tokens, &i) else {
                throw FactParseError("'\(word)' needs a house number")
            }
            return .houseSignLordOf(house, source)
        }
        if word == "sublordof" {
            i += 1
            if let house = parseHouseOperand(tokens, &i) {
                return .houseSubLordOf(house, source)
            }
            let inner = try parseOperand(tokens, &i)
            return .subLordOf(inner)
        }
        if word == "subsublordof" {
            i += 1
            if let house = parseHouseOperand(tokens, &i) {
                return .houseSubSubLordOf(house, source)
            }
            let inner = try parseOperand(tokens, &i)
            return .subSubLordOf(inner)
        }
        if let compact = parseCompactHouseLord(word, source: source) {
            i += 1
            return compact
        }
        if let house = lexicon.house(word),
           let (operand, consumed) = parseHouseDerivedSuffix(tokens: tokens, start: i + 1, house: house, source: source) {
            i += 1 + consumed
            return operand
        }
        if let compact = parseHousePrefixedDerived(word, source: source) {
            i += 1
            return compact
        }
        if let id = lexicon.body(word) {
            i += 1
            return .body(id, source)
        }
        throw FactParseError("unknown planet '\(tokens[i])'", suggestion: suggestion(for: tokens[i]))
    }

 /// Parse exactly one operand from a token list (ignores trailing tokens).
    public func parseSingleOperand(_ tokens: [String]) throws -> PlanetOperand {
        var i = 0
        return try parseOperand(tokens, &i)
    }

    public func parseDerivedOperand(keyword: String, rest: [String]) throws -> PlanetOperand {
        var i = 0
        var source: ChartSource = .transit
        if i < rest.count {
            let first = rest[i].lowercased()
            if first == "transit" { source = .transit; i += 1 }
            else if first == "natal" { source = .natal; i += 1 }
        }
        if let house = parseHouseOperand(rest, &i), i == rest.count {
            switch keyword.lowercased() {
            case "starlordof":
                return .houseStarLordOf(house, source)
            case "signlordof", "lordof", "houselordof":
                return .houseSignLordOf(house, source)
            case "sublordof":
                return .houseSubLordOf(house, source)
            case "subsublordof":
                return .houseSubSubLordOf(house, source)
            default:
                break
            }
        }

        let inner = try parseSingleOperand(rest)
        switch keyword.lowercased() {
        case "starlordof":
            return .starLordOf(inner)
        case "signlordof", "lordof", "houselordof":
            return .signLordOf(inner)
        case "sublordof":
            return .subLordOf(inner)
        case "subsublordof":
            return .subSubLordOf(inner)
        default:
            throw FactParseError("unknown derived operand '\(keyword)'", suggestion: suggestion(for: keyword))
        }
    }

    private func parseHouseOperand(_ tokens: [String], _ i: inout Int) -> Int? {
        guard i < tokens.count, let house = lexicon.house(tokens[i]) else { return nil }
        i += 1
        return house
    }

    private func parseCompactHouseLord(_ word: String, source: ChartSource) -> PlanetOperand? {
        let prefixes: [(String, (Int, ChartSource) -> PlanetOperand)] = [
            ("subsublordof", { .houseSubSubLordOf($0, $1) }),
            ("sublordof", { .houseSubLordOf($0, $1) }),
            ("starlordof", { .houseStarLordOf($0, $1) }),
            ("signlordof", { .houseSignLordOf($0, $1) }),
            ("houselordof", { .houseSignLordOf($0, $1) }),
            ("lordof", { .houseSignLordOf($0, $1) }),
        ]
        for (prefix, build) in prefixes where word.hasPrefix(prefix) {
            let suffix = String(word.dropFirst(prefix.count))
            if let house = lexicon.house(suffix) {
                return build(house, source)
            }
        }
        return nil
    }

    private func parseHousePrefixedDerived(_ word: String, source: ChartSource) -> PlanetOperand? {
        for alias in lexicon.houses.keys.sorted(by: { $0.count > $1.count }) where word.hasPrefix(alias) {
            let suffix = String(word.dropFirst(alias.count))
            if let house = lexicon.house(alias),
               let operand = parseHouseDerivedSuffix(house: house, suffix: suffix, source: source) {
                return operand
            }
        }
        return nil
    }

    private func parseHouseDerivedSuffix(
        tokens: [String],
        start: Int,
        house: Int,
        source: ChartSource
    ) -> (PlanetOperand, Int)? {
        guard start < tokens.count else { return nil }
        let one = tokens[start].lowercased()
        if let operand = parseHouseDerivedSuffix(house: house, suffix: one, source: source) {
            return (operand, 1)
        }
        guard start + 1 < tokens.count else { return nil }
        let two = "\(one)\(tokens[start + 1].lowercased())"
        if let operand = parseHouseDerivedSuffix(house: house, suffix: two, source: source) {
            return (operand, 2)
        }
        guard start + 2 < tokens.count else { return nil }
        let three = "\(one)\(tokens[start + 1].lowercased())\(tokens[start + 2].lowercased())"
        if let operand = parseHouseDerivedSuffix(house: house, suffix: three, source: source) {
            return (operand, 3)
        }
        return nil
    }

    private func parseHouseDerivedSuffix(house: Int, suffix raw: String, source: ChartSource) -> PlanetOperand? {
        switch raw.lowercased().replacingOccurrences(of: "-", with: "") {
        case "lord", "houselord", "signlord", "signlordof":
            return .houseSignLordOf(house, source)
        case "starlord", "starlordof":
            return .houseStarLordOf(house, source)
        case "sublord", "sublordof":
            return .houseSubLordOf(house, source)
        case "subsublord", "subsublordof", "subsub", "subsubof":
            return .houseSubSubLordOf(house, source)
        default:
            return nil
        }
    }

 // MARK: - Group operands (for aggregates)

    func parseGroup(_ token: String) -> GrahaGroup? {
        GrahaGroup(rawValue: token.lowercased())
    }

 // MARK: - Small requires

    public func requireInt(_ token: String?, _ what: String) throws -> Int {
        guard let t = token, let n = Int(t) else { throw FactParseError("'\(what)' needs a number") }
        return n
    }
    private func requireSign(_ token: String?) throws -> ZodiacSign.Name {
        guard let t = token, let s = lexicon.sign(t) else { throw FactParseError("unknown sign '\(token ?? "")'", suggestion: token.flatMap(suggestion(for:))) }
        return s
    }
    public func requireBody(_ token: String?) throws -> GrahaId {
        guard let t = token, let b = lexicon.body(t) else { throw FactParseError("unknown planet '\(token ?? "")'", suggestion: token.flatMap(suggestion(for:))) }
        return b
    }
    private func requireWeekday(_ token: String?) throws -> Int {
        guard let t = token, let w = lexicon.weekday(t) else { throw FactParseError("unknown weekday '\(token ?? "")'") }
        return w.rawValue
    }
    private func speedClass(_ token: String?) throws -> SpeedClass {
        switch token?.lowercased() {
        case "vfast", "veryfast", "vf": return .veryFast
        case "fast", "f": return .fast
        case "slow", "s": return .slow
        case "normal", "n", "mean": return .normal
        default: throw FactParseError("speed expects vfast|fast|slow|normal")
        }
    }

 // MARK: - Did-you-mean

    public func suggestion(for word: String) -> String? {
        let lw = word.lowercased()
        var best: (String, Int)?
        for cand in lexicon.allWords {
            let d = Self.levenshtein(lw, cand)
            if best == nil || d < best!.1 { best = (cand, d) }
        }
        if let b = best, b.1 <= 2, b.1 < lw.count { return b.0 }
        return nil
    }

    static func levenshtein(_ a: String, _ b: String) -> Int {
        let a = Array(a), b = Array(b)
        var dp = Array(0...b.count)
        for i in 1...max(a.count, 1) {
            var prev = dp[0]
            dp[0] = i
            if a.isEmpty { break }
            for j in 1...max(b.count, 1) {
                if b.isEmpty { break }
                let temp = dp[j]
                dp[j] = a[i - 1] == b[j - 1] ? prev : Swift.min(prev, dp[j], dp[j - 1]) + 1
                prev = temp
            }
        }
        return dp[b.count]
    }
}
