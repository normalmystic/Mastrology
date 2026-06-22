public enum VedicLookup  {
    public static func SimpleLordOfZodiacHouse(_ zh: ZodiacSign.Name) -> GrahaId   {
        switch(zh)
        {
            case .aries : return .mars
            case .taurus : return .venus
            case .gemini : return .mercury
            case .cancer : return .moon
            case .leo : return .sun
            case .virgo : return .mercury
            case .libra : return .venus
            case .scorpio : return .mars
            case .sagittarius : return .jupiter
            case .capricorn : return .saturn
            case .aquarius : return .saturn
            case .pisces : return .jupiter
            default: return .unknown
        }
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