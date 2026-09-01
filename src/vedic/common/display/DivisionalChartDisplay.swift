
/// Display labels for divisional charts and their amsa rulers.
extension DivisionalChart {
    var displayName: String {
        switch kind {
        case .rasi: return "D-1: Rasi"
        case .hora:
            switch horaVariant {
            case .jhoraAuthor: return "D-2: Hora (JHora/PVR author)"
            case .parivrittiDwaya: return "D-2: Hora (Parivritti)"
            case .kashinath: return "D-2: Hora (Kashinath)"
            case .parasara: return "D-2: Hora (Parashara)"
            case .jagannath: return "D-2: Hora (Jagannatha)"
            }
        case .drekkana:
            switch drekkanaVariant {
            case .jhoraAuthor: return "D-3: Dreshkana (JHora/PVR author)"
            case .parasara: return "D-3: Dreshkana (Parashara)"
            case .parivrittitraya: return "D-3: Dreshkana (Parivritti)"
            case .jagannath: return "D-3: Dreshkana (Jagannatha)"
            case .somnath: return "D-3: Dreshkana (Somnatha)"
            }
        case .chaturthamsa: return "D-4: Chaturthamsa"
        case .panchamsa: return "D-5: Panchamsa"
        case .shashthamsa: return "D-6: Shashtamsa"
        case .saptamsa:
            switch saptamsaVariant {
            case .parasara: return "D-7: Saptamsa"
            case .jhoraAuthor: return "D-7: Saptamsa (JHora/PVR author)"
            }
        case .ashtamsa:
            switch ashtamsaVariant {
            case .regular: return "D-8: Ashtamsa"
            case .raman: return "D-8: Ashtamsa (Raman)"
            }
        case .navamsa: return "D-9: Navamsa"
        case .dasamsa:
            switch dasamsaVariant {
            case .parasara: return "D-10: Dasamsa"
            case .jhoraAuthor: return "D-10: Dasamsa (JHora/PVR author)"
            }
        case .rudramsa:
            switch rudramsaVariant {
            case .rath: return "D-11: Rudramsa (Rath)"
            case .raman: return "D-11: Rudramsa (Raman)"
            }
        case .dwadasamsa: return "D-12: Dwadasamsa"
        case .shodasamsa:
            switch shodasamsaVariant {
            case .regular: return "D-16: Shodasamsa"
            case .jhoraAuthor: return "D-16: Shodasamsa (JHora/PVR author)"
            }
        case .vimsamsa: return "D-20: Vimsamsa"
        case .chaturvimsamsa:
            switch chaturvimsamsaVariant {
            case .parasara: return "D-24: Chaturvimsamsa"
            case .jhoraAuthor: return "D-24: Chaturvimsamsa (JHora/PVR author)"
            }
        case .nakshatramsa: return "D-27: Nakshatramsa"
        case .trimsamsa:
            switch trimsamsaVariant {
            case .parasara: return "D-30: Trimsamsa (Parashara)"
            case .parivritti: return "D-30: Trimsamsa (Parivritti)"
            case .simple: return "D-30: Trimsamsa (Simple)"
            }
        case .khavedamsa: return "D-40: Khavedamsa"
        case .akshavedamsa: return "D-45: Akshavedamsa"
        case .shashtyamsa:
            switch shashtyamsaVariant {
            case .parasara: return "D-60: Shashtyamsa"
            case .jhoraAuthor: return "D-60: Shashtyamsa (JHora/PVR author)"
            }
        case .ashtottaramsa:
            switch ashtottaramsaVariant {
            case .regular: return "D-108: Ashtottaramsa"
            case .jhoraAuthor: return "D-108: Ashtottaramsa (JHora/PVR author)"
            }
        case .nadiamsa:
            switch nadiamsaVariant {
            case .regular: return "D-150: Nadiamsa"
            case .chandraKalaNadi: return "D-150: Nadiamsa (Chandra Kala Nadi)"
            case .jhoraAuthor: return "D-150: Nadiamsa (JHora/PVR author)"
            }
        case .composite:
            switch compositeVariant {
            case .navamsaNavamsa: return "D-81: Navamsa-Navamsa"
            case .dwadasamsaDwadasamsa: return "D-144: Dwadasamsa-Dwadasamsa"
            }
        }
    }

    func amsaRuler(for position: DivisionalChartPosition) -> String? {
        guard position.rulerIndex > 0 else { return nil }
        let index = position.rulerIndex - 1

        switch kind {
        case .hora where horaVariant == .parasara: return Self.ruler(Self.rulersHora, at: index)
        case .drekkana where drekkanaVariant == .parasara: return Self.ruler(Self.rulersDrekkana, at: index)
        case .chaturthamsa: return Self.ruler(Self.rulersChaturthamsa, at: index)
        case .saptamsa: return Self.ruler(Self.rulersSaptamsa, at: index)
        case .navamsa: return Self.ruler(Self.rulersNavamsa, at: index)
        case .dasamsa: return Self.ruler(Self.rulersDasamsa, at: index)
        case .dwadasamsa: return Self.ruler(Self.rulersDwadasamsa, at: index)
        case .shodasamsa: return Self.ruler(Self.rulersShodasamsa, at: index)
        case .vimsamsa: return Self.ruler(Self.rulersVimsamsa, at: index)
        case .chaturvimsamsa: return Self.ruler(Self.rulersChaturvimsamsa, at: index)
        case .nakshatramsa: return Self.ruler(Self.rulersNakshatramsa, at: index)
        case .trimsamsa: return Self.ruler(Self.rulersTrimsamsa, at: index)
        case .khavedamsa: return Self.ruler(Self.rulersKhavedamsa, at: index)
        case .akshavedamsa: return Self.ruler(Self.rulersAkshavedamsa, at: index)
        case .shashtyamsa: return Self.ruler(Self.rulersShashtyamsa, at: index)
        case .nadiamsa: return Self.ruler(Self.rulersNadiamsaCKN, at: index)
        default: return nil
        }
    }

    private static func ruler(_ rulers: [String], at index: Int) -> String? {
        rulers.indices.contains(index) ? rulers[index] : nil
    }

    private static let rulersHora = ["Devaas - Sun", "Pitris - Moon"]
    private static let rulersDrekkana = ["Naarada", "Agastya", "Durvaasa"]
    private static let rulersChaturthamsa = ["Sanaka", "Sanandana", "Sanat Kumaara", "Sanaatana"]
    private static let rulersSaptamsa = ["Kshaara", "Ksheera", "Dadhi", "Ghrita", "Ikshurasa", "Madya", "Shuddha Jala"]
    private static let rulersNavamsa = ["Deva", "Nara", "Rakshasa"]
    private static let rulersDasamsa = ["Indra", "Agni", "Yama", "Rakshasa", "Varuna", "Vayu", "Kubera", "Ishana", "Brahma", "Ananta"]
    private static let rulersDwadasamsa = ["Ganesha", "Ashwini Kumars", "Yama", "Sarpa"]
    private static let rulersShodasamsa = ["Brahma", "Vishnu", "Shiva", "Surya"]
    private static let rulersVimsamsa = [
        "Kali", "Gauri", "Jaya", "Lakshmi", "Vijaya", "Vimala", "Sati", "Tara",
        "Jwalamukhi", "Shaveta", "Lalita", "Bagla", "Pratyangira", "Shachi", "Raudri",
        "Bhavani", "Varda", "Jaya", "Tripura", "Sumukhi",
        "Daya", "Medha", "China Shirsha", "Pishachini", "Dhoomavati", "Matangi",
        "Bala", "Bhadra", "Aruna", "Anala", "Pingala", "Chuccuka", "Ghora", "Varahi",
        "Vaishnavi", "Sita", "Bhuvaneshi", "Bhairavi", "Mangla", "Aparajita",
    ]
    private static let rulersChaturvimsamsa = [
        "Skanda", "Parashudhara", "Anala", "Vishvakarma", "Bhaga", "Mitra",
        "Maya", "Antaka", "Vrishdhwaja", "Govinda", "Madana", "Bhima",
    ]
    private static let rulersNakshatramsa = [
        "Ashwini Kumara", "Yama", "Agni", "Brahma", "Chandra Isa", "Aditi", "Jiva",
        "Abhi", "Pitara", "Bhaga", "Aryama", "Surya", "Tvashta", "Maruta",
        "Shakragni", "Mitra", "Indra", "Rakshasa", "Varuna", "Vishvadeva",
        "Brahma", "Govinda", "Vasu", "Varuna", "Ajapata", "Ahirbudhnya", "Pusha",
    ]
    private static let rulersTrimsamsa = ["Agni", "Vayu", "Indra", "Kubera", "Varuna"]
    private static let rulersKhavedamsa = [
        "Vishnu", "Chandra", "Marichi", "Twashta", "Brahma", "Shiva",
        "Surya", "Yama", "Yakshesha", "Ghandharva", "Kala", "Varuna",
    ]
    private static let rulersAkshavedamsa = ["Brahma", "Shiva", "Vishnu"]
    private static let rulersShashtyamsa = [
        "Ghora", "Rakshasa", "Deva", "Kubera", "Yaksha", "Kinnara",
        "Bharashta", "Kulaghna", "Garala", "Vahni", "Maya", "Purishaka",
        "Apampathi", "Marut", "Kaala", "Sarpa", "Amrita", "Indu",
        "Mridu", "Komala", "Heramba", "Brahma", "Vishnu", "Maheshwara",
        "Deva", "Ardra", "Kalinasa", "Kshitishwara", "Kamalakara", "Gulika",
        "Mrityu", "Kala", "Davagni", "Ghora", "Yama", "Kantaka",
        "Sudha", "Amrita", "Poornachandra", "Vishadagdha", "Kulanasa", "Vamsa Khaya",
        "Utpata", "Kala", "Saumya", "Komala", "Sheetala", "Karala damshtra",
        "Chandramukhi", "Praveena", "Kala Pavaka", "Dandayudha", "Nirmala", "Saumya",
        "Kroora", "AtiSheetala", "Amrita", "Payodhi", "Bhramana", "Chandrarekha",
    ]
    private static let rulersNadiamsaCKN = [
        "Vasudha", "Vaishnavi", "Brahmi", "Kalakoota", "Sankari",
        "Sudhakarasama", "Saumya", "Suraa", "Maaya", "Manoharaa",
        "Maadhavi", "Manjuswana", "Ghoraa", "Kumbhini", "Kutilaa",
        "Prabhaa", "Paraa", "Payaswini", "Malaa", "Jagathi",
        "Jarjhari", "Dhruvaa", "Musalaa", "Mudgala", "Pasaa",
        "Chambaka", "Daamini", "Mahi", "Kalushaa", "Kamalaa",
        "Kanthaa", "Kaalaa", "Karikaraa", "Kshamaa", "Durdharaa",
        "Durbhagaa", "Viswa", "Visirnaa", "Vihwala", "Anilaa",
        "Bhima", "Sukhaprada", "Snigdha", "Sodaraa", "Surasundari",
        "Amritaprasini", "Karalaa", "KamadrukkaraVeerini", "Gahwaraa", "Kundini",
        "Kanthaa", "Vishakhya", "Vishanaasini", "Nirmada", "Seethala",
        "Nimnaa", "Preeta", "Priyavivardhani", "Manaadha", "Durbhaga",
        "Chitraa", "Vichitra", "Chirajivini", "Boopa", "Gadaaharaa",
        "Naalaa", "Gaalavee", "Nirmalaa", "Nadi", "Sudha",
        "Mritamsuga", "Kaali", "Kaalika", "Kalushankura", "Krailokyamohanakari",
        "Mahaamaayaa", "Suseethala", "Sukhadaa", "Suprabhaa", "Sobhaa",
        "Sobhana", "Sivadaa", "Siva", "Balaa", "Jwalaa",
        "Gadaa", "Gaadaa", "Sootana", "Sumanoharaa", "Somavalli",
        "Somalatha", "Mangala", "Mudrika", "Sudha", "Melaa",
        "Apavargaa", "Pasyathaa", "Navaneetha", "Nisachari", "Nivrithi",
        "Nirgathaa", "Saaraa", "Samagaa", "Samadaa", "Samaa",
        "Visvambharaa", "Kumari", "Kokila", "Kunjarakrithi", "Indra",
        "Swaahaa", "Swadha", "Vahni", "Preethaa", "Yakshi",
        "Achalaprabha", "Saarini", "Madhuraa", "Maitri", "Harini",
        "Haarini", "Maruthaa", "DHananjaya", "Dhanakari", "Dhanada",
        "Kaccapa", "Ambuja", "Isaani", "Soolini", "Raudri",
        "Sivaasivakari", "Kalaa", "Kundaa", "Mukundaa", "Bharata",
        "Kadali", "Smaraa", "Basitha", "Kodala", "Kokilamsa",
        "Kaamini", "Kalasodbhava", "Viraprasoo", "Sangaraa", "Sathayagna",
        "Sataavari", "Sragvi", "Paatalini", "Naagapankaja", "Parameswari",
    ]
}
