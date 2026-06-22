public enum DasaId: Sendable, Equatable, Hashable {
    case graha(Graha)
    case rasi(Rasi)
    case annual(Annual)
    case nakshatra(Nakshatra)
    case karaka(Karaka)
    case special(Special)

    public enum Graha: String, CaseIterable, Sendable {
        case vimsottari
        case rasiBhukthiVimsottari = "rasi_bhukthi_vimsottari"
        case yogaVimsottari = "yoga_vimsottari"
        case ashtottari
        case tithiAshtottari = "tithi_ashtottari"
        case yogini
        case tithiYogini = "tithi_yogini"
        case shodashottari = "shodasottari"
        case dwadashottari = "dwadasottari"
        case dwisatpathi
        case panchottari
        case satabdika
        case chaturaaseetiSama = "chaturaaseeti_sama"
        case karanaChaturaaseethiSama = "karana_chaturaaseethi_sama"
        case shashtisama
        case shattrimsaSama = "shattrimsa_sama"
        case tara
        case buddhiGathi = "buddhi_gathi"
        case kaala
        case aayu
        case pindaAayu = "pinda_aayu"
        case nisargaAayu = "nisarga_aayu"
        case amsaAayu = "amsa_aayu"
        case rashmi
        case ashtakaVargaPlanet = "ashtaka_varga_planet"
        case ashtakaVargaPinda = "ashtaka_varga_pinda"
        case naisargika
        case naisargikaGrahaSP = "naisargika_graha_sp"
        case moola
        case karakaKendradiGraha = "karaka_kendradi_graha"
        case vimsottariAdvanced = "vimsottari_advanced"
        case patyayini
 // Traditional new Sanjay-Rath planet dasa, routable alongside the
 // `naisargika` engine.
        case naisargikaGrahaNew = "naisargika_graha_new"
    }

    public enum Rasi: String, CaseIterable, Sendable {
        case narayana
        case narayanaSama = "narayana_sama"
        case lagnaKendraadhi = "lagna_kendraadhi"
        case karakaKendraadhi = "karaka_kendraadhi"
        case sudasa
        case drig
        case niryaana
        case nirayaanaShoola = "nirayaana_shoola"
        case shoola
        case chara
        case lagnamsaka
        case padhanadhamsa
        case mandooka
        case sthira
        case taraLagna = "tara_lagna"
        case brahma
        case varnada
        case yogardha
        case navamsa
        case paryaaya
        case trikona
        case naisargikaRasi = "naisargika_rasi"
        case kalachakra
        case chakra
        case sandhya
        case pachaka
        case raashiyanka
        case su
        case ashtakaVargaSign = "ashtaka_varga_sign"
        case chathurvidhaLagnaUtthara = "chathurvidha_lagna_utthara"
        case chathurvidhaKendraUtthara = "chathurvidha_kendra_utthara"
        case chathurvidhaTrikonaUtthara = "chathurvidha_trikona_utthara"
        case chathurvidhaDashaUtthara = "chathurvidha_dasha_utthara"

 // Newsign-dasa engines, routable alongside their
 // old namesakes. 
        case narayanaNew = "narayana_new"
        case charaNew = "chara_new"
        case drigNew = "drig_new"
        case shoolaNew = "shoola_new"
        case mandookaNew = "mandooka_new"
        case navamsaNew = "navamsa_new"
        case trikonaNew = "trikona_new"
        case lagnaKendradiNew = "lagna_kendradi_new"
        case kalachakraNew = "kalachakra_new"
        case sudarshanaChakraNew = "sudarshana_chakra_new"
    }

    public enum Annual: String, CaseIterable, Sendable {
        case mudda
        case varshaVimsottari = "varsha_vimsottari"
        case varshaNarayana = "varsha_narayana"
    }

    public enum Nakshatra: String, CaseIterable, Sendable {
        case saptharishiNakshathra = "saptharishi_nakshathra"
    }

    public enum Karaka: String, CaseIterable, Sendable {
        case karaka
    }

    public enum Special: String, CaseIterable, Sendable {
        case panchasvara
        case sudarsanaChakra = "sudarsana_chakra"
    }

    public var wireId: String {
        switch self {
        case .graha(let id): return id.rawValue
        case .rasi(let id): return id.rawValue
        case .annual(let id): return id.rawValue
        case .nakshatra(let id): return id.rawValue
        case .karaka(let id): return id.rawValue
        case .special(let id): return id.rawValue
        }
    }

    public var id: String { wireId }

    public init?(wireId: String) {
        if let id = Graha(rawValue: wireId) { self = .graha(id); return }
        if let id = Rasi(rawValue: wireId) { self = .rasi(id); return }
        if let id = Annual(rawValue: wireId) { self = .annual(id); return }
        if let id = Nakshatra(rawValue: wireId) { self = .nakshatra(id); return }
        if let id = Karaka(rawValue: wireId) { self = .karaka(id); return }
        if let id = Special(rawValue: wireId) { self = .special(id); return }
        return nil
    }

    public static let allCases: [DasaId] =
        Graha.allCases.map(DasaId.graha)
        + Rasi.allCases.map(DasaId.rasi)
        + Annual.allCases.map(DasaId.annual)
        + Nakshatra.allCases.map(DasaId.nakshatra)
        + Karaka.allCases.map(DasaId.karaka)
        + Special.allCases.map(DasaId.special)

    public static let native: [DasaId] = [
        .vimsottari, .rasiBhukthiVimsottari, .ashtottari, .yogini,
        .shodashottari, .dwadashottari, .dwisatpathi, .panchottari,
        .satabdika, .chaturaaseetiSama, .shashtisama, .shattrimsaSama,
        .yogaVimsottari, .tithiAshtottari, .tithiYogini,
        .karanaChaturaaseethiSama, .naisargika, .saptharishiNakshathra,
        .tara, .buddhiGathi, .kaala, .aayu, .pindaAayu, .nisargaAayu, .amsaAayu,
        .karaka(.karaka), .panchasvara, .rashmi, .mudda, .varshaVimsottari, .patyayini, .varshaNarayana,
        .naisargikaGrahaSP, .moola, .karakaKendradiGraha, .vimsottariAdvanced,
        .narayana, .lagnaKendraadhi, .karakaKendraadhi, .sudasa, .drig,
        .niryaana, .shoola, .chara, .mandooka, .navamsa, .trikona,
        .narayanaSama, .nirayaanaShoola, .naisargikaRasi, .su,
        .kalachakra, .chakra, .lagnamsaka, .padhanadhamsa, .sthira, .taraLagna, .brahma, .varnada, .paryaaya,
        .ashtakaVargaPlanet, .ashtakaVargaPinda, .ashtakaVargaSign,
        .yogardha, .sandhya, .pachaka, .raashiyanka,
        .chathurvidhaLagnaUtthara, .chathurvidhaKendraUtthara,
        .chathurvidhaTrikonaUtthara, .chathurvidhaDashaUtthara,
        .sudarsanaChakra,
    ]

    /// Traditional Parashara/Jaimini engines routed alongside their JHora wave
    /// counterparts. These ids use a `New` suffix and live in `addedNewly`, disjoint
    /// from `native`.
    public static let addedNewly: [DasaId] = [
        .narayanaNew, .charaNew, .drigNew, .shoolaNew, .mandookaNew, .navamsaNew,
        .trikonaNew, .lagnaKendradiNew, .kalachakraNew, .sudarshanaChakraNew,
        .naisargikaGrahaNew,
    ]
}

public extension DasaId {
    static let vimsottari: Self = .graha(.vimsottari)
    static let rasiBhukthiVimsottari: Self = .graha(.rasiBhukthiVimsottari)
    static let yogaVimsottari: Self = .graha(.yogaVimsottari)
    static let ashtottari: Self = .graha(.ashtottari)
    static let tithiAshtottari: Self = .graha(.tithiAshtottari)
    static let yogini: Self = .graha(.yogini)
    static let tithiYogini: Self = .graha(.tithiYogini)
    static let shodashottari: Self = .graha(.shodashottari)
    static let dwadashottari: Self = .graha(.dwadashottari)
    static let dwisatpathi: Self = .graha(.dwisatpathi)
    static let panchottari: Self = .graha(.panchottari)
    static let satabdika: Self = .graha(.satabdika)
    static let chaturaaseetiSama: Self = .graha(.chaturaaseetiSama)
    static let karanaChaturaaseethiSama: Self = .graha(.karanaChaturaaseethiSama)
    static let shashtisama: Self = .graha(.shashtisama)
    static let shattrimsaSama: Self = .graha(.shattrimsaSama)
    static let tara: Self = .graha(.tara)
    static let buddhiGathi: Self = .graha(.buddhiGathi)
    static let kaala: Self = .graha(.kaala)
    static let aayu: Self = .graha(.aayu)
    static let pindaAayu: Self = .graha(.pindaAayu)
    static let nisargaAayu: Self = .graha(.nisargaAayu)
    static let amsaAayu: Self = .graha(.amsaAayu)
    static let rashmi: Self = .graha(.rashmi)
    static let ashtakaVargaPlanet: Self = .graha(.ashtakaVargaPlanet)
    static let ashtakaVargaPinda: Self = .graha(.ashtakaVargaPinda)
    static let naisargika: Self = .graha(.naisargika)
    static let naisargikaGrahaSP: Self = .graha(.naisargikaGrahaSP)
    static let moola: Self = .graha(.moola)
    static let karakaKendradiGraha: Self = .graha(.karakaKendradiGraha)
    static let vimsottariAdvanced: Self = .graha(.vimsottariAdvanced)
    static let patyayini: Self = .graha(.patyayini)
    static let saptharishiNakshathra: Self = .nakshatra(.saptharishiNakshathra)
    static let panchasvara: Self = .special(.panchasvara)
    static let narayana: Self = .rasi(.narayana)
    static let narayanaSama: Self = .rasi(.narayanaSama)
    static let lagnaKendraadhi: Self = .rasi(.lagnaKendraadhi)
    static let karakaKendraadhi: Self = .rasi(.karakaKendraadhi)
    static let sudasa: Self = .rasi(.sudasa)
    static let drig: Self = .rasi(.drig)
    static let niryaana: Self = .rasi(.niryaana)
    static let nirayaanaShoola: Self = .rasi(.nirayaanaShoola)
    static let shoola: Self = .rasi(.shoola)
    static let chara: Self = .rasi(.chara)
    static let lagnamsaka: Self = .rasi(.lagnamsaka)
    static let padhanadhamsa: Self = .rasi(.padhanadhamsa)
    static let mandooka: Self = .rasi(.mandooka)
    static let sthira: Self = .rasi(.sthira)
    static let taraLagna: Self = .rasi(.taraLagna)
    static let brahma: Self = .rasi(.brahma)
    static let varnada: Self = .rasi(.varnada)
    static let yogardha: Self = .rasi(.yogardha)
    static let navamsa: Self = .rasi(.navamsa)
    static let paryaaya: Self = .rasi(.paryaaya)
    static let trikona: Self = .rasi(.trikona)
    static let naisargikaRasi: Self = .rasi(.naisargikaRasi)
    static let kalachakra: Self = .rasi(.kalachakra)
    static let chakra: Self = .rasi(.chakra)
    static let sandhya: Self = .rasi(.sandhya)
    static let pachaka: Self = .rasi(.pachaka)
    static let raashiyanka: Self = .rasi(.raashiyanka)
    static let su: Self = .rasi(.su)
    static let ashtakaVargaSign: Self = .rasi(.ashtakaVargaSign)
    static let chathurvidhaLagnaUtthara: Self = .rasi(.chathurvidhaLagnaUtthara)
    static let chathurvidhaKendraUtthara: Self = .rasi(.chathurvidhaKendraUtthara)
    static let chathurvidhaTrikonaUtthara: Self = .rasi(.chathurvidhaTrikonaUtthara)
    static let chathurvidhaDashaUtthara: Self = .rasi(.chathurvidhaDashaUtthara)
    static let narayanaNew: Self = .rasi(.narayanaNew)
    static let charaNew: Self = .rasi(.charaNew)
    static let drigNew: Self = .rasi(.drigNew)
    static let shoolaNew: Self = .rasi(.shoolaNew)
    static let mandookaNew: Self = .rasi(.mandookaNew)
    static let navamsaNew: Self = .rasi(.navamsaNew)
    static let trikonaNew: Self = .rasi(.trikonaNew)
    static let lagnaKendradiNew: Self = .rasi(.lagnaKendradiNew)
    static let kalachakraNew: Self = .rasi(.kalachakraNew)
    static let sudarshanaChakraNew: Self = .rasi(.sudarshanaChakraNew)
    static let naisargikaGrahaNew: Self = .graha(.naisargikaGrahaNew)
    static let mudda: Self = .annual(.mudda)
    static let varshaVimsottari: Self = .annual(.varshaVimsottari)
    static let varshaNarayana: Self = .annual(.varshaNarayana)
    static let karaka: Self = .karaka(.karaka)
    static let sudarsanaChakra: Self = .special(.sudarsanaChakra)
}
