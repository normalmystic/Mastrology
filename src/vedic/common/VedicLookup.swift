public enum VedicLookup  {
    /// The canonical sign-lord table: each zodiac sign → its ruling graha.
    /// This is the single source of truth for sign lordship.
    public static let lordOfSign: [ZodiacSign.Name: GrahaId] = [
        .aries: .mars, .taurus: .venus, .gemini: .mercury,
        .cancer: .moon, .leo: .sun, .virgo: .mercury,
        .libra: .venus, .scorpio: .mars, .sagittarius: .jupiter,
        .capricorn: .saturn, .aquarius: .saturn, .pisces: .jupiter
    ]

    /// Convenience: 0-based sign index → lord graha.
    public static func lord(ofSignIndex signIndex: Int) -> GrahaId {
        ZodiacSign.Name(zeroBased: signIndex).flatMap { lordOfSign[$0] } ?? .unknown
    }

    public static func SimpleLordOfZodiacHouse(_ zh: ZodiacSign.Name) -> GrahaId {
        lordOfSign[zh] ?? .unknown
    }
        
    public static func LordOfNakshatra28(_ n: Nakshatra28.Name) -> GrahaId  {
        Nakshatra28.lord(of: n)
    }
                
    public static func weekdayRuler(_ w: Weekday) -> GrahaId
    {
        switch (w)
        {
            case Weekday.Sunday: return GrahaId.sun;
            case Weekday.Monday: return GrahaId.moon;
            case Weekday.Tuesday: return GrahaId.mars;
            case Weekday.Wednesday: return GrahaId.mercury;
            case Weekday.Thursday: return GrahaId.jupiter;
            case Weekday.Friday: return GrahaId.venus;
            case Weekday.Saturday: return GrahaId.saturn;
        }
    }
        
    public static func weekdayRuler_AfterSunset(_ w: Weekday) -> GrahaId
    {
        switch (w)
        {
            case Weekday.Sunday: return GrahaId.jupiter;
            case Weekday.Monday: return GrahaId.venus;
            case Weekday.Tuesday: return GrahaId.saturn;
            case Weekday.Wednesday: return GrahaId.sun;
            case Weekday.Thursday: return GrahaId.moon;
            case Weekday.Friday: return GrahaId.mars;
            case Weekday.Saturday: return GrahaId.mercury;
        }
    }
}