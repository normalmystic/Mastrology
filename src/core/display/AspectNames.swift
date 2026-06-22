public struct AspectNames {

    public static func name(kind: DegreeAspect.Kind, language: DisplayContext.EDisplayLanguage) -> String {
        switch language {
        case .English: return name_English(kind: kind)
        case .Tamil: return name_Tamil(kind: kind)
        }
    }

    public static func name(kind: DegreeAspect.Kind, context: DisplayContext) -> String {
        name(kind: kind, language: context.Bodies.DisplayLanguage)
    }

    public static func name_English(kind: DegreeAspect.Kind) -> String {
        switch kind {
        case .unknown: return "Unknown"
        case .exact: return "Exact"
        case .conjunction: return "Conjunction"
        case .semiSextile: return "Semi Sextile (\(kind.separation))"
        case .semiQuintile: return "Semi Quintile (\(kind.separation))"
        case .semiSquare: return "Semi Square (\(kind.separation))"
        case .sextile: return "Sextile (\(kind.separation))"
        case .quintile: return "Quintile (\(kind.separation))"
        case .square: return "Square (\(kind.separation))"
        case .tredecile: return "Tredecile (\(kind.separation))"
        case .trine: return "Trine (\(kind.separation))"
        case .sesquare: return "Sesquare (\(kind.separation))"
        case .biQuintile: return "BiQuintile (\(kind.separation))"
        case .quincunx: return "Quincunx (\(kind.separation))"
        case .opposition: return "Opposition (\(kind.separation))"
        }
    }

    public static func name_Tamil(kind: DegreeAspect.Kind) -> String {
        switch kind {
        case .unknown: return "அறியாதது"
        case .exact: return "துல்லிய இணைவு"
        case .conjunction: return "இணைவு"
        case .semiSextile: return "அரை ஷட்கோணம் (\(kind.separation))"
        case .semiQuintile: return "அரை குயின்டைல் (\(kind.separation))"
        case .semiSquare: return "அரை சதுரம் (\(kind.separation))"
        case .sextile: return "ஷட்கோணம் (\(kind.separation))"
        case .quintile: return "குயின்டைல் (\(kind.separation))"
        case .square: return "சதுரம் (\(kind.separation))"
        case .tredecile: return "ட்ரெடெசைல் (\(kind.separation))"
        case .trine: return "த்ரிகோணம் (\(kind.separation))"
        case .sesquare: return "செஸ்குவேர் (\(kind.separation))"
        case .biQuintile: return "பை குயின்டைல் (\(kind.separation))"
        case .quincunx: return "குயின்கங்ஸ் (\(kind.separation))"
        case .opposition: return "எதிர்ப்பு (\(kind.separation))"
        }
    }
}
