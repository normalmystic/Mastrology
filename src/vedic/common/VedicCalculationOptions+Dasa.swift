// Dasa compatibility options are canonical to the checked-in golden fixtures and

public extension VedicCalculationOptions {
 /// Production-facing configuration for native dasa execution.
 ///
 /// These options are intentionally stored on `VedicCalculationOptions` instead of
 /// individual dasa engines because the compatibility surface exposes most knobs through one shared
 /// UI/options dialog. The `.traditional` path should ignore these values unless an
 /// existing native engine already has an explicitly documented `.jhora` behavior
 /// branch. Native `.jhora` engines map these properties to the matching JHora
 /// options only when `calcBehavior == .jhora`.
    struct DasaCalcOptions: Sendable {
 /// Selectable dasa. The id is resolved through `DasaSystem`.
        public var selectedDasa: DasaId

 /// JHora `dhasa_level_index` (1...6). Controls whether only maha periods or
 /// progressively deeper bhukthi/antara levels are emitted.
        public var depth: DasaDepth

 /// JHora `dhasa_duration_type`, forwarded to `drik.dhasa_year_duration`.
 /// The default follows JHora's true sidereal year behavior.
        public var yearDuration: DasaYearDurationType

 /// JHora `savana_year_method`, used only when the selected duration type
 /// needs savana-year resolution.
        public var savanaYearMethod: SavanaYearMethod

 /// Shared JHora antardasa ordering option for nakshatra-family dasas.
        public var antardhasaOption: AntardhasaOption

 /// Shared JHora seed mode for dasas that start from Moon-relative stars.
        public var starPositionFromMoon: StarPositionFromMoon

 /// 1-based nakshatra seed index as used by JHora's UI defaults.
        public var seedStar: Int

 /// JHora `dhasa_starting_planet`. Supports grahas and the special
 /// string-coded lagna/sphuta seeds accepted by the JHora option surface.
        public var dhasaStartingBody: DasaStartingBody

 /// JHora tribhagi flag; when true, supported dasas divide duration and
 /// repeat cycles according to the JHora tribhagi algorithm.
        public var useTribhagiVariation: Bool

 /// Vimsottari-only JHora variation that emits rasi-bhukthi behavior.
        public var useRasiBhukthiVariation: Bool

 /// Typed varga chart passed to chart-coupled dasas.
        public var divisionalChart: DivisionalChart

 /// 1-based tithi selector for tithi-seeded dasas.
        public var tithiIndex: Int

 /// Annual/progressed dasa epoch controls. These map to JHora's
 /// `years`, `months`, and `sixty_hours` kwargs.
        public var years: Int
        public var months: Int
        public var sixtyHours: Int

 /// Display rounding flag used by several JHora dasa modules. Computation
 /// still uses full precision; this only affects returned rows.
        public var roundDuration: Bool

 /// Aayu dasa subtype. `.none` preserves the composite/default JHora path.
        public var aayurType: AayurType

 /// Naisargika-specific switches matching JHora's three checkbox options.
        public var mahadhasaLordHasNoAntardhasa: Bool
        public var naisargikaAntardhasaOption1: Bool
        public var naisargikaAntardhasaOption2: Bool

 /// Moola dasa seed/correction options retained for the canonical JHora API,
 /// even though Moola is not in `supported_dhasas`.
        public var moolaUseLagnaForSeed: Bool
        public var moolaUseSunForSeed: Bool
        public var moolaUseMoonForSeed: Bool
        public var moolatrikonaCorrection: Int

 /// Ashtakavarga dasa method and ordering controls. Virtual ids such as
 /// `ashtaka_varga_planet` and `ashtaka_varga_sign` keep their manifest
 /// defaults for method selection; the remaining fields are still forwarded.
        public var ashtakavargaMethod: AshtakavargaDasaMethod
        public var ashtakavargaStartRule: AshtakavargaStartRule
        public var ashtakavargaSequenceRule: AshtakavargaSequenceRule

 /// Method selectors for JHora modules that expose multiple published
 /// variants behind one function.
        public var rashmiMethod: RashmiType
        public var taraMethod: TaraType
        public var charaMethod: CharaType
        public var drigMethod: DrigType
        public var kalachakraMethod: KalachakraType
        public var mandookaMethod: MandookaType
        public var padhanadhamsaMethod: PadhanadhamsaType

 /// Module-specific numeric switches that JHora models directly as ints.
        public var sudasaAntardhasaOption: Int
        public var shoolaHouseIndex: Int
        public var shoolaAntardhasaSeedOption: Int
        public var karakaIndex: Int
        public var karakaShowAsPair: Int
        public var gender: Int
        public var varshaNarayana: Bool

 /// Ashtakavarga optional seed and returned-duration formatting controls.
        public var ashtakavargaUserDefinedFirst: Int?
        public var ashtakavargaRoundingMode: AshtakavargaRoundingMode

 /// Sandhya/Pachaka switch. The virtual id `pachaka` forces this on; this
 /// property lets callers request the same variation through the base id.
        public var sandhyaUsePachakaVariation: Bool

 /// Raashiyanka/Rasyamsaka method controls from `raashiyanka.py`.
        public var raashiyankaProgressionMethod: RaashiyankaProgressionMethod
        public var raashiyankaDurationMethod: RaashiyankaDurationMethod
        public var raashiyankaSublevelSplit: RaashiyankaSublevelSplit

 /// Chathurvidha Utthara method selector. Virtual ids keep their manifest
 /// method defaults; this remains available for direct generic use.
        public var chathurvidhaMethod: ChathurvidhaType

 /// Sudarsana Chakra dasa-specific controls.
        public var sudarsanaChakra: SudarsanaChakraOptions

        public init(
            selectedDasa: DasaId = .vimsottari,
            depth: DasaDepth = .antara,
            yearDuration: DasaYearDurationType = .jhoraDefault,
            savanaYearMethod: SavanaYearMethod = .jhoraProspective,
            antardhasaOption: AntardhasaOption = .sameForward,
            starPositionFromMoon: StarPositionFromMoon = .birth,
            seedStar: Int = 3,
            dhasaStartingBody: DasaStartingBody = .moon,
            useTribhagiVariation: Bool = false,
            useRasiBhukthiVariation: Bool = false,
            divisionalChart: DivisionalChart = .rasi,
            tithiIndex: Int = 1,
            years: Int = 1,
            months: Int = 1,
            sixtyHours: Int = 1,
            roundDuration: Bool = true,
            aayurType: AayurType = .none,
            mahadhasaLordHasNoAntardhasa: Bool = true,
            naisargikaAntardhasaOption1: Bool = false,
            naisargikaAntardhasaOption2: Bool = false,
            moolaUseLagnaForSeed: Bool = true,
            moolaUseSunForSeed: Bool = true,
            moolaUseMoonForSeed: Bool = true,
            moolatrikonaCorrection: Int = 12,
            ashtakavargaMethod: AshtakavargaDasaMethod = .savSign,
            ashtakavargaStartRule: AshtakavargaStartRule = .maxStrength,
            ashtakavargaSequenceRule: AshtakavargaSequenceRule = .strengthOrder,
            rashmiMethod: RashmiType = .bphsHighestRay,
            taraMethod: TaraType = .sanjayRath,
            charaMethod: CharaType = .knRao,
            drigMethod: DrigType = .pvrPaper,
            kalachakraMethod: KalachakraType = .pvrBook,
            mandookaMethod: MandookaType = .knRao,
            padhanadhamsaMethod: PadhanadhamsaType = .irangattiRangacharya,
            sudasaAntardhasaOption: Int = 2,
            shoolaHouseIndex: Int = 1,
            shoolaAntardhasaSeedOption: Int = 2,
            karakaIndex: Int = 1,
            karakaShowAsPair: Int = 2,
            gender: Int = 0,
            varshaNarayana: Bool = false,
            ashtakavargaUserDefinedFirst: Int? = nil,
            ashtakavargaRoundingMode: AshtakavargaRoundingMode = .decimals,
            sandhyaUsePachakaVariation: Bool = false,
            raashiyankaProgressionMethod: RaashiyankaProgressionMethod = .taraChandShastri,
            raashiyankaDurationMethod: RaashiyankaDurationMethod = .knRao,
            raashiyankaSublevelSplit: RaashiyankaSublevelSplit = .equal,
            chathurvidhaMethod: ChathurvidhaType = .lagna,
            sudarsanaChakra: SudarsanaChakraOptions = SudarsanaChakraOptions()
        ) {
            self.selectedDasa = selectedDasa
            self.depth = depth
            self.yearDuration = yearDuration
            self.savanaYearMethod = savanaYearMethod
            self.antardhasaOption = antardhasaOption
            self.starPositionFromMoon = starPositionFromMoon
            self.seedStar = seedStar
            self.dhasaStartingBody = dhasaStartingBody
            self.useTribhagiVariation = useTribhagiVariation
            self.useRasiBhukthiVariation = useRasiBhukthiVariation
            self.divisionalChart = divisionalChart
            self.tithiIndex = tithiIndex
            self.years = years
            self.months = months
            self.sixtyHours = sixtyHours
            self.roundDuration = roundDuration
            self.aayurType = aayurType
            self.mahadhasaLordHasNoAntardhasa = mahadhasaLordHasNoAntardhasa
            self.naisargikaAntardhasaOption1 = naisargikaAntardhasaOption1
            self.naisargikaAntardhasaOption2 = naisargikaAntardhasaOption2
            self.moolaUseLagnaForSeed = moolaUseLagnaForSeed
            self.moolaUseSunForSeed = moolaUseSunForSeed
            self.moolaUseMoonForSeed = moolaUseMoonForSeed
            self.moolatrikonaCorrection = moolatrikonaCorrection
            self.ashtakavargaMethod = ashtakavargaMethod
            self.ashtakavargaStartRule = ashtakavargaStartRule
            self.ashtakavargaSequenceRule = ashtakavargaSequenceRule
            self.rashmiMethod = rashmiMethod
            self.taraMethod = taraMethod
            self.charaMethod = charaMethod
            self.drigMethod = drigMethod
            self.kalachakraMethod = kalachakraMethod
            self.mandookaMethod = mandookaMethod
            self.padhanadhamsaMethod = padhanadhamsaMethod
            self.sudasaAntardhasaOption = sudasaAntardhasaOption
            self.shoolaHouseIndex = shoolaHouseIndex
            self.shoolaAntardhasaSeedOption = shoolaAntardhasaSeedOption
            self.karakaIndex = karakaIndex
            self.karakaShowAsPair = karakaShowAsPair
            self.gender = gender
            self.varshaNarayana = varshaNarayana
            self.ashtakavargaUserDefinedFirst = ashtakavargaUserDefinedFirst
            self.ashtakavargaRoundingMode = ashtakavargaRoundingMode
            self.sandhyaUsePachakaVariation = sandhyaUsePachakaVariation
            self.raashiyankaProgressionMethod = raashiyankaProgressionMethod
            self.raashiyankaDurationMethod = raashiyankaDurationMethod
            self.raashiyankaSublevelSplit = raashiyankaSublevelSplit
            self.chathurvidhaMethod = chathurvidhaMethod
            self.sudarsanaChakra = sudarsanaChakra
        }

        public struct SudarsanaChakraOptions: Sendable, Equatable {
            public var antardhasaFromLordOfDasaSign: Bool
            public var dasaCycles: Int
            public var yearsFromDob: Int

            public init(
                antardhasaFromLordOfDasaSign: Bool = false,
                dasaCycles: Int = 9,
                yearsFromDob: Int = 1
            ) {
                self.antardhasaFromLordOfDasaSign = antardhasaFromLordOfDasaSign
                self.dasaCycles = dasaCycles
                self.yearsFromDob = yearsFromDob
            }
        }

 /// JHora `MAHA_DHASA_DEPTH` values. The raw value is sent directly as
 /// `dhasa_level_index`.
        public enum DasaDepth: Int, Sendable {
            case maha = 1
            case antara = 2
            case pratyantara = 3
            case sookshma = 4
            case prana = 5
            case deha = 6
        }

 /// Shared antardasa ordering modes used by nakshatra-style dasas. Names are
 /// descriptive Swift labels for JHora's numeric combo-box values.
        public enum AntardhasaOption: Int, Sendable {
            case sameForward = 1
            case sameBackward = 2
            case nextForward = 3
            case nextBackward = 4
            case previousForward = 5
            case previousBackward = 6
        }

 /// JHora star-position seed choices relative to the Moon.
        public enum StarPositionFromMoon: Int, Sendable {
            case birth = 1
            case kshema = 4
            case utpanna = 5
            case adhana = 8
        }

 /// Seeds accepted by JHora's `dhasa_starting_planet` option.
 ///
 /// Grahas map to numeric ids. Non-graha seeds map to the exact string codes
 /// accepted by JHora (`L`, `M`, `G`, `T`, `B`, `I`, `P`).
        public enum DasaStartingBody: Sendable, Equatable {
            case planet(GrahaId)
            case lagna
            case maandi
            case gulika
            case trisphuta
            case bhriguBindu
            case indu
            case pranapada

            public static let moon: Self = .planet(.moon)
        }

 /// JHora duration basis. Raw values are passed to `drik.dhasa_year_duration`.
        public enum DasaYearDurationType: Int, Sendable {
            case meanSiderealYear = 1
            case trueSiderealYear = 2
            case meanTropicalYear = 3
            case trueTropicalYear = 4
            case savanaYear = 5
            case meanLunarYear = 6
            case trueLunarYear = 7
            case gregorianYear = 8

            public static let jhoraDefault: Self = .trueSiderealYear
        }

 /// Savana-year resolution method. This is only meaningful when
 /// `DasaYearDurationType.savanaYear` or a JHora savana algorithm asks for it.
        public enum SavanaYearMethod: Int, Sendable {
            case retrospective360To0 = -1
            case midpoint = 0
            case jhoraProspective = 1
        }

 /// Aayu dasa subtype. `.none` preserves JHora's default composite behavior.
        public enum AayurType: Sendable {
            case pinda
            case nisarga
            case amsa
            case none
        }

 /// Ashtakavarga dasa method names are string enums in JHora, so Swift keeps
 /// the exact option constant payload.
        public enum AshtakavargaDasaMethod: String, Sendable {
            case bavPlanet = "BAV_PLANET"
            case savSign = "SAV_SIGN"
            case pindaPlanet = "PINDA_PLANET"
        }

 /// How JHora chooses the first Ashtakavarga dasa lord/sign.
        public enum AshtakavargaStartRule: String, Sendable {
            case maxStrength = "MAX_STRENGTH"
            case lagnaSign = "LAGNA_SIGN"
            case janmaRasi = "JANMA_RASI"
            case userDefinedSign = "USER_DEFINED_SIGN"
            case userDefinedPlanet = "USER_DEFINED_PLANET"
        }

 /// How JHora orders subsequent Ashtakavarga dasa entries.
        public enum AshtakavargaSequenceRule: String, Sendable {
            case strengthOrder = "STRENGTH_ORDER"
            case zodiacalOrder = "ZODIACAL_ORDER"
            case fixedSunSaturn = "FIXED_SUN_SATURN"
        }

 /// Returned-duration formatting mode for Ashtakavarga dasa rows.
        public enum AshtakavargaRoundingMode: String, Sendable {
            case decimals
            case floor
            case ceil
            case round
        }

 /// Rashmi dasa method selector.
        public enum RashmiType: Int, Sendable {
            case bphsHighestRay = 1
            case naturalOrder = 2
            case vimsottariOrder = 3
        }

 /// Tara dasa method selector.
        public enum TaraType: Int, Sendable {
            case sanjayRath = 1
            case parasara = 2
        }

 /// Chara dasa method selector. The default follows JHora/JHora's K.N. Rao
 /// setting.
        public enum CharaType: Int, Sendable {
            case pvnRao = 1
            case knRao = 2
            case irangattiMale1 = 3
            case irangattiMale2 = 4
            case mindSutra = 5
        }

 /// Drig dasa method selector.
        public enum DrigType: Int, Sendable {
            case pvrPaper = 1
            case pvrBook = 2
        }

 /// Kalachakra dasa method selector.
        public enum KalachakraType: Int, Sendable {
            case pvrBook = 1
            case sanjayRath = 2
            case raghavacharya = 3
        }

 /// Mandooka dasa method selector.
        public enum MandookaType: Int, Sendable {
            case sanjayRath = 1
            case knRao = 2
        }

 /// Padhanadhamsa dasa method selector.
        public enum PadhanadhamsaType: Int, Sendable {
            case irangattiRangacharya = 1
            case sanjayRath = 2
            case pvrJHora = 3
        }

 /// Raashiyanka seed/progression method.
        public enum RaashiyankaProgressionMethod: Int, Sendable {
            case taraChandShastri = 1
            case ganeshDuttPathak = 2
        }

 /// Raashiyanka duration method.
        public enum RaashiyankaDurationMethod: Int, Sendable {
            case knRao = 1
            case sanjayRath = 2
            case reference = 3
        }

 /// Raashiyanka child-period split mode.
        public enum RaashiyankaSublevelSplit: String, Sendable {
            case equal
            case proportional
        }

 /// Chathurvidha Utthara variant selector.
        public enum ChathurvidhaType: Int, Sendable {
            case lagna = 1
            case kendra = 2
            case trikona = 3
            case dasha = 4
        }
    }
}
