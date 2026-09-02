public enum VedicPlanetRelationship: String, Sendable {
    case friend
    case enemy
    case neutral

    public var displayName: String {
        switch self {
        case .friend: return "friendly"
        case .enemy: return "enemy"
        case .neutral: return "neutral"
        }
    }
}

/// Vedic-specific graha status helpers used by calculation and display.
///
/// These rules work at sign level; they are not
/// exact-degree strength calculations.
public struct VedicPlanetAttributes: Sendable {
    public let code: GrahaId
    public let sign: ZodiacSign.Name
    public let isRetrograde: Bool
    public let isExalted: Bool
    public let isDebilitated: Bool
    public let isInOwnHouse: Bool
    public let isInMoolaTrikona: Bool

    public init(_ graha: any Graha) {
        self.code = graha.code
        self.sign = Self.sign(of: graha)
        self.isRetrograde = graha.sidereal.retrograde()
        self.isExalted = Self.isExalted(graha.code, in: Self.sign(of: graha))
        self.isDebilitated = Self.isDebilitated(graha.code, in: Self.sign(of: graha))
        self.isInOwnHouse = Self.isInOwnHouse(graha.code, in: Self.sign(of: graha))
        self.isInMoolaTrikona = Self.moolaTrikonaSign(of: graha.code) == Self.sign(of: graha)
    }

    public var markers: [String] {
        var values: [String] = []
        if isRetrograde { values.append("r") }
        if isExalted { values.append("e") }
        if isDebilitated { values.append("d") }
        if isInOwnHouse { values.append("own") }
        if isInMoolaTrikona { values.append("mt") }
        return values
    }

    public var exaltationScore: Int {
        if isExalted { return 1 }
        if isDebilitated { return -1 }
        return 0
    }

    public static func markers(for graha: any Graha) -> [String] {
        VedicPlanetAttributes(graha).markers
    }

    public static func displayName(for graha: any Graha, display: DisplayContext) -> String {
        withMarkers(base: graha.name, markers: markers(for: graha))
    }

    /// Plain planet name without dignity/retrograde markers (for JHora compatibility).
    public static func plainName(for graha: any Graha) -> String {
        graha.name
    }

    public static func displayAbbr(for graha: any Graha, display: DisplayContext) -> String {
        let base = graha.abbr.isEmpty ? GrahaNames.displayed(code: graha.code, with: display).abbr : graha.abbr
        return withMarkers(base: base, markers: markers(for: graha))
    }

    public static func isExalted(_ graha: any Graha) -> Bool {
        isExalted(graha.code, in: sign(of: graha))
    }

    public static func isDebilitated(_ graha: any Graha) -> Bool {
        isDebilitated(graha.code, in: sign(of: graha))
    }

    public static func isInOwnHouse(_ graha: any Graha) -> Bool {
        isInOwnHouse(graha.code, in: sign(of: graha))
    }

    public static func isInMoolaTrikona(_ graha: any Graha) -> Bool {
        moolaTrikonaSign(of: graha.code) == sign(of: graha)
    }

    public static func signRelationship(of graha: any Graha) -> VedicPlanetRelationship? {
        signRelationship(of: graha.code, in: sign(of: graha))
    }

    public static func signRelationship(of graha: GrahaId, in sign: ZodiacSign.Name) -> VedicPlanetRelationship? {
        let signLord = VedicLookup.SimpleLordOfZodiacHouse(sign)
        guard signLord != graha else { return nil }
        return naturalRelationship(of: graha, to: signLord)
    }

    public static func isInFriendlySign(_ graha: any Graha) -> Bool {
        signRelationship(of: graha) == .friend
    }

    public static func isInEnemySign(_ graha: any Graha) -> Bool {
        signRelationship(of: graha) == .enemy
    }

    public static func isInNeutralSign(_ graha: any Graha) -> Bool {
        signRelationship(of: graha) == .neutral
    }

    public static func karakaLongitude(_ graha: any Graha) -> Double {
        let offset = graha.sidereal.longitude.value - graha.sidereal.longitude.toZodiacSignBase()
        if graha.code == .rahu || graha.code == .kethu {
            return 30.0 - offset
        }
        return offset
    }

    public static func sign(of graha: any Graha) -> ZodiacSign.Name {
        graha.sidereal.sign?.code ?? graha.sidereal.longitude.toZodiacSignCode()
    }

    public static func moolaTrikonaSign(of graha: GrahaId) -> ZodiacSign.Name {
        switch graha {
        case .sun: return .leo
        case .moon: return .taurus
        case .mars: return .aries
        case .mercury: return .virgo
        case .jupiter: return .sagittarius
        case .venus: return .libra
        case .saturn: return .aquarius
        case .rahu: return .virgo
        case .kethu: return .pisces
        default: return .Unknown
        }
    }

    public static func isExalted(_ graha: GrahaId, in sign: ZodiacSign.Name) -> Bool {
        switch graha {
        case .sun: return sign == .aries
        case .moon: return sign == .taurus
        case .mars: return sign == .capricorn
        case .mercury: return sign == .virgo
        case .jupiter: return sign == .cancer
        case .venus: return sign == .pisces
        case .saturn: return sign == .libra
        case .rahu: return sign == .gemini
        case .kethu: return sign == .sagittarius
        default: return false
        }
    }

    public static func isDebilitated(_ graha: GrahaId, in sign: ZodiacSign.Name) -> Bool {
        switch graha {
        case .sun: return sign == .libra
        case .moon: return sign == .scorpio
        case .mars: return sign == .cancer
        case .mercury: return sign == .pisces
        case .jupiter: return sign == .capricorn
        case .venus: return sign == .virgo
        case .saturn: return sign == .aries
        case .rahu: return sign == .sagittarius
        case .kethu: return sign == .gemini
        default: return false
        }
    }

    public static func isInOwnHouse(_ graha: GrahaId, in sign: ZodiacSign.Name) -> Bool {
        switch graha {
        case .sun: return sign == .leo
        case .moon: return sign == .cancer
        case .mars: return sign == .aries || sign == .scorpio
        case .mercury: return sign == .gemini || sign == .virgo
        case .jupiter: return sign == .sagittarius || sign == .pisces
        case .venus: return sign == .taurus || sign == .libra
        case .saturn: return sign == .capricorn || sign == .aquarius
        case .rahu: return sign == .aquarius
        case .kethu: return sign == .scorpio
        default: return false
        }
    }

    public static func naturalRelationship(of graha: GrahaId, to other: GrahaId) -> VedicPlanetRelationship? {
        guard graha != other else { return nil }
        switch graha {
        case .sun:
            if [.moon, .mars, .jupiter].contains(other) { return .friend }
            if [.venus, .saturn].contains(other) { return .enemy }
            if other == .mercury { return .neutral }
        case .moon:
            if [.sun, .mercury].contains(other) { return .friend }
            if [.mars, .jupiter, .venus, .saturn].contains(other) { return .neutral }
        case .mars:
            if [.sun, .moon, .jupiter].contains(other) { return .friend }
            if other == .mercury { return .enemy }
            if [.venus, .saturn].contains(other) { return .neutral }
        case .mercury:
            if [.sun, .venus].contains(other) { return .friend }
            if other == .moon { return .enemy }
            if [.mars, .jupiter, .saturn].contains(other) { return .neutral }
        case .jupiter:
            if [.sun, .moon, .mars].contains(other) { return .friend }
            if [.mercury, .venus].contains(other) { return .enemy }
            if other == .saturn { return .neutral }
        case .venus:
            if [.mercury, .saturn].contains(other) { return .friend }
            if [.sun, .moon].contains(other) { return .enemy }
            if [.mars, .jupiter].contains(other) { return .neutral }
        case .saturn:
            if [.mercury, .venus].contains(other) { return .friend }
            if [.sun, .moon, .mars].contains(other) { return .enemy }
            if other == .jupiter { return .neutral }
        default:
            return nil
        }
        return nil
    }

    private static func withMarkers(base: String, markers: [String]) -> String {
        guard !markers.isEmpty else { return base }
        return "\(base) (\(markers.joined(separator: ", ")))"
    }
}
