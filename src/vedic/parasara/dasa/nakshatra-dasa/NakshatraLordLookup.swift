
public enum NakshatraLordBasedOnDasa: Sendable {
    case vimsottari
    case ashtottari
    case yogini
    case shodashottari
    case dwadashottari
    case panchottari
    case shatabdika
    case chaturashitiSama
    case dwisaptatiSama
    case shatTrimshaSama
}

public enum NakshatraLordLookup {
    public static func lord(for star: Nakshatra27, basedOn lordType: NakshatraLordBasedOnDasa) -> GrahaId {
        lord(for: star.code, basedOn: lordType)
    }

    public static func lord(for star: Nakshatra27.Name, basedOn lordType: NakshatraLordBasedOnDasa) -> GrahaId {
        switch lordType {
        case .vimsottari: return VimsottariDasa.LordOfNakshatra(star)
        case .ashtottari: return AshtottariDasa.LordOfNakshatra(star)
        case .yogini: return YoginiDasa.LordOfNakshatra(star)
        case .shodashottari: return ShodashottariDasa.LordOfNakshatra(star)
        case .dwadashottari: return DwadashottariDasa.LordOfNakshatra(star)
        case .panchottari: return PanchottariDasa.LordOfNakshatra(star)
        case .shatabdika: return ShatabdikaDasa.LordOfNakshatra(star)
        case .chaturashitiSama: return ChaturashitiSamaDasa.LordOfNakshatra(star)
        case .dwisaptatiSama: return DwisaptatiSamaDasa.LordOfNakshatra(star)
        case .shatTrimshaSama: return ShatTrimshaSamaDasa.LordOfNakshatra(star)
        }
    }

    public static func getNakLord(_ body: any Graha, in horoscope: Horoscope, basedOn lordType: NakshatraLordBasedOnDasa) -> GrahaId {
        lord(for: Nakshatra27(body.longi.toNakshatra27Number()), basedOn: lordType)
    }
}
