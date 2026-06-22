/// Shared sign arithmetic for divisional sign-body calculators.
///
/// Arudha and varnada rules are phrased in signs/houses rather than degrees, so
/// this adapter keeps all calculators using the same 1...12 wrap semantics as
/// the varga engine.
enum DivisionalSignPlacement {
    static func sign(_ graha: GrahaId, _ placements: [GrahaId: Int]) -> ZodiacSign.Name? {
        placements[graha].flatMap(ZodiacSign.Name.init(rawValue:))
    }

    static func add(_ sign: ZodiacSign.Name, _ houses: Int) -> ZodiacSign.Name {
 // Inclusive forward count: adding 1 returns the same sign, adding 2
 // returns the next sign. This matches "Nth from sign" astrology phrasing.
        ZodiacSign.Name(rawValue: Varga.add(sign.rawValue, houses)) ?? .Unknown
    }

    static func addReverse(_ sign: ZodiacSign.Name, _ houses: Int) -> ZodiacSign.Name {
 // Inclusive reverse count: adding reverse 1 returns the same sign,
 // adding reverse 2 returns the previous sign.
        ZodiacSign.Name(rawValue: Varga.addReverse(sign.rawValue, houses)) ?? .Unknown
    }

    static func housesBetween(_ start: ZodiacSign.Name, _ end: ZodiacSign.Name) -> Int {
 // Inclusive distance from `start` to `end`; same sign is 1, not 0.
        Varga.numHousesBetween(start.rawValue, end.rawValue)
    }

    static func housesBetweenReverse(_ start: ZodiacSign.Name, _ end: ZodiacSign.Name) -> Int {
 // Reverse inclusive distance. The `14 - forward` identity preserves the
 // same 1...12 range and same-sign-is-1 convention.
        FixNumber.withinRange(14 - housesBetween(start, end), lower: 1, upper: 12)
    }

    static func odd(_ sign: ZodiacSign.Name) -> Bool {
        Varga.isOdd(sign.rawValue)
    }

    static func rasiDristi(from source: ZodiacSign.Name, to target: ZodiacSign.Name) -> Bool {
 // Jaimini rasi dristi: movable signs aspect fixed signs except adjacent,
 // fixed signs aspect movable signs except adjacent, and dual signs
 // aspect other dual signs.
        let sourceMod = source.rawValue % 3
        let targetMod = target.rawValue % 3
        switch sourceMod {
        case 1:
            return targetMod == 2 && add(source, 2) != target
        case 2:
            return targetMod == 1 && addReverse(source, 2) != target
        default:
            return targetMod == 0
        }
    }

    static func rasiNatureScore(_ sign: ZodiacSign.Name) -> Int {
 // Movable/fixed/dual are encoded by sign modulo 3. Higher score wins in
 // co-lord strength comparison.
        switch sign.rawValue % 3 {
        case 1: return 1
        case 2: return 2
        default: return 3
        }
    }

    static func isOddFooted(_ sign: ZodiacSign.Name) -> Bool {
 // Used by Narayana dasa length. This set follows the odd-footed signs
 // rather than numeric odd/even sign parity.
        switch sign {
        case .aries, .taurus, .gemini, .libra, .scorpio, .sagittarius:
            return true
        default:
            return false
        }
    }

    static func compare<T: Comparable>(_ first: T, _ second: T) -> Bool? {
 // Nil means "tie, try the next rule" for strength comparisons.
        if first > second { return true }
        if second > first { return false }
        return nil
    }
}
