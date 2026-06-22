
/// Parashara graha drishti (planetary aspect) helpers.
public enum GrahaDristi {
    public static func number(_ graha: GrahaId, fromSign: ZodiacSign.Name, toSign: ZodiacSign.Name) -> Int {
        let num = Varga.numHousesBetween(fromSign.rawValue, toSign.rawValue)
        if num == 7 { return num }

        switch graha {
        case .jupiter where num == 5 || num == 9:
            return num
        case .rahu where num == 5 || num == 9 || num == 2:
            return num
        case .kethu where num == 5 || num == 9 || num == 2:
            return num
        case .mars where num == 4 || num == 8:
            return num
        case .saturn where num == 3 || num == 10:
            return num
        case .uranus where num == 3 || num == 10:
            return num
        case .neptune where num == 5 || num == 9:
            return num
        case .pluto where num == 4 || num == 8:
            return num
        default:
            return 0
        }
    }

    public static func hasDristi(_ graha: GrahaId, fromSign: ZodiacSign.Name, to target: ZodiacSign.Name) -> Bool {
        number(graha, fromSign: fromSign, toSign: target) > 0
    }

    public static func hasDristi(_ graha: any Graha, to target: ZodiacSign.Name) -> Bool {
        let fromSign = VedicPlanetAttributes.sign(of: graha)
        return hasDristi(graha.code, fromSign: fromSign, to: target)
    }
}
