public enum PanchangYogaNames {
    public static func displayed(_ yoga: PanchangYoga.Name, with ctx: DisplayContext) -> String {
        switch ctx.Bodies.DisplayLanguage {
        case .English:
            return nameEnglish(yoga)
        case .Tamil:
            return nameTamil(yoga)
        }
    }

    public static func nameEnglish(_ yoga: PanchangYoga.Name) -> String {
        switch yoga {
        case .vishkambha: return "Vishkambha"
        case .preeti: return "Preeti"
        case .aayushmaan: return "Aayushmaan"
        case .saubhaagya: return "Saubhaagya"
        case .sobhana: return "Sobhana"
        case .atiganda: return "Atiganda"
        case .sukarman: return "Sukarman"
        case .dhriti: return "Dhriti"
        case .shoola: return "Shoola"
        case .ganda: return "Ganda"
        case .vriddhi: return "Vriddhi"
        case .dhruva: return "Dhruva"
        case .vyaaghaata: return "Vyaaghaata"
        case .harshana: return "Harshana"
        case .vajra: return "Vajra"
        case .siddhi: return "Siddhi"
        case .vyatipaata: return "Vyatipaata"
        case .variyan: return "Variyan"
        case .parigha: return "Parigha"
        case .shiva: return "Shiva"
        case .siddha: return "Siddha"
        case .saadhya: return "Saadhya"
        case .subha: return "Subha"
        case .sukla: return "Sukla"
        case .brahma: return "Brahma"
        case .indra: return "Indra"
        case .vaidhriti: return "Vaidhriti"
        }
    }

    public static func nameTamil(_ yoga: PanchangYoga.Name) -> String {
        switch yoga {
        case .vishkambha: return "விஷகும்ப"
        case .preeti: return "ப்ரீதி"
        case .aayushmaan: return "ஆயுஸ்மான்"
        case .saubhaagya: return "சௌபாக்யா"
        case .sobhana: return "சோபன"
        case .atiganda: return "அதிகன்ட"
        case .sukarman: return "சுகர்ம"
        case .dhriti: return "த்ரிதி"
        case .shoola: return "சூல"
        case .ganda: return "கன்ட"
        case .vriddhi: return "விரித்தி"
        case .dhruva: return "துருவ"
        case .vyaaghaata: return "வ்யகாத்த"
        case .harshana: return "ஹர்ஷன"
        case .vajra: return "வஜ்ர"
        case .siddhi: return "சித்தி"
        case .vyatipaata: return "வ்யதிபாத"
        case .variyan: return "வரியான"
        case .parigha: return "பரிக"
        case .shiva: return "சிவ"
        case .siddha: return "சித்த"
        case .saadhya: return "சாத்திய"
        case .subha: return "சுப"
        case .sukla: return "சுக்ல"
        case .brahma: return "ப்ரம்ம"
        case .indra: return "இந்திர"
        case .vaidhriti: return "வைதிரிதி"
        }
    }
}
