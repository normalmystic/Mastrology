/// Metadata vocabulary for selectable dasa systems.
///
/// Calculation options are exposed as typed properties on `DasaDefinition`.
/// The old serialized option-key/default-vector compatibility layer is gone.

public struct DasaCalculationPath: Sendable, Equatable, Hashable {
    public enum Family: String, Sendable {
        case graha
        case rasi
        case annual
        case special
        case chakra
    }

    public let family: Family
    public let id: DasaId

    public var rawValue: String { "\(family.rawValue)/\(id.wireId)" }
}

public enum DasaEntrypoint: String, Sendable {
    case getVimsottariDhasaBhukthi = "get_vimsottari_dhasa_bhukthi"
    case getAshtottariDhasaBhukthi = "get_ashtottari_dhasa_bhukthi"
    case getDhasaBhukthi = "get_dhasa_bhukthi"
    case getDhasaAntardhasa = "get_dhasa_antardhasa"
    case getRashmiDhasaBhukthi = "get_rashmi_dhasa_bhukthi"
    case getAshtakaVargaDhasaBhukthi = "get_ashtaka_varga_dhasa_bhukthi"
    case narayanaDhasaForDivisionalChart = "narayana_dhasa_for_divisional_chart"
    case lagnaKendradhiRasiDhasa = "lagna_kendradhi_rasi_dhasa"
    case karakaKendradhiRasiDhasa = "karaka_kendradhi_rasi_dhasa"
    case muddaDhasaBhukthi = "mudda_dhasa_bhukthi"
    case varshaVimsottariDhasaBhukthi = "varsha_vimsottari_dhasa_bhukthi"
    case varshaNarayanaDhasaBhukthi = "varsha_narayana_dhasa_bhukthi"
    case mahaDasa = "maha_dasa"
}

private extension DasaDomain {
    var defaultCalculationFamily: DasaCalculationPath.Family {
        switch self {
        case .graha, .nakshatra, .karaka: .graha
        case .rasi: .rasi
        case .annual: .annual
        case .special: .special
        }
    }
}

public protocol DasaDefinition: Sendable {
    var id: DasaId { get }
    var calculationPath: DasaCalculationPath { get }
    var domain: DasaDomain { get }
    var entrypoint: DasaEntrypoint { get }
    var multiCycleCount: Int? { get }
    var isSelectable: Bool { get }
    var resultShape: DasaResultShape { get }

    var useTribhagiVariation: Bool? { get }
    var seedStar: Int? { get }
    var dhasaStartingBody: VedicCalculationOptions.DasaCalcOptions.DasaStartingBody? { get }
    var starPositionFromMoon: VedicCalculationOptions.DasaCalcOptions.StarPositionFromMoon? { get }
    var antardhasaOption: VedicCalculationOptions.DasaCalcOptions.AntardhasaOption? { get }
    var useRasiBhukthiVariation: Bool? { get }
    var tithiIndex: Int? { get }
    var years: Int? { get }
    var months: Int? { get }
    var sixtyHours: Int? { get }
    var depth: VedicCalculationOptions.DasaCalcOptions.DasaDepth? { get }
    var roundDuration: Bool? { get }
    var aayurType: VedicCalculationOptions.DasaCalcOptions.AayurType? { get }
    var applyHaranas: Bool? { get }
    var method: Int? { get }
    var mahadhasaLordHasNoAntardhasa: Bool? { get }
    var naisargikaAntardhasaOption1: Bool? { get }
    var naisargikaAntardhasaOption2: Bool? { get }
    var karakaShowAsPair: Int? { get }
    var ashtakavargaMethod: VedicCalculationOptions.DasaCalcOptions.AshtakavargaDasaMethod? { get }
    var ashtakavargaStartRule: VedicCalculationOptions.DasaCalcOptions.AshtakavargaStartRule? { get }
    var ashtakavargaSequenceRule: VedicCalculationOptions.DasaCalcOptions.AshtakavargaSequenceRule? { get }
    var ashtakavargaUserDefinedFirst: Int? { get }
    var ashtakavargaRoundingMode: VedicCalculationOptions.DasaCalcOptions.AshtakavargaRoundingMode? { get }
    var shoolaHouseIndex: Int? { get }
    var shoolaAntardhasaSeedOption: Int? { get }
    var karakaIndex: Int? { get }
    var charaMethod: VedicCalculationOptions.DasaCalcOptions.CharaType? { get }
    var gender: Int? { get }
    var sandhyaUsePachakaVariation: Bool? { get }
    var sudarsanaAntardhasaFromLordOfDasaSign: Bool? { get }
    var yearDuration: VedicCalculationOptions.DasaCalcOptions.DasaYearDurationType? { get }
    var savanaYearMethod: VedicCalculationOptions.DasaCalcOptions.SavanaYearMethod? { get }
    var varshaNarayana: Bool? { get }
    var taraMethod: VedicCalculationOptions.DasaCalcOptions.TaraType? { get }
    var rashmiMethod: VedicCalculationOptions.DasaCalcOptions.RashmiType? { get }
    var drigMethod: VedicCalculationOptions.DasaCalcOptions.DrigType? { get }
    var kalachakraMethod: VedicCalculationOptions.DasaCalcOptions.KalachakraType? { get }
    var mandookaMethod: VedicCalculationOptions.DasaCalcOptions.MandookaType? { get }
    var padhanadhamsaMethod: VedicCalculationOptions.DasaCalcOptions.PadhanadhamsaType? { get }
    var chathurvidhaMethod: VedicCalculationOptions.DasaCalcOptions.ChathurvidhaType? { get }
}

public extension DasaDefinition {
    var useTribhagiVariation: Bool? { nil }
    var seedStar: Int? { nil }
    var dhasaStartingBody: VedicCalculationOptions.DasaCalcOptions.DasaStartingBody? { nil }
    var starPositionFromMoon: VedicCalculationOptions.DasaCalcOptions.StarPositionFromMoon? { nil }
    var antardhasaOption: VedicCalculationOptions.DasaCalcOptions.AntardhasaOption? { nil }
    var useRasiBhukthiVariation: Bool? { nil }
    var tithiIndex: Int? { nil }
    var years: Int? { nil }
    var months: Int? { nil }
    var sixtyHours: Int? { nil }
    var depth: VedicCalculationOptions.DasaCalcOptions.DasaDepth? { nil }
    var roundDuration: Bool? { nil }
    var aayurType: VedicCalculationOptions.DasaCalcOptions.AayurType? { nil }
    var applyHaranas: Bool? { nil }
    var method: Int? { nil }
    var mahadhasaLordHasNoAntardhasa: Bool? { nil }
    var naisargikaAntardhasaOption1: Bool? { nil }
    var naisargikaAntardhasaOption2: Bool? { nil }
    var karakaShowAsPair: Int? { nil }
    var ashtakavargaMethod: VedicCalculationOptions.DasaCalcOptions.AshtakavargaDasaMethod? { nil }
    var ashtakavargaStartRule: VedicCalculationOptions.DasaCalcOptions.AshtakavargaStartRule? { nil }
    var ashtakavargaSequenceRule: VedicCalculationOptions.DasaCalcOptions.AshtakavargaSequenceRule? { nil }
    var ashtakavargaUserDefinedFirst: Int? { nil }
    var ashtakavargaRoundingMode: VedicCalculationOptions.DasaCalcOptions.AshtakavargaRoundingMode? { nil }
    var shoolaHouseIndex: Int? { nil }
    var shoolaAntardhasaSeedOption: Int? { nil }
    var karakaIndex: Int? { nil }
    var charaMethod: VedicCalculationOptions.DasaCalcOptions.CharaType? { nil }
    var gender: Int? { nil }
    var sandhyaUsePachakaVariation: Bool? { nil }
    var sudarsanaAntardhasaFromLordOfDasaSign: Bool? { nil }
    var yearDuration: VedicCalculationOptions.DasaCalcOptions.DasaYearDurationType? { nil }
    var savanaYearMethod: VedicCalculationOptions.DasaCalcOptions.SavanaYearMethod? { nil }
    var varshaNarayana: Bool? { nil }
    var taraMethod: VedicCalculationOptions.DasaCalcOptions.TaraType? { nil }
    var rashmiMethod: VedicCalculationOptions.DasaCalcOptions.RashmiType? { nil }
    var drigMethod: VedicCalculationOptions.DasaCalcOptions.DrigType? { nil }
    var kalachakraMethod: VedicCalculationOptions.DasaCalcOptions.KalachakraType? { nil }
    var mandookaMethod: VedicCalculationOptions.DasaCalcOptions.MandookaType? { nil }
    var padhanadhamsaMethod: VedicCalculationOptions.DasaCalcOptions.PadhanadhamsaType? { nil }
    var chathurvidhaMethod: VedicCalculationOptions.DasaCalcOptions.ChathurvidhaType? { nil }
}

public protocol DasaDefinitionProvider {
    static var definitions: [any DasaDefinition] { get }
}

public extension DasaDefinitionProvider {
    static func definition(for dasaId: DasaId) -> any DasaDefinition {
        definitions.first { $0.id == dasaId } ?? definitions[0]
    }
}

public struct GrahaDasaDefinition: DasaDefinition {
    public let id: DasaId
    public let calculationPath: DasaCalculationPath
    public let domain: DasaDomain
    public let entrypoint: DasaEntrypoint
    public let multiCycleCount: Int?
    public let isSelectable: Bool
    public let resultShape: DasaResultShape

    public init(
        id: DasaId,
        calculationPath: DasaCalculationPath? = nil,
        domain: DasaDomain = .graha,
        entrypoint: DasaEntrypoint,
        multiCycleCount: Int? = nil,
        isSelectable: Bool = true,
        resultShape: DasaResultShape = .grahaLord
    ) {
        self.id = id
        self.calculationPath = calculationPath ?? DasaCalculationPath(family: domain.defaultCalculationFamily, id: id)
        self.domain = domain
        self.entrypoint = entrypoint
        self.multiCycleCount = multiCycleCount
        self.isSelectable = isSelectable
        self.resultShape = resultShape
    }
}

public struct RasiDasaDefinition: DasaDefinition {
    public let id: DasaId
    public let calculationPath: DasaCalculationPath
    public let domain: DasaDomain
    public let entrypoint: DasaEntrypoint
    public let multiCycleCount: Int?
    public let isSelectable: Bool
    public let resultShape: DasaResultShape

    public init(
        id: DasaId,
        calculationPath: DasaCalculationPath? = nil,
        domain: DasaDomain = .rasi,
        entrypoint: DasaEntrypoint,
        multiCycleCount: Int? = nil,
        isSelectable: Bool = true,
        resultShape: DasaResultShape = .rasiLord
    ) {
        self.id = id
        self.calculationPath = calculationPath ?? DasaCalculationPath(family: domain.defaultCalculationFamily, id: id)
        self.domain = domain
        self.entrypoint = entrypoint
        self.multiCycleCount = multiCycleCount
        self.isSelectable = isSelectable
        self.resultShape = resultShape
    }
}

public struct NakshatraDasaDefinition: DasaDefinition {
    public enum ChildDivision: Sendable {
        case equal
        case proportional
    }

    public enum ElementSource: Sendable {
        case yoga
        case tithi
        case karana
    }

    public struct StarGroup: Sendable {
        public let lord: GrahaId
        public let starCount: Int

        public init(lord: GrahaId, starCount: Int) {
            self.lord = lord
            self.starCount = starCount
        }
    }

    public enum Seeding: Sendable {
        case nakshatraCyclic(seedLord: GrahaId, direction: Int)
        case nakshatraGrouped([StarGroup])
        case nakshatraAshtottari
        case vimsottariAdhipati
        case element(source: ElementSource, span: Double, lordByElement: [Int: GrahaId])
    }

    public let id: DasaId
    public let calculationPath: DasaCalculationPath
    public let domain: DasaDomain
    public let entrypoint: DasaEntrypoint
    public let multiCycleCount: Int?
    public let isSelectable: Bool
    public let resultShape: DasaResultShape
    public let seeding: Seeding
    public let defaultSeedStar: Int
    public let childDivision: ChildDivision
    public let baseCycleCount: Int
    public let tribhagiDurationFactor: Double
    public let tribhagiCycleMultiplier: Int
    public let defaultAntardhasaOption: VedicCalculationOptions.DasaCalcOptions.AntardhasaOption

    public var seedStar: Int? { defaultSeedStar }
    public var antardhasaOption: VedicCalculationOptions.DasaCalcOptions.AntardhasaOption? { defaultAntardhasaOption }

    public init(
        id: DasaId,
        calculationPath: DasaCalculationPath? = nil,
        domain: DasaDomain = .graha,
        entrypoint: DasaEntrypoint,
        multiCycleCount: Int? = nil,
        isSelectable: Bool = true,
        resultShape: DasaResultShape = .grahaLord,
        seeding: Seeding,
        defaultSeedStar: Int = 3,
        childDivision: ChildDivision,
        baseCycleCount: Int = 1,
        tribhagiDurationFactor: Double = 1.0 / 3.0,
        tribhagiCycleMultiplier: Int = 3,
        defaultAntardhasaOption: VedicCalculationOptions.DasaCalcOptions.AntardhasaOption = .sameForward
    ) {
        self.id = id
        self.calculationPath = calculationPath ?? DasaCalculationPath(family: domain.defaultCalculationFamily, id: id)
        self.domain = domain
        self.entrypoint = entrypoint
        self.multiCycleCount = multiCycleCount
        self.isSelectable = isSelectable
        self.resultShape = resultShape
        self.seeding = seeding
        self.defaultSeedStar = defaultSeedStar
        self.childDivision = childDivision
        self.baseCycleCount = baseCycleCount
        self.tribhagiDurationFactor = tribhagiDurationFactor
        self.tribhagiCycleMultiplier = tribhagiCycleMultiplier
        self.defaultAntardhasaOption = defaultAntardhasaOption
    }
}

public typealias KarakaDasaDefinition = GrahaDasaDefinition
public typealias AnnualDasaDefinition = GrahaDasaDefinition
public typealias SpecialDasaDefinition = GrahaDasaDefinition
