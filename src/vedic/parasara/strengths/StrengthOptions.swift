
public enum ERasiStrength: Int, CaseIterable, Sendable {
    case first
    case conjunction
    case exaltation
    case longitude
    case atmaKaraka
    case lordIsAtmaKaraka
    case rasisNature
    case aspectsRasi
    case aspectsGraha
    case lordInDifferentOddity
    case lordsLongitude
    case narayanaDasaLength
    case moolaTrikona
    case ownHouse
    case kendraConjunction
    case lordsNature
    case karakaKendradiGrahaDasaLength
    case vimsottariDasaLength
}

public enum EGrahaStrength: Int, CaseIterable, Sendable {
    case first
    case conjunction
    case exaltation
    case longitude
    case atmaKaraka
    case rasisNature
    case aspectsRasi
    case aspectsGraha
    case narayanaDasaLength
    case moolaTrikona
    case ownHouse
    case notInOwnHouse
    case lordInOwnHouse
    case kendraConjunction
    case lordsNature
    case lordInDifferentOddity
    case karakaKendradiGrahaDasaLength
    case vimsottariDasaLength
}

public typealias GrahaStrengthList = [EGrahaStrength]
public typealias RasiStrengthList = [ERasiStrength]
public typealias RasiStrengthRule = ERasiStrength

public struct RasiGrahaStrengthOptions: Sendable {
    public var colord: GrahaStrengthList
    public var naisargikaDasaGraha: GrahaStrengthList
    public var karakaKendradiGrahaDasaGraha: GrahaStrengthList
    public var karakaKendradiGrahaDasaColord: GrahaStrengthList
    public var navamsaDasaRasi: RasiStrengthList
    public var moolaDasaRasi: RasiStrengthList
    public var narayanaDasaRasi: RasiStrengthList
    public var naisargikaDasaRasi: RasiStrengthList
    public var karakaKendradiGrahaDasaRasi: RasiStrengthList

    public init() {
        colord = Self.defaultColord
        naisargikaDasaGraha = Self.defaultNaisargikaDasaGraha
        karakaKendradiGrahaDasaGraha = Self.defaultKarakaKendradiGrahaDasaGraha
        karakaKendradiGrahaDasaColord = Self.defaultKarakaKendradiGrahaDasaColord
        navamsaDasaRasi = Self.defaultNavamsaDasaRasi
        moolaDasaRasi = Self.defaultMoolaDasaRasi
        narayanaDasaRasi = Self.defaultNarayanaDasaRasi
        naisargikaDasaRasi = Self.defaultNaisargikaDasaRasi
        karakaKendradiGrahaDasaRasi = Self.defaultKarakaKendradiGrahaDasaRasi
    }

    public init(
        colord: GrahaStrengthList,
        naisargikaDasaGraha: GrahaStrengthList,
        karakaKendradiGrahaDasaGraha: GrahaStrengthList,
        karakaKendradiGrahaDasaColord: GrahaStrengthList,
        navamsaDasaRasi: RasiStrengthList,
        moolaDasaRasi: RasiStrengthList,
        narayanaDasaRasi: RasiStrengthList,
        naisargikaDasaRasi: RasiStrengthList,
        karakaKendradiGrahaDasaRasi: RasiStrengthList
    ) {
        self.colord = colord
        self.naisargikaDasaGraha = naisargikaDasaGraha
        self.karakaKendradiGrahaDasaGraha = karakaKendradiGrahaDasaGraha
        self.karakaKendradiGrahaDasaColord = karakaKendradiGrahaDasaColord
        self.navamsaDasaRasi = navamsaDasaRasi
        self.moolaDasaRasi = moolaDasaRasi
        self.narayanaDasaRasi = narayanaDasaRasi
        self.naisargikaDasaRasi = naisargikaDasaRasi
        self.karakaKendradiGrahaDasaRasi = karakaKendradiGrahaDasaRasi
    }

    private static let defaultColord: GrahaStrengthList = [
        .notInOwnHouse, .aspectsRasi, .exaltation, .rasisNature, .narayanaDasaLength, .longitude
    ]

    private static let defaultNaisargikaDasaGraha: GrahaStrengthList = [
        .exaltation, .lordInOwnHouse, .moolaTrikona, .longitude
    ]

    private static let defaultKarakaKendradiGrahaDasaGraha: GrahaStrengthList = [
        .exaltation, .moolaTrikona, .ownHouse, .longitude
    ]

    private static let defaultKarakaKendradiGrahaDasaRasi: RasiStrengthList = [
        .conjunction, .aspectsRasi, .exaltation, .moolaTrikona, .ownHouse, .lordsNature,
        .atmaKaraka, .longitude, .lordInDifferentOddity, .karakaKendradiGrahaDasaLength
    ]

    private static let defaultKarakaKendradiGrahaDasaColord: GrahaStrengthList = [
        .notInOwnHouse, .conjunction, .aspectsRasi, .exaltation, .moolaTrikona, .ownHouse,
        .lordsNature, .atmaKaraka, .longitude, .lordInDifferentOddity, .karakaKendradiGrahaDasaLength
    ]

    private static let defaultNavamsaDasaRasi: RasiStrengthList = [
        .aspectsRasi, .conjunction, .exaltation, .lordInDifferentOddity, .rasisNature, .lordsLongitude
    ]

    private static let defaultMoolaDasaRasi: RasiStrengthList = [
        .conjunction, .exaltation, .moolaTrikona, .ownHouse, .rasisNature, .lordsLongitude
    ]

    private static let defaultNarayanaDasaRasi: RasiStrengthList = [
        .conjunction, .aspectsRasi, .exaltation, .lordInDifferentOddity, .rasisNature, .lordsLongitude
    ]

    private static let defaultNaisargikaDasaRasi: RasiStrengthList = [
        .conjunction, .aspectsRasi, .exaltation, .rasisNature, .lordIsAtmaKaraka,
        .lordInDifferentOddity, .longitude
    ]
}
