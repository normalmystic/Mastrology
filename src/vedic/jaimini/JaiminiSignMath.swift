
public enum JaiminiSignMath {
    private typealias P = DivisionalSignPlacement

    public static func adarsaSign(_ sign: ZodiacSign.Name) -> ZodiacSign.Name {
        switch sign {
        case .aries: return .scorpio
        case .taurus: return .libra
        case .gemini: return .virgo
        case .cancer: return .aquarius
        case .leo: return .capricorn
        case .virgo: return .gemini
        case .libra: return .taurus
        case .scorpio: return .aries
        case .sagittarius: return .pisces
        case .capricorn: return .leo
        case .aquarius: return .cancer
        case .pisces: return .sagittarius
        default: return .Unknown
        }
    }

    public static func lordsOtherSign(_ sign: ZodiacSign.Name) -> ZodiacSign.Name {
        switch sign {
        case .aries: return .scorpio
        case .taurus: return .libra
        case .gemini: return .virgo
        case .cancer: return .cancer
        case .leo: return .leo
        case .virgo: return .gemini
        case .libra: return .taurus
        case .scorpio: return .aries
        case .sagittarius: return .pisces
        case .capricorn: return .aquarius
        case .aquarius: return .capricorn
        case .pisces: return .sagittarius
        default: return .Unknown
        }
    }

    public static func add(_ sign: ZodiacSign.Name, _ houses: Int) -> ZodiacSign.Name {
        P.add(sign, houses)
    }

    public static func addReverse(_ sign: ZodiacSign.Name, _ houses: Int) -> ZodiacSign.Name {
        P.addReverse(sign, houses)
    }

    public static func isOdd(_ sign: ZodiacSign.Name) -> Bool {
        P.odd(sign)
    }

    public static func isOddFooted(_ sign: ZodiacSign.Name) -> Bool {
        P.isOddFooted(sign)
    }
}
