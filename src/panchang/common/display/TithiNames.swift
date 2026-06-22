public enum TithiNames {
    public static func displayed(_ tithi: Tithi.Name, with ctx: DisplayContext) -> String {
        switch ctx.Bodies.DisplayLanguage {
        case .English:
            return nameEnglish(tithi)
        case .Tamil:
            return nameTamil(tithi)
        }
    }

    public static func nameEnglish(_ tithi: Tithi.Name) -> String {
        switch tithi {
        case .shuklaPratipada: return "Shukla Pratipada"
        case .shuklaDvitiya: return "Shukla Dvitiya"
        case .shuklaTritiya: return "Shukla Tritiya"
        case .shuklaChaturthi: return "Shukla Chaturti"
        case .shuklaPanchami: return "Shukla Panchami"
        case .shuklaShashti: return "Shukla Shashti"
        case .shuklaSaptami: return "Shukla Saptami"
        case .shuklaAshtami: return "Shukla Ashtami"
        case .shuklaNavami: return "Shukla Navami"
        case .shuklaDasami: return "Shukla Dashami"
        case .shuklaEkadasi: return "Shukla Ekadasi"
        case .shuklaDwadasi: return "Shukla Dwadasi"
        case .shuklaTrayodasi: return "Shukla Trayodasi"
        case .shuklaChaturdasi: return "Shukla Chaturdasi"
        case .paurnami: return "Paurnami"
        case .krishnaPratipada: return "Krishna Pratipada"
        case .krishnaDvitiya: return "Krishna Dvitiya"
        case .krishnaTritiya: return "Krishna Tritiya"
        case .krishnaChaturthi: return "Krishna Chaturti"
        case .krishnaPanchami: return "Krishna Panchami"
        case .krishnaShashti: return "Krishna Shashti"
        case .krishnaSaptami: return "Krishna Saptami"
        case .krishnaAshtami: return "Krishna Ashtami"
        case .krishnaNavami: return "Krishna Navami"
        case .krishnaDasami: return "Krishna Dashami"
        case .krishnaEkadasi: return "Krishna Ekadasi"
        case .krishnaDwadasi: return "Krishna Dwadasi"
        case .krishnaTrayodasi: return "Krishna Trayodasi"
        case .krishnaChaturdasi: return "Krishna Chaturdasi"
        case .amavasya: return "Amavasya"
        case .unknown: return ""
        }
    }

    public static func nameTamil(_ tithi: Tithi.Name) -> String {
        switch tithi {
        case .shuklaPratipada: return "சுக்ல பிரதமை"
        case .shuklaDvitiya: return "சுக்ல துவிதியை"
        case .shuklaTritiya: return "சுக்ல திரிதியை"
        case .shuklaChaturthi: return "சுக்ல சதுர்த்தி"
        case .shuklaPanchami: return "சுக்ல பஞ்சமி"
        case .shuklaShashti: return "சுக்ல சஷ்டி"
        case .shuklaSaptami: return "சுக்ல சப்தமி"
        case .shuklaAshtami: return "சுக்ல அஷ்டமி"
        case .shuklaNavami: return "சுக்ல நவமி"
        case .shuklaDasami: return "சுக்ல தசமி"
        case .shuklaEkadasi: return "சுக்ல ஏகாதசி"
        case .shuklaDwadasi: return "சுக்ல துவாதசி"
        case .shuklaTrayodasi: return "சுக்ல திரயோதசி"
        case .shuklaChaturdasi: return "சுக்ல சதுர்த்தசி"
        case .paurnami: return "பௌர்ணமி"
        case .krishnaPratipada: return "கிருஷ்ண பிரதமை"
        case .krishnaDvitiya: return "கிருஷ்ண துவிதியை"
        case .krishnaTritiya: return "கிருஷ்ண திரிதியை"
        case .krishnaChaturthi: return "கிருஷ்ண சதுர்த்தி"
        case .krishnaPanchami: return "கிருஷ்ண பஞ்சமி"
        case .krishnaShashti: return "கிருஷ்ண சஷ்டி"
        case .krishnaSaptami: return "கிருஷ்ண சப்தமி"
        case .krishnaAshtami: return "கிருஷ்ண அஷ்டமி"
        case .krishnaNavami: return "கிருஷ்ண நவமி"
        case .krishnaDasami: return "கிருஷ்ண தசமி"
        case .krishnaEkadasi: return "கிருஷ்ண ஏகாதசி"
        case .krishnaDwadasi: return "கிருஷ்ண துவாதசி"
        case .krishnaTrayodasi: return "கிருஷ்ண திரயோதசி"
        case .krishnaChaturdasi: return "கிருஷ்ண சதுர்த்தசி"
        case .amavasya: return "அமாவாசை"
        case .unknown: return ""
        }
    }
}
