
public enum Muhurta: Int, CaseIterable, Sendable {
    case rudra = 1
    case ahi
    case mitra
    case pitri
    case vasu
    case ambu
    case visvadeva
    case abhijit
    case vidhata
    case puruhuta
    case indragni
    case nirriti
    case varuna
    case aryaman
    case bhaga
    case girisa
    case ajapada
    case ahirbudhnya
    case pushan
    case asvi
    case yama
    case agni
    case vidhaatri
    case chanda
    case aditi
    case jiiva
    case vishnu
    case arka
    case tvashtri
    case maruta
}

public enum MuhurtaLookup {
    public static func nakLord(of muhurta: Muhurta) -> Nakshatra28.Name {
        switch muhurta {
        case .rudra: return .Aridra
        case .ahi: return .Aslesha
        case .mitra: return .Anuradha
        case .pitri: return .Makha
        case .vasu: return .Dhanishta
        case .ambu: return .PoorvaShada
        case .visvadeva: return .UttaraShada
        case .abhijit: return .Abhijit
        case .vidhata: return .Rohini
        case .puruhuta: return .Jyestha
        case .indragni: return .Vishaka
        case .nirriti: return .Moola
        case .varuna: return .Satabisha
        case .aryaman: return .UttaraPhalguni
        case .bhaga: return .PoorvaPhalguni
        case .girisa: return .Aridra
        case .ajapada: return .PoorvaBhadra
        case .ahirbudhnya: return .UttaraBhadra
        case .pushan: return .Revati
        case .asvi: return .Aswini
        case .yama: return .Bharani
        case .agni: return .Krittika
        case .vidhaatri: return .Rohini
        case .chanda: return .Mrigarirsa
        case .aditi: return .Punarvasu
        case .jiiva: return .Pushya
        case .vishnu: return .Sravana
        case .arka: return .Hasta
        case .tvashtri: return .Chittra
        case .maruta: return .Swati
        }
    }
}
