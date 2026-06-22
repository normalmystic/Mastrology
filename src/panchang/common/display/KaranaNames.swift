public enum KaranaNames {
    public static func displayed(_ karana: Karana.Name, with ctx: DisplayContext) -> String {
        switch ctx.Bodies.DisplayLanguage {
        case .English:
            return nameEnglish(karana)
        case .Tamil:
            return nameTamil(karana)
        }
    }

    public static func nameEnglish(_ karana: Karana.Name) -> String {
        switch karana {
        case .kimstughna: return "Kimstughna"
        case .sakuna: return "Sakuna"
        case .chatushpada: return "Chatushpada"
        case .naga: return "Naga"
        default:
            guard let cycle = cycleInfo(for: karana) else { return "" }
            return "\(englishMovingNames[cycle.index])(\(cycle.repeatNumber))"
        }
    }

    public static func nameTamil(_ karana: Karana.Name) -> String {
        switch karana {
        case .kimstughna: return "கின்ஸ்துக்னா"
        case .sakuna: return "சகுனி"
        case .chatushpada: return "சதுஸ்பத"
        case .naga: return "நாக"
        default:
            guard let cycle = cycleInfo(for: karana) else { return "" }
            return "\(tamilMovingNames[cycle.index])(\(cycle.repeatNumber))"
        }
    }

    private static func cycleInfo(for karana: Karana.Name) -> (index: Int, repeatNumber: Int)? {
        let raw = karana.rawValue
        guard raw >= Karana.Name.bava1.rawValue, raw <= Karana.Name.vishti8.rawValue else {
            return nil
        }

        let offset = raw - Karana.Name.bava1.rawValue
        return (offset % 7, offset / 7 + 1)
    }

    private static let englishMovingNames = [
        "Bava", "Balava", "Kaulava", "Taitula", "Garija", "Vanija", "Vishti"
    ]

    private static let tamilMovingNames = [
        "பல", "பாலவ", "கௌலவ", "தைதுல", "கரிஜா", "வனிஜா", "விஷ்டி/பத்ர"
    ]
}
