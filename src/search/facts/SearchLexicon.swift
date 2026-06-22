// Registerable synonym tables mapping query words to domain entities. The vocabulary is
// drawn from the search lexicon tables tables, expressed for the natural
// spaced syntax. All tables are extensible via the `register*` methods.

public struct SearchLexicon: Sendable {
    public private(set) var bodies: [String: GrahaId]
    public private(set) var signs: [String: ZodiacSign.Name]
    public private(set) var stars27: [String: Nakshatra27.Name]
    public private(set) var stars28: [String: Nakshatra28.Name]
    public private(set) var houses: [String: Int]
    public private(set) var divisions: [String: DivisionalChartKind]
 /// Stored as `Weekday.rawValue` so the lexicon stays `Sendable`.
    public private(set) var weekdays: [String: Int]

    public init() {
        bodies = Self.defaultBodies
        signs = Self.defaultSigns
        stars27 = Self.defaultStars27
        stars28 = Self.defaultStars28
        houses = Self.defaultHouses
        divisions = Self.defaultDivisions
        weekdays = Self.defaultWeekdays
    }

    public static let shared = SearchLexicon()

 // MARK: - Resolution

    public func body(_ s: String) -> GrahaId? { bodies[s.lowercased()] }
    public func sign(_ s: String) -> ZodiacSign.Name? { signs[s.lowercased()] }
    public func star27(_ s: String) -> Nakshatra27.Name? { stars27[s.lowercased()] }
    public func star28(_ s: String) -> Nakshatra28.Name? { stars28[s.lowercased()] }
    public func house(_ s: String) -> Int? { houses[s.lowercased()] }
    public func division(_ s: String) -> DivisionalChartKind? { divisions[s.lowercased()] }
    public func weekday(_ s: String) -> Weekday? { weekdays[s.lowercased()].flatMap { Weekday(rawValue: $0) } }

 /// All known vocabulary words, for "did you mean" suggestions.
    public var allWords: [String] {
        var set = Set<String>()
        set.formUnion(bodies.keys)
        set.formUnion(signs.keys)
        set.formUnion(stars27.keys)
        set.formUnion(stars28.keys)
        set.formUnion(divisions.keys)
        set.formUnion(weekdays.keys)
        return set.sorted()
    }

 // MARK: - Registration

    public mutating func registerBody(_ alias: String, _ id: GrahaId) { bodies[alias.lowercased()] = id }
    public mutating func registerSign(_ alias: String, _ name: ZodiacSign.Name) { signs[alias.lowercased()] = name }
    public mutating func registerStar27(_ alias: String, _ name: Nakshatra27.Name) { stars27[alias.lowercased()] = name }
    public mutating func registerStar28(_ alias: String, _ name: Nakshatra28.Name) { stars28[alias.lowercased()] = name }
    public mutating func registerHouse(_ alias: String, _ house: Int) { houses[alias.lowercased()] = house }
    public mutating func registerDivision(_ alias: String, _ kind: DivisionalChartKind) { divisions[alias.lowercased()] = kind }

 // MARK: - Default tables

    private static func table<V>(_ entries: [([String], V)]) -> [String: V] {
        var dict: [String: V] = [:]
        for (aliases, value) in entries {
            for alias in aliases { dict[alias] = value }
        }
        return dict
    }

    static let defaultBodies: [String: GrahaId] = table([
        (["su", "sun"], .sun),
        (["mo", "moo", "moon"], .moon),
        (["ma", "mar", "mars"], .mars),
        (["me", "mer", "merc", "mercury"], .mercury),
        (["ju", "jup", "jupi", "jupiter"], .jupiter),
        (["ve", "ven", "venus"], .venus),
        (["sa", "sat", "saturn"], .saturn),
        (["ra", "rah", "rahu"], .rahu),
        (["ke", "ket", "kethu", "ketu"], .kethu),
        (["la", "lag", "lagna", "ascendant", "ascend", "asc"], .lagna),
        (["ur", "ura", "uranus"], .uranus),
        (["ne", "nep", "neptune"], .neptune),
        (["pl", "plu", "pluto"], .pluto),
    ])

    static let defaultSigns: [String: ZodiacSign.Name] = table([
        (["sign1", "ari", "aries"], .aries),
        (["sign2", "tau", "taurus"], .taurus),
        (["sign3", "gem", "gemini"], .gemini),
        (["sign4", "can", "cancer"], .cancer),
        (["sign5", "leo"], .leo),
        (["sign6", "vir", "virgo"], .virgo),
        (["sign7", "lib", "libra"], .libra),
        (["sign8", "sco", "scorpio"], .scorpio),
        (["sign9", "sag", "sagi", "sagit", "sagittarius"], .sagittarius),
        (["sign10", "cap", "capri", "capricorn"], .capricorn),
        (["sign11", "aqu", "aqa", "aqua", "aqarius", "aquarius"], .aquarius),
        (["sign12", "pis", "pisces"], .pisces),
    ])

    static let defaultStars27: [String: Nakshatra27.Name] = table([
        (["star1", "aswini", "ashwini", "asw"], .Aswini),
        (["star2", "bharani", "bha"], .Bharani),
        (["star3", "krittika", "kri"], .Krittika),
        (["star4", "rohini", "roh"], .Rohini),
        (["star5", "mrigasira", "mrig", "mri"], .Mrigarirsa),
        (["star6", "ardra", "aridra", "aridhra", "arudra", "arudhra"], .Aridra),
        (["star7", "punarvasu", "punar"], .Punarvasu),
        (["star8", "pushyami", "push"], .Pushya),
        (["star9", "ashlesha", "aslesha", "asle", "asl"], .Aslesha),
        (["star10", "makha", "maka", "maga", "magha"], .Makha),
        (["star11", "pphalguni", "pphal"], .PoorvaPhalguni),
        (["star12", "uphalguni", "uphal"], .UttaraPhalguni),
        (["star13", "hastam", "hasta", "hast", "has"], .Hasta),
        (["star14", "chitta", "chitra", "chi"], .Chittra),
        (["star15", "swati", "swat", "swa"], .Swati),
        (["star16", "visakha", "visaka", "vishakha", "vishaka", "visa", "vis"], .Vishaka),
        (["star17", "anuradha", "anurada", "anur", "anu"], .Anuradha),
        (["star18", "jyeshtha", "jyeshta", "jyestha", "jyesta", "jyest", "jye"], .Jyestha),
        (["star19", "moola", "mool"], .Moola),
        (["star20", "pashada", "pasha"], .PoorvaShada),
        (["star21", "uashada", "uasha"], .UttaraShada),
        (["star22", "sravana", "srav", "sra", "shrava", "shra", "shr"], .Sravana),
        (["star23", "dhanishta", "danishta", "dhanista", "danista", "dhani", "dha"], .Dhanishta),
        (["star24", "shatabisha", "shatabisa", "satabisha", "satabisa", "satab", "shatbisha", "satbisha", "shatbisa", "satbisa", "shat", "sha"], .Satabisha),
        (["star25", "pbhadra", "pbhad"], .PoorvaBhadra),
        (["star26", "ubhadra", "ubhad"], .UttaraBhadra),
        (["star27", "revathi", "revati", "reva", "rev"], .Revati),
    ])

    static let defaultStars28: [String: Nakshatra28.Name] = table([
        (["star1", "aswini", "ashwini", "asw"], .Aswini),
        (["star2", "bharani", "bha"], .Bharani),
        (["star3", "krittika", "kri"], .Krittika),
        (["star4", "rohini", "roh"], .Rohini),
        (["star5", "mrigasira", "mrig", "mri"], .Mrigarirsa),
        (["star6", "ardra", "aridra", "aridhra", "arudra", "arudhra"], .Aridra),
        (["star7", "punarvasu", "punar"], .Punarvasu),
        (["star8", "pushyami", "push"], .Pushya),
        (["star9", "ashlesha", "aslesha", "asle", "asl"], .Aslesha),
        (["star10", "makha", "maka", "maga", "magha"], .Makha),
        (["star11", "pphalguni", "pphal"], .PoorvaPhalguni),
        (["star12", "uphalguni", "uphal"], .UttaraPhalguni),
        (["star13", "hastam", "hasta", "hast", "has"], .Hasta),
        (["star14", "chitta", "chitra", "chi"], .Chittra),
        (["star15", "swati", "swat", "swa"], .Swati),
        (["star16", "visakha", "visaka", "vishakha", "vishaka", "visa", "vis"], .Vishaka),
        (["star17", "anuradha", "anurada", "anur", "anu"], .Anuradha),
        (["star18", "jyeshtha", "jyeshta", "jyestha", "jyesta", "jyest", "jye"], .Jyestha),
        (["star19", "moola", "mool"], .Moola),
        (["star20", "pashada", "pasha"], .PoorvaShada),
        (["star21", "uashada", "uasha"], .UttaraShada),
        (["star22", "abhijita", "abhijit", "abhi", "abh"], .Abhijit),
        (["star23", "sravana", "srav", "sra", "shrava", "shra", "shr"], .Sravana),
        (["star24", "dhanishta", "danishta", "dhanista", "danista", "dhani", "dha"], .Dhanishta),
        (["star25", "shatabisha", "shatabisa", "satabisha", "satabisa", "satab", "shatbisha", "satbisha", "shatbisa", "satbisa", "shat", "sha"], .Satabisha),
        (["star26", "pbhadra", "pbhad"], .PoorvaBhadra),
        (["star27", "ubhadra", "ubhad"], .UttaraBhadra),
        (["star28", "revathi", "revati", "reva", "rev"], .Revati),
    ])

    static let defaultHouses: [String: Int] = {
        var dict: [String: Int] = [:]
        for n in 1...12 {
            dict["house\(n)"] = n
            dict["\(n)"] = n
            dict["\(n)\(ordinalSuffix(n))"] = n
        }
        return dict
    }()

    private static func ordinalSuffix(_ n: Int) -> String {
        switch n {
        case 1: return "st"
        case 2: return "nd"
        case 3: return "rd"
        default: return "th"
        }
    }

    static let defaultDivisions: [String: DivisionalChartKind] = table([
        (["rasi", "d-1", "d1"], .rasi),
        (["hora", "d-2", "d2", "d2k", "d2p", "d2pa"], .hora),
        (["drekkana", "dreshkana", "d-3", "d3", "d3j", "d3p", "d3s"], .drekkana),
        (["chaturthamsa", "d-4", "d4"], .chaturthamsa),
        (["panchamsa", "d-5", "d5"], .panchamsa),
        (["shashtamsa", "shashthamsa", "d-6", "d6"], .shashthamsa),
        (["saptamsa", "d-7", "d7"], .saptamsa),
        (["ashtamsa", "d-8", "d8"], .ashtamsa),
        (["navamsa", "d-9", "d9"], .navamsa),
        (["dasamsa", "d-10", "d10"], .dasamsa),
        (["rudramsa", "d-11", "d11"], .rudramsa),
        (["dwadasamsa", "d-12", "d12"], .dwadasamsa),
        (["shodasamsa", "d-16", "d16"], .shodasamsa),
        (["vimsamsa", "d-20", "d20"], .vimsamsa),
        (["chaturvimsamsa", "d-24", "d24"], .chaturvimsamsa),
        (["nakshatramsa", "d-27", "d27"], .nakshatramsa),
        (["trimsamsa", "d-30", "d30"], .trimsamsa),
        (["khavedamsa", "d-40", "d40"], .khavedamsa),
        (["akshavedamsa", "d-45", "d45"], .akshavedamsa),
        (["shashtyamsa", "d-60", "d60"], .shashtyamsa),
        (["ashtottaramsa", "d-108", "d108"], .ashtottaramsa),
        (["nadiamsa", "d-150", "d150"], .nadiamsa),
    ])

    static let defaultWeekdays: [String: Int] = table([
        (["sunday", "sun"], Weekday.Sunday.rawValue),
        (["monday", "mon"], Weekday.Monday.rawValue),
        (["tuesday", "tue"], Weekday.Tuesday.rawValue),
        (["wednesday", "wed"], Weekday.Wednesday.rawValue),
        (["thursday", "thu"], Weekday.Thursday.rawValue),
        (["friday", "fri"], Weekday.Friday.rawValue),
        (["saturday", "satur", "sat"], Weekday.Saturday.rawValue),
    ])
}
