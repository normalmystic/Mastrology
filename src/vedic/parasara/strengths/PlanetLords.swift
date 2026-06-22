
public enum PlanetLords {
    public static func lordOfZodiacHouse(_ sign: ZodiacSign.Name, in horoscope: Horoscope) -> GrahaId {
        let fs = FindStronger(horoscope, grahaRules: FindStronger.rulesStrongerCoLord(in: horoscope))
        switch sign {
        case .aquarius:
            return fs.strongerGraha(.rahu, .saturn, simpleLord: true)
        case .scorpio:
            return fs.strongerGraha(.kethu, .mars, simpleLord: true)
        default:
            return VedicLookup.SimpleLordOfZodiacHouse(sign)
        }
    }
}
