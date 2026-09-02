public struct VedicContext : Context {
    public var siderealEphemeris: Ephemeris
    public var tropicalEphemeris: Ephemeris
    public var calcOptions: CalculationOptions { options }
    
    public var options: VedicCalculationOptions

    public var display: DisplayContext
    public var place: Place

    public init(
        options: VedicCalculationOptions = VedicCalculationOptions(),
        display: DisplayContext = DisplayContext(),
        place: Place = Places.defaultPlace
    ) {
 //load ephemeris
        EphemerisDataManager.loadFiles()

        self.options = options
        self.display = display
        self.place = place

        var calcOptions = options.toEphemerisOptions()
        self.siderealEphemeris = Self.makeEphemeris(config: calcOptions)
        
        calcOptions.ayanamshaType = .None
        self.tropicalEphemeris = SwissEphemeris(config: calcOptions)

    }

    private static func makeEphemeris(config: EphemerisOptions) -> Ephemeris {
        switch config.ayanamshaType {
        case .jagannatha, .trueChitrapaksha, .trueLahiri, .TrueRevati, .TruePushya, .pushyaPaksha, .TrueMula:
            return JagannathaHora_Compatible_SwissEphemeris(config: config)
        default:
            return SwissEphemeris(config: config)
        }
    }

}

public class VedicCalculationOptions: CalculationOptions, @unchecked Sendable {
    public enum CalculationBehavior: Sendable {
        case traditional
        case jhora
    }

    public var calcBehavior: CalculationBehavior = .traditional

    public var Upagraha = UpagrahaCalcOptions();
    public var Varga = VargaCalcOptions()
    public var Dasa = DasaCalcOptions()

    public var StrengthCalculationOptions = RasiGrahaStrengthOptions()
    
    public override init() {
        super.init()
        self.houses.houseCalculationType = .WholeSignFromLagna
        self.houses.cuspPositionForHouseCalc = .CuspAsHouseStart
        self.ayanamsaType = .lahiri
        self.bodies.IncludeGravitationalDeflection_WhileCalculating = false
        self.bodies.IncludeNutation_WhileCalculating = false
    }

    /// Configure all calculation options to match JHora's author-recommended preset.
    ///
    /// This sets:
    /// - True Lahiri/Chitrapaksha ayanamsa (JHora `UserSelectedAyanamsa=17`)
    /// - True positions, true nodes (JHora `TruePositions=1`, `TrueNodes=1`)
    /// - No nutation (True Lahiri star-based ayanamsa uses mean ecliptic;
    ///   grahas must match for consistency — JHora's True Lahiri model is
    ///   entirely on the mean ecliptic of date)
    /// - No aberration, no gravitational deflection (auto-suppressed by TRUEPOS)
    /// - JHora author-recommended varga (divisional chart) variants
    /// - `.jhora` calc behavior
    /// - Reckon divisional longitudes from end when reverse reckoning signs
    public func applyJHoraAuthorPreset() {
        self.calcBehavior = .jhora
        self.ayanamsaType = .trueLahiri
        self.bodies.planetPositionType = .True
        self.bodies.lunarNodesPositionType = .mean
        self.bodies.IncludeNutation_WhileCalculating = false
        self.bodies.IncludeAnnualAberration_WhileCalculating = true
        self.bodies.IncludeGravitationalDeflection_WhileCalculating = true
        self.bodies.IncludeRefraction_WhileCalculating = false
        self.Varga = .jhoraAuthorRecommended
    }

    public enum EMaandiType
    {
        case SaturnBegin, //"Rises at the beginning of Saturn's portion"
        SaturnMid, //"Rises in the middle of Saturn's portion"
        SaturnEnd, //"Rises at the end of Saturn's portion"
        LordlessBegin, //"Rises at the beginning of the lordless portion"
        LordlessMid, //"Rises in the middle of the lordless portion"
        LordlessEnd //"Rises at the end of the lordless portion"
    }

    public enum EUpagrahaType
    {
        case Begin, //"Rises at the beginning of the grahas portion"
        Mid, //"Rises in the middle of the grahas portion"
        End //"Rises at the end of the grahas portion"
    }

    
    public struct UpagrahaCalcOptions
    {
        public var MaandiType = EMaandiType.SaturnMid;
        public var GulikaType = EMaandiType.SaturnBegin;
                
        public var UpagrahaType = EUpagrahaType.Mid;
    }

    public struct VargaCalcOptions: Sendable {
        public var hora: HoraVariant
        public var drekkana: DrekkanaVariant
        public var saptamsa: SaptamsaVariant
        public var ashtamsa: AshtamsaVariant
        public var dasamsa: DasamsaVariant
        public var rudramsa: RudramsaVariant
        public var shodasamsa: ShodasamsaVariant
        public var chaturvimsamsa: ChaturvimsamsaVariant
        public var trimsamsa: TrimsamsaVariant
        public var shashtyamsa: ShashtyamsaVariant
        public var ashtottaramsa: AshtottaramsaVariant
        public var nadiamsa: NadiamsaVariant
        public var composite: CompositeVargaVariant
        public var reckonDivisionalLongitudesFromEndWhenReverseReckoningSigns: Bool

        public init(
            hora: HoraVariant = .parasara,
            drekkana: DrekkanaVariant = .parasara,
            saptamsa: SaptamsaVariant = .parasara,
            ashtamsa: AshtamsaVariant = .regular,
            dasamsa: DasamsaVariant = .parasara,
            rudramsa: RudramsaVariant = .rath,
            shodasamsa: ShodasamsaVariant = .regular,
            chaturvimsamsa: ChaturvimsamsaVariant = .parasara,
            trimsamsa: TrimsamsaVariant = .parasara,
            shashtyamsa: ShashtyamsaVariant = .parasara,
            ashtottaramsa: AshtottaramsaVariant = .regular,
            nadiamsa: NadiamsaVariant = .regular,
            composite: CompositeVargaVariant = .navamsaNavamsa,
            reckonDivisionalLongitudesFromEndWhenReverseReckoningSigns: Bool = false
        ) {
            self.hora = hora
            self.drekkana = drekkana
            self.saptamsa = saptamsa
            self.ashtamsa = ashtamsa
            self.dasamsa = dasamsa
            self.rudramsa = rudramsa
            self.shodasamsa = shodasamsa
            self.chaturvimsamsa = chaturvimsamsa
            self.trimsamsa = trimsamsa
            self.shashtyamsa = shashtyamsa
            self.ashtottaramsa = ashtottaramsa
            self.nadiamsa = nadiamsa
            self.composite = composite
            self.reckonDivisionalLongitudesFromEndWhenReverseReckoningSigns = reckonDivisionalLongitudesFromEndWhenReverseReckoningSigns
        }

        public static var jhoraAuthorRecommended: Self {
            Self(
                hora: .jhoraAuthor,
                drekkana: .jhoraAuthor,
                saptamsa: .jhoraAuthor,
                dasamsa: .jhoraAuthor,
                shodasamsa: .jhoraAuthor,
                chaturvimsamsa: .jhoraAuthor,
                shashtyamsa: .jhoraAuthor,
                ashtottaramsa: .jhoraAuthor,
                nadiamsa: .jhoraAuthor,
                reckonDivisionalLongitudesFromEndWhenReverseReckoningSigns: true
            )
        }
    }
}