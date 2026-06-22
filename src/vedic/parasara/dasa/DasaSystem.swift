import Foundation

public struct DasaSystem: Sendable {
    public init() {}

    public static var supportedDasaIds: [DasaId] { DasaId.native }

    private static func route(
        for dasaId: DasaId,
        horoscope: Horoscope
    ) throws -> any DasaTimelineSourceContext {
        switch dasaId {
        case .graha(.vimsottari), .graha(.rasiBhukthiVimsottari):
            let definition = VimsottariDasa.definition(for: dasaId)
            return VimsottariDasa(horoscope, definition: definition)
        case .graha(.ashtottari):
            return AshtottariDasa(horoscope)
        case .graha(.yogini):
            return YoginiDasa(horoscope)
        case .graha(.yogaVimsottari):
            return YogaVimsottariDasa(horoscope)
        case .graha(.tithiAshtottari):
            return TithiAshtottariDasa(horoscope)
        case .graha(.tithiYogini):
            return TithiYoginiDasa(horoscope)
        case .graha(.shodashottari):
            return ShodashottariDasa(horoscope)
        case .graha(.dwadashottari):
            return DwadashottariDasa(horoscope)
        case .graha(.dwisatpathi):
            return DwisaptatiSamaDasa(horoscope)
        case .graha(.panchottari):
            return PanchottariDasa(horoscope)
        case .graha(.satabdika):
            return ShatabdikaDasa(horoscope)
        case .graha(.chaturaaseetiSama):
            return ChaturashitiSamaDasa(horoscope)
        case .graha(.karanaChaturaaseethiSama):
            return KaranaChaturashitiSamaDasa(horoscope)
        case .graha(.shashtisama):
            return ShastihayaniDasa(horoscope)
        case .graha(.shattrimsaSama):
            return ShatTrimshaSamaDasa(horoscope)
        case .graha(.naisargika):
            return NaisargikaParasaraDasa(horoscope)
        case .graha(.tara):
            return TaraDasa(horoscope)
        case .graha(.buddhiGathi):
            return BuddhiGathiDasa(horoscope)
        case .graha(.kaala):
            return KaalaDasa(horoscope)
        case .graha(.aayu), .graha(.pindaAayu), .graha(.nisargaAayu), .graha(.amsaAayu):
            let definition = AayuDasa.definition(for: dasaId)
            switch dasaId {
            case .graha(.pindaAayu):
                return AayuDasa(horoscope, forcedType: .pinda, definition: definition)
            case .graha(.nisargaAayu):
                return AayuDasa(horoscope, forcedType: .nisarga, definition: definition)
            case .graha(.amsaAayu):
                return AayuDasa(horoscope, forcedType: .amsa, definition: definition)
            default:
                return AayuDasa(horoscope, definition: definition)
            }
        case .graha(.rashmi):
            return RashmiDasa(horoscope)
        case .graha(.patyayini):
            return PatyayiniDasa(horoscope)
        case .graha(.naisargikaGrahaSP):
            return NaisargikaGrahaDasaSP(horoscope)
        case .graha(.moola):
            return MoolaDasa(horoscope)
        case .graha(.karakaKendradiGraha):
            return KarakaKendradiGrahaDasa(horoscope)
        case .graha(.vimsottariAdvanced):
            return VimsottariDasaAdvanced(horoscope)
        case .graha(.ashtakaVargaPlanet), .graha(.ashtakaVargaPinda):
            let mode: AshtakavargaDasa.Mode = dasaId == .ashtakaVargaPinda ? .pindaPlanet : .bavPlanet
            return AshtakavargaDasa(horoscope, mode: mode)
        case .nakshatra(.saptharishiNakshathra):
            return SaptharishiNakshatraDasa(horoscope)
        case .karaka(.karaka):
            return KarakaDasa(horoscope)
        case .special(.panchasvara):
            return PanchasvaraDasa(horoscope)
        case .special(.sudarsanaChakra):
            let definition = SudarsanaChakraDasa.definition(for: dasaId)
            let options = (horoscope.ctx.calcOptions as? VedicCalculationOptions)?.Dasa
                ?? VedicCalculationOptions.DasaCalcOptions()
            return try SudarsanaChakraDasa(
                horoscope,
                divisionalChart: options.divisionalChart,
                definition: definition
            )
        case .annual(.mudda), .annual(.varshaVimsottari):
            let definition = MuddaDasa.definition(for: dasaId)
            return MuddaDasa(horoscope, definition: definition)
        case .annual(.varshaNarayana):
            let definition = NarayanaWaveDasa.definition(for: dasaId)
            return NarayanaWaveDasa(horoscope, definition: definition)
        case .rasi(.narayana):
            let definition = NarayanaWaveDasa.definition(for: dasaId)
            return NarayanaWaveDasa(horoscope, definition: definition)
        case .rasi(.narayanaSama):
            return NarayanaSamaDasa(horoscope)
        case .rasi(.lagnaKendraadhi), .rasi(.karakaKendraadhi):
            let definition = KendradhiDasa.definition(for: dasaId)
            let variant: KendradhiDasa.Variant = dasaId == .karakaKendraadhi ? .karaka(index: 1) : .lagna
            return KendradhiDasa(horoscope, variant: variant, definition: definition)
        case .rasi(.sudasa):
            return SudasaDasa(horoscope)
        case .rasi(.drig):
            return DrigWaveDasa(horoscope)
        case .rasi(.niryaana):
            return NiryaanaDasa(horoscope)
        case .rasi(.nirayaanaShoola):
            return NirayaanaShoolaDasa(horoscope)
        case .rasi(.shoola):
            return ShoolaWaveDasa(horoscope)
        case .rasi(.chara):
            return CharaWaveDasa(horoscope)
        case .rasi(.lagnamsaka):
            return LagnamsakaDasa(horoscope)
        case .rasi(.padhanadhamsa):
            return PadhanadhamsaDasa(horoscope)
        case .rasi(.mandooka):
            return MandookaWaveDasa(horoscope)
        case .rasi(.sthira):
            return SthiraDasa(horoscope)
        case .rasi(.taraLagna):
            return TaraLagnaDasa(horoscope)
        case .rasi(.brahma):
            return BrahmaDasa(horoscope)
        case .rasi(.varnada):
            return VarnadaDasa(horoscope)
        case .rasi(.yogardha):
            return YogardhaDasa(horoscope)
        case .rasi(.navamsa):
            return NavamsaWaveDasa(horoscope)
        case .rasi(.paryaaya):
            return ParyaayaDasa(horoscope)
        case .rasi(.trikona):
            return TrikonaWaveDasa(horoscope)
        case .rasi(.naisargikaRasi):
            return NaisargikaRasiDasa(horoscope)
        case .rasi(.kalachakra):
            return KalachakraWaveDasa(horoscope)
        case .rasi(.chakra):
            return ChakraDasa(horoscope)
        case .rasi(.sandhya), .rasi(.pachaka):
            let definition = SandhyaDasa.definition(for: dasaId)
            let variant: SandhyaDasa.Variant = dasaId == .pachaka ? .pachaka : .sandhya
            return SandhyaDasa(horoscope, variant: variant, definition: definition)
        case .rasi(.raashiyanka):
            return RaashiyankaDasa(horoscope)
        case .rasi(.su):
            return SuDasa(horoscope)
        case .rasi(.ashtakaVargaSign):
            return AshtakavargaDasa(horoscope)
        case .rasi(.chathurvidhaLagnaUtthara),
             .rasi(.chathurvidhaKendraUtthara),
             .rasi(.chathurvidhaTrikonaUtthara),
             .rasi(.chathurvidhaDashaUtthara):
            let definition = ChathurvidhaUttharaDasa.definition(for: dasaId)
            let method: ChathurvidhaUttharaDasa.Method
            switch dasaId {
            case .chathurvidhaKendraUtthara: method = .kendra
            case .chathurvidhaTrikonaUtthara: method = .trikona
            case .chathurvidhaDashaUtthara: method = .dasha
            default: method = .lagna
            }
            return ChathurvidhaUttharaDasa(horoscope, method: method, definition: definition)

 // namesakes (ids in `DasaId.addedNewly`, validated against the traditional reference).
        case .rasi(.narayanaNew):
            return NarayanaDasaNew(horoscope)
        case .rasi(.charaNew):
            return CharaDasa(horoscope)
        case .rasi(.drigNew):
            return DrigDasa(horoscope)
        case .rasi(.shoolaNew):
            return ShoolaDasa(horoscope)
        case .rasi(.mandookaNew):
            return MandookaDasa(horoscope)
        case .rasi(.navamsaNew):
            return NavamsaDasa(horoscope)
        case .rasi(.trikonaNew):
            return TrikonaDasa(horoscope)
        case .rasi(.lagnaKendradiNew):
            return LagnaKendradiDasa(horoscope)
        case .rasi(.kalachakraNew):
            return KalachakraDasa(horoscope)
        case .rasi(.sudarshanaChakraNew):
            return SudarshanaChakraDasa(horoscope)
        case .graha(.naisargikaGrahaNew):
            return NaisargikaGrahaDasaNew(horoscope)
        }
    }

    public func timeline(
        for horoscope: Horoscope,
        id: DasaId
    ) throws -> DasaTimeline {
        let dasa = try Self.route(for: id, horoscope: horoscope)
        let definition = dasa.definition
        let entries = try dasa.timelineEntries()
        return DasaTimeline(
            id: definition.id,
            metadata: DasaMetadata(
                id: definition.id,
                domain: definition.domain,
                resultShape: definition.resultShape,
                calculationPath: definition.calculationPath.rawValue
            ),
            entries: entries
        )
    }

    public func definition(
        for horoscope: Horoscope,
        id: DasaId
    ) throws -> any DasaDefinition {
        try Self.route(for: id, horoscope: horoscope).definition
    }

}
