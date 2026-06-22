public final class Nakshatra27Names {
    private init() {}

    public static func displayed(_ code: Nakshatra27.Name, with ctx: DisplayContext) -> (name: String, abbr: String) {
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

    public static func displayed(_ star: any Nakshatra, with ctx: DisplayContext) -> any Nakshatra {
        guard var star27 = star as? Nakshatra27 else { return star }

        let display = displayed(star27.code, with: ctx)
        star27.setDisplay(name: display.name, abbr: display.abbr)

        return star27
    }

    public static func Name_Tamil(code: Nakshatra27.Name) -> String
    {
        switch code
        {
            case .Aswini : return "அஸ்வினி"
            case .Bharani : return "பரணி"
            case .Krittika : return "கிருத்திகை"
            case .Rohini : return "ரோகினி"
            case .Mrigarirsa : return "மிருகசீசம்"
            case .Aridra : return "திருவாதிரை"
            case .Punarvasu : return "புனர்பூசம்"
            case .Pushya : return "பூசம்"
            case .Aslesha : return "ஆயில்யம்"
            case .Makha : return "மகம்"
            case .PoorvaPhalguni : return "பூரம்"
            case .UttaraPhalguni : return "உத்திரம்"
            case .Hasta : return "ஹஸ்தம்"
            case .Chittra : return "சித்திரை"
            case .Swati : return "சுவாதி"
            case .Vishaka : return "விசாகம்"
            case .Anuradha : return "அனுஷம்"
            case .Jyestha : return "கேட்டை"
            case .Moola : return "மூலம்"
            case .PoorvaShada : return "பூராடம்"
            case .UttaraShada : return "உத்திராடம்"
            case .Sravana : return "திருவோணம்"
            case .Dhanishta : return "அவிட்டம்"
            case .Satabisha : return "சதயம்"
            case .PoorvaBhadra : return "பூரட்டாதி"
            case .UttaraBhadra : return "உத்திரட்டாதி"
            case .Revati : return "ரேவதி"
            case .Unknown : return "---"
        };
    }

    public static func Abbr_Tamil(code: Nakshatra27.Name) -> String
    {
        switch code
        {
            case .Aswini : return "அஸ்வி"
            case .Bharani : return "பரணி"
            case .Krittika : return "கிருத்"
            case .Rohini : return "ரோகி"
            case .Mrigarirsa : return "மிருக"
            case .Aridra : return "திருவா"
            case .Punarvasu : return "புனர்"
            case .Pushya : return "பூசம்"
            case .Aslesha : return "ஆயில்"
            case .Makha : return "மகம்"
            case .PoorvaPhalguni : return "பூரம்"
            case .UttaraPhalguni : return "உத்தி"
            case .Hasta : return "ஹஸ்த"
            case .Chittra : return "சித்தி"
            case .Swati : return "சுவாதி"
            case .Vishaka : return "விசாக"
            case .Anuradha : return "அனுஷ"
            case .Jyestha : return "கேட்டை"
            case .Moola : return "மூலம்"
            case .PoorvaShada : return "பூராட"
            case .UttaraShada : return "உத்திரா"
            case .Sravana : return "திருவோ"
            case .Dhanishta : return "அவிட்ட"
            case .Satabisha : return "சதய"
            case .PoorvaBhadra : return "பூரட்டா"
            case .UttaraBhadra : return "உத்திரட்"
            case .Revati : return "ரேவதி"
            case .Unknown : return "---"
        };
    }

    public static func Name_English(code: Nakshatra27.Name) -> String
    {
        switch code
        {
            case .Aswini : return "Aswini"
            case .Bharani : return "Bharani"
            case .Krittika : return "Krittika"
            case .Rohini : return "Rohini"
            case .Mrigarirsa : return "Mrigasira"
            case .Aridra : return "Ardra"
            case .Punarvasu : return "Punarvasu"
            case .Pushya : return "Pushyami"
            case .Aslesha : return "Aslesha"
            case .Makha : return "Makha"
            case .PoorvaPhalguni : return "P.Phalguni"
            case .UttaraPhalguni : return "U.Phalguni"
            case .Hasta : return "Hasta"
            case .Chittra : return "Chitta"
            case .Swati : return "Swati"
            case .Vishaka : return "Visakha"
            case .Anuradha : return "Anuradha"
            case .Jyestha : return "Jyeshtha"
            case .Moola : return "Moola"
            case .PoorvaShada : return "P.Ashada"
            case .UttaraShada : return "U.Ashada"
            case .Sravana : return "Sravana"
            case .Dhanishta : return "Dhanishta"
            case .Satabisha : return "Shatabisha"
            case .PoorvaBhadra : return "P.Bhadra"
            case .UttaraBhadra : return "U.Bhadra"
            case .Revati : return "Revati"
            case .Unknown : return "---"
        };
    }

    public static func Abbr_English(code: Nakshatra27.Name) -> String
    {
        switch code
        {
            case .Aswini : return "Aswini"
            case .Bharani : return "Bharani"
            case .Krittika : return "Krittika"
            case .Rohini : return "Rohini"
            case .Mrigarirsa : return "Mrigasira"
            case .Aridra : return "Ardra"
            case .Punarvasu : return "Punarvasu"
            case .Pushya : return "Pushyami"
            case .Aslesha : return "Aslesha"
            case .Makha : return "Makha"
            case .PoorvaPhalguni : return "P.Phalguni"
            case .UttaraPhalguni : return "U.Phalguni"
            case .Hasta : return "Hasta"
            case .Chittra : return "Chitta"
            case .Swati : return "Swati"
            case .Vishaka : return "Visakha"
            case .Anuradha : return "Anuradha"
            case .Jyestha : return "Jyeshtha"
            case .Moola : return "Moola"
            case .PoorvaShada : return "P.Ashada"
            case .UttaraShada : return "U.Ashada"
            case .Sravana : return "Sravana"
            case .Dhanishta : return "Dhanishta"
            case .Satabisha : return "Shatabisha"
            case .PoorvaBhadra : return "P.Bhadra"
            case .UttaraBhadra : return "U.Bhadra"
            case .Revati : return "Revati"
            case .Unknown : return "--"
        };
    }
}
