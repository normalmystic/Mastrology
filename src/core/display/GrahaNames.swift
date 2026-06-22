public struct GrahaNames {
    public static func displayed(code: GrahaId, with ctx: DisplayContext) -> (name: String, abbr: String) {
        switch ctx.Bodies.DisplayLanguage {
        case .English:
            return (
                name: Name_English(code: code),
                abbr: Abbr_English(code: code)
            )
        case .Tamil:
            return (
                name: Name_Tamil(code: code),
                abbr: Abbr_English(code: code)
            )
        }
    }

    public static func Name_Tamil(code: GrahaId) -> String
    {
        switch code
        {
            case .lagna : return "லக்னம்" // "Lagna";
            case .sun : return "சூரியன்" // "Sun";
            case .moon : return "சந்திரன்" // "Moon";
            case .mars : return "செவ்வாய்" // "Mars";
            case .mercury : return "புதன்" // "Mercury";
            case .jupiter : return "குரு" // "Jupiter";
            case .venus : return "சுக்கிரன்" // "Venus";
            case .saturn : return "சனி" // "Saturn";
            case .rahu : return "ராகு" // "Rahu";
            case .kethu : return "கேது" // "Kethu";
            case .uranus : return "யுரேனஸ்" // "Uranus";
            case .neptune : return "நெப்டியூன்" // "Neptune";
            case .pluto : return "புலூடோ" // "Pluto";
            case .unknown : return "---"
        };
    }

    public static func Abbr_Tamil(code: GrahaId) -> String
    {
        switch code
        {
            case .lagna : return "லக்" // "Lagna";
            case .sun : return "சூரி" // "Sun";
            case .moon : return "சந்" // "Moon";
            case .mars : return "செவ்" // "Mars";
            case .mercury : return "புத" // "Mercury";
            case .jupiter : return "குரு" // "Jupiter";
            case .venus : return "சுக்" // "Venus";
            case .saturn : return "சனி" // "Saturn";
            case .rahu : return "ராகு" // "Rahu";
            case .kethu : return "கேது" // "Kethu";
            case .uranus : return "யுரே" // "Uranus";
            case .neptune : return "நெப்" // "Neptune";
            case .pluto : return "புலூ" // "Pluto";
            case .unknown : return "---"
        };
    }

    public static func Name_English(code: GrahaId) -> String
    {
        switch code
        {
            case .lagna : return "Lagna"
            case .sun : return "Sun"
            case .moon : return "Moon"
            case .mars : return "Mars"
            case .mercury : return "Mercury"
            case .jupiter : return "Jupiter"
            case .venus : return "Venus"
            case .saturn : return "Saturn"
            case .rahu : return "Rahu"
            case .kethu : return "Kethu"
            case .uranus : return "Uranus"
            case .neptune : return "Neptune"
            case .pluto : return "Pluto"
            case .unknown : return "---"
        };
    }

    public static func Abbr_English(code: GrahaId) -> String
    {
        switch code
        {
            case .lagna : return "As"
            case .sun : return "Su"
            case .moon : return "Mo"
            case .mars : return "Ma"
            case .mercury : return "Me"
            case .jupiter : return "Ju"
            case .venus : return "Ve"
            case .saturn : return "Sa"
            case .rahu : return "Ra"
            case .kethu : return "Ke"
            case .uranus : return "Ur"
            case .neptune : return "Ne"
            case .pluto : return "Pl"
            case .unknown : return "--"
        };
    }
}