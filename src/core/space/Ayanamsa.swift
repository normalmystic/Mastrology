import Foundation

public struct Ayanamsa {
    public let value: Double
    public let type: AyanamshaType

    public init(value: Double, type: AyanamshaType) {
        self.value = value
        self.type = type
    }

    public init(at moment: Moment, ephemeris: Ephemeris, type: AyanamshaType) {
        self.value = ephemeris.ayanamsa(at: moment)
        self.type = type
    }

    public func formatted() -> String {
        let deg = Degree(value)
        let fractionalSeconds = Double(deg.seconds) + Double(deg.hundrethSec) / 100.0
        return String(format: "%d-%02d-%05.2f", deg.degree, deg.minutes, fractionalSeconds)
    }
}

public enum AyanamshaType: Sendable, Equatable, Hashable {
    case lahiri, krishnamurti, krishnamurti_new,
    suryaSiddhanta, suryaSiddhantaMeansun, SsRevati, SsCitra,
    chitrapaksha, trueChitrapaksha, trueLahiri, pushyaPaksha, rohiniPaksha,
    Aryabhata, AryabhataMsun, Aryabhata522,
    TrueRevati, TruePushya,  TrueMula,
    Raman, Ushashashi, Yukteshwar,
    FaganBradley, ValensMoon,
    devadatta, // JHora Deva-datta ayanamsa (epoch 313 AD, ephemeris-based precession)
    jagannatha, // JHora specific ayanamsa
    None,
    deluce, djwhalKhul, jnBhasin,
    babylonianKugler1, babylonianKugler2, babylonianKugler3,
    babylonianHuber, babylonianEtaPiscium, aldebaran15Taurus,
    hipparchos, sassanian, galacticCenterZeroSagittarius,
    j2000, j1900, b1950,
    galacticCenterGilBrand, galacticEquatorIAU1958, galacticEquator,
    galacticEquatorMula, galacticAlignmentMardyks, galacticCenterMulaWilhelm,
    babylonianBritton, trueSheoran, galacticCenterCochrane,
    galacticEquatorFiorenza, lahiri1940, lahiriVP285, lahiriICRC
    /// JHora "Fixed-star based custom ayanamsa": fixes a named SE fixed star
    /// at a chosen sidereal longitude. The ayanamsa is:
    ///   tropical_star_longitude - siderealLongitude
    case customStar(name: String, siderealLongitude: Double)
}

public struct AyanamsaMode: Sendable {
    public let type: AyanamshaType
    public let key: String
    public let displayName: String
    public let pyJHoraKey: String?

    public init(type: AyanamshaType, key: String, displayName: String, pyJHoraKey: String? = nil) {
        self.type = type
        self.key = key
        self.displayName = displayName
        self.pyJHoraKey = pyJHoraKey
    }
}

public extension AyanamshaType {
    static let supportedModes: [AyanamsaMode] = [
        AyanamsaMode(type: .FaganBradley, key: "faganBradley", displayName: "Fagan/Bradley", pyJHoraKey: "FAGAN"),
        AyanamsaMode(type: .lahiri, key: "lahiri", displayName: "Lahiri", pyJHoraKey: "LAHIRI"),
        AyanamsaMode(type: .deluce, key: "deluce", displayName: "De Luce"),
        AyanamsaMode(type: .Raman, key: "raman", displayName: "Raman", pyJHoraKey: "RAMAN"),
        AyanamsaMode(type: .devadatta, key: "devadatta", displayName: "Deva-datta", pyJHoraKey: "DEVADATTA"),
        AyanamsaMode(type: .Ushashashi, key: "ushashashi", displayName: "Usha/Shashi", pyJHoraKey: "USHASHASHI"),
        AyanamsaMode(type: .krishnamurti, key: "krishnamurti", displayName: "Krishnamurti", pyJHoraKey: "KP"),
        AyanamsaMode(type: .djwhalKhul, key: "djwhalKhul", displayName: "Djwhal Khul"),
        AyanamsaMode(type: .Yukteshwar, key: "yukteshwar", displayName: "Yukteshwar", pyJHoraKey: "YUKTESHWAR"),
        AyanamsaMode(type: .jnBhasin, key: "jnBhasin", displayName: "J.N. Bhasin"),
        AyanamsaMode(type: .babylonianKugler1, key: "babylonianKugler1", displayName: "Babylonian/Kugler 1"),
        AyanamsaMode(type: .babylonianKugler2, key: "babylonianKugler2", displayName: "Babylonian/Kugler 2"),
        AyanamsaMode(type: .babylonianKugler3, key: "babylonianKugler3", displayName: "Babylonian/Kugler 3"),
        AyanamsaMode(type: .babylonianHuber, key: "babylonianHuber", displayName: "Babylonian/Huber"),
        AyanamsaMode(type: .babylonianEtaPiscium, key: "babylonianEtaPiscium", displayName: "Babylonian/Eta Piscium"),
        AyanamsaMode(type: .aldebaran15Taurus, key: "aldebaran15Taurus", displayName: "Aldebaran 15 Taurus"),
        AyanamsaMode(type: .hipparchos, key: "hipparchos", displayName: "Hipparchos"),
        AyanamsaMode(type: .sassanian, key: "sassanian", displayName: "Sassanian"),
        AyanamsaMode(type: .galacticCenterZeroSagittarius, key: "galacticCenterZeroSagittarius", displayName: "Galactic Center 0 Sagittarius"),
        AyanamsaMode(type: .j2000, key: "j2000", displayName: "J2000"),
        AyanamsaMode(type: .j1900, key: "j1900", displayName: "J1900"),
        AyanamsaMode(type: .b1950, key: "b1950", displayName: "B1950"),
        AyanamsaMode(type: .suryaSiddhanta, key: "suryaSiddhanta", displayName: "Surya Siddhanta", pyJHoraKey: "SURYASIDDHANTA"),
        AyanamsaMode(type: .suryaSiddhantaMeansun, key: "suryaSiddhantaMeanSun", displayName: "Surya Siddhanta, Mean Sun", pyJHoraKey: "SURYASIDDHANTA_MSUN"),
        AyanamsaMode(type: .Aryabhata, key: "aryabhata", displayName: "Aryabhata", pyJHoraKey: "ARYABHATA"),
        AyanamsaMode(type: .AryabhataMsun, key: "aryabhataMeanSun", displayName: "Aryabhata, Mean Sun", pyJHoraKey: "ARYABHATA_MSUN"),
        AyanamsaMode(type: .SsRevati, key: "ssRevati", displayName: "SS Revati", pyJHoraKey: "SS_REVATI"),
        AyanamsaMode(type: .SsCitra, key: "ssCitra", displayName: "SS Citra", pyJHoraKey: "SS_CITRA"),
        AyanamsaMode(type: .chitrapaksha, key: "chitrapaksha", displayName: "Chitrapaksha", pyJHoraKey: "SS_CITRA"),
        AyanamsaMode(type: .trueChitrapaksha, key: "trueChitrapaksha", displayName: "True Chitrapaksha", pyJHoraKey: "TRUE_CITRA"),
        AyanamsaMode(type: .trueLahiri, key: "trueLahiri", displayName: "True Lahiri", pyJHoraKey: "TRUE_LAHIRI"),
        AyanamsaMode(type: .TrueRevati, key: "trueRevati", displayName: "True Revati", pyJHoraKey: "TRUE_REVATI"),
        AyanamsaMode(type: .TruePushya, key: "truePushya", displayName: "True Pushya", pyJHoraKey: "TRUE_PUSHYA"),
        AyanamsaMode(type: .pushyaPaksha, key: "pushyaPaksha", displayName: "Pushya Paksha", pyJHoraKey: "TRUE_PUSHYA"),
        AyanamsaMode(type: .rohiniPaksha, key: "rohiniPaksha", displayName: "Rohini Paksha"),
        AyanamsaMode(type: .galacticCenterGilBrand, key: "galacticCenterGilBrand", displayName: "Galactic Center Gil Brand"),
        AyanamsaMode(type: .galacticEquatorIAU1958, key: "galacticEquatorIAU1958", displayName: "Galactic Equator IAU 1958"),
        AyanamsaMode(type: .galacticEquator, key: "galacticEquator", displayName: "Galactic Equator"),
        AyanamsaMode(type: .galacticEquatorMula, key: "galacticEquatorMula", displayName: "Galactic Equator Mula"),
        AyanamsaMode(type: .galacticAlignmentMardyks, key: "galacticAlignmentMardyks", displayName: "Galactic Alignment Mardyks"),
        AyanamsaMode(type: .TrueMula, key: "trueMula", displayName: "True Mula", pyJHoraKey: "TRUE_MULA"),
        AyanamsaMode(type: .galacticCenterMulaWilhelm, key: "galacticCenterMulaWilhelm", displayName: "Galactic Center Mula Wilhelm"),
        AyanamsaMode(type: .Aryabhata522, key: "aryabhata522", displayName: "Aryabhata 522"),
        AyanamsaMode(type: .babylonianBritton, key: "babylonianBritton", displayName: "Babylonian/Britton"),
        AyanamsaMode(type: .trueSheoran, key: "trueSheoran", displayName: "True Sheoran"),
        AyanamsaMode(type: .galacticCenterCochrane, key: "galacticCenterCochrane", displayName: "Galactic Center Cochrane"),
        AyanamsaMode(type: .galacticEquatorFiorenza, key: "galacticEquatorFiorenza", displayName: "Galactic Equator Fiorenza"),
        AyanamsaMode(type: .ValensMoon, key: "valensMoon", displayName: "Valens Moon"),
        AyanamsaMode(type: .lahiri1940, key: "lahiri1940", displayName: "Lahiri 1940"),
        AyanamsaMode(type: .lahiriVP285, key: "lahiriVP285", displayName: "Lahiri VP285"),
        AyanamsaMode(type: .krishnamurti_new, key: "krishnamurtiSenthilathiban", displayName: "Krishnamurti-Senthilathiban", pyJHoraKey: "KP-SENTHIL"),
        AyanamsaMode(type: .lahiriICRC, key: "lahiriICRC", displayName: "Lahiri ICRC"),
        AyanamsaMode(type: .jagannatha, key: "jagannatha", displayName: "Jagannatha"),
        AyanamsaMode(type: .None, key: "none", displayName: "None"),
    ]

    static func fromJHoraKey(_ key: String) -> AyanamshaType? {
        let normalized = key.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        return supportedModes.first { mode in
            mode.pyJHoraKey == normalized || mode.key.uppercased() == normalized
        }?.type
    }

    var modeInfo: AyanamsaMode? {
        Self.supportedModes.first { $0.type == self }
    }
}
