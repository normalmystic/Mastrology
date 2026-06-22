public struct QuerySugarLexicon: Sendable {
    public private(set) var houseSets: [String: [Int]]
    public private(set) var phraseAliases: [String: String]

    public init(
        houseSets: [String: [Int]] = Self.defaultHouseSets,
        phraseAliases: [String: String] = Self.defaultPhraseAliases
    ) {
        self.houseSets = houseSets.reduce(into: [:]) { result, item in
            result[item.key.lowercased()] = item.value
        }
        self.phraseAliases = phraseAliases.reduce(into: [:]) { result, item in
            result[item.key.lowercased()] = item.value
        }
    }

    public static let `default` = QuerySugarLexicon()

    public func houseSet(_ token: String) -> [Int]? {
        houseSets[token.lowercased()]
    }

    public func phraseAlias(_ phrase: String) -> String? {
        phraseAliases[phrase.lowercased()]
    }

    public mutating func registerHouseSet(_ alias: String, _ houses: [Int]) {
        houseSets[alias.lowercased()] = houses
    }

    public mutating func registerPhraseAlias(_ phrase: String, _ replacement: String) {
        phraseAliases[phrase.lowercased()] = replacement
    }

    public var supportedHouseSets: [String] {
        houseSets.keys.sorted()
    }

    public var supportedPhraseAliases: [String] {
        phraseAliases.keys.sorted()
    }

    public static let defaultHouseSets: [String: [Int]] = [
        "kendra": [1, 4, 7, 10],
        "kendras": [1, 4, 7, 10],
        "trikona": [5, 9],
        "trikonas": [5, 9],
        "kendraortrikona": [1, 4, 5, 7, 9, 10],
        "kendraOrTrikona": [1, 4, 5, 7, 9, 10],
        "dusthana": [6, 8, 12],
        "dusthanas": [6, 8, 12],
        "upachaya": [3, 6, 10, 11],
        "upachayas": [3, 6, 10, 11],
        "panapara": [2, 5, 8, 11],
        "panaparas": [2, 5, 8, 11],
        "apoklima": [3, 6, 9, 12],
        "apoklimas": [3, 6, 9, 12],
    ]

    public static let defaultPhraseAliases: [String: String] = [
        "sign-lord-of": "signlordof",
        "sign lord of": "signlordof",
        "sign lord-of": "signlordof",
        "star-lord-of": "starlordof",
        "star lord of": "starlordof",
        "star lord-of": "starlordof",
        "sub-lord-of": "sublordof",
        "sub lord of": "sublordof",
        "sub lord-of": "sublordof",
        "sub-sub-lord-of": "subsublordof",
        "sub sub lord of": "subsublordof",
        "sub sub-lord-of": "subsublordof",
        "house-lord-of": "houselordof",
        "house lord of": "houselordof",
        "house lord-of": "houselordof",
        "kendra or trikona": "kendraOrTrikona",
        "kendras or trikonas": "kendraOrTrikona",
    ]
}
