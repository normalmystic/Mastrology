import Foundation

public protocol Graha : CelestialBody, Sendable {
    var code: GrahaId {get}
}

public enum GrahaId: String, CaseIterable, Sendable {
    case sun, moon,
         mercury, venus, mars,
         jupiter, saturn,
         uranus, neptune, pluto,
         rahu, kethu,
         lagna,
         unknown

    /// Serial index (0…8) for the nine classical grahas (Sun…Ketu).
    /// Returns `nil` for Lagna, outer planets, and unknown.
    public var grahaIndex: Int? {
        switch self {
        case .sun: return 0
        case .moon: return 1
        case .mars: return 2
        case .mercury: return 3
        case .jupiter: return 4
        case .venus: return 5
        case .saturn: return 6
        case .rahu: return 7
        case .kethu: return 8
        default: return nil
        }
    }

    /// The graha for a given serial index (0…8), or `nil`.
    public static func graha(atIndex index: Int) -> GrahaId? {
        switch index {
        case 0: return .sun
        case 1: return .moon
        case 2: return .mars
        case 3: return .mercury
        case 4: return .jupiter
        case 5: return .venus
        case 6: return .saturn
        case 7: return .rahu
        case 8: return .kethu
        default: return nil
        }
    }

    /// True for Sun…Ketu (the nine classical grahas), excluding Lagna.
    public var isGrahaUpToKetu: Bool { grahaIndex != nil }

    /// True for Lagna or any of Sun…Ketu (all ten chart bodies).
    public var isLagnaOrGrahaUpToKetu: Bool { self == .lagna || isGrahaUpToKetu }

    /// True for Lagna or Sun…Saturn (excluding Rahu/Ketu).
    public var isLagnaOrSunToSaturn: Bool {
        self == .lagna || (0...6).contains(grahaIndex ?? -1)
    }

    /// Wire-format identity used by JHora-compatible dasa timelines:
    /// `"L"` for Lagna, `"0"`…`"8"` for Sun…Ketu, raw `rawValue` otherwise.
    public var wireValue: String {
        switch self {
        case .sun: return "0"
        case .moon: return "1"
        case .mars: return "2"
        case .mercury: return "3"
        case .jupiter: return "4"
        case .venus: return "5"
        case .saturn: return "6"
        case .rahu: return "7"
        case .kethu: return "8"
        case .lagna: return "L"
        default: return rawValue
        }
    }

    /// Parse a wire-format graha identity (`"0"`…`"8"`, `"L"`).
    public init?(wireValue value: String) {
        switch value {
        case "0": self = .sun
        case "1": self = .moon
        case "2": self = .mars
        case "3": self = .mercury
        case "4": self = .jupiter
        case "5": self = .venus
        case "6": self = .saturn
        case "7": self = .rahu
        case "8": self = .kethu
        case "L": self = .lagna
        default: return nil
        }
    }

    // MARK: - Canonical graha sets

    /// The seven visible classical grahas: Sun, Moon, Mars, Mercury, Jupiter, Venus, Saturn.
    public static let classicalSeven: [GrahaId] = [
        .sun, .moon, .mars, .mercury, .jupiter, .venus, .saturn
    ]

    /// The nine classical grahas (seven + Rahu + Ketu).
    public static let classicalNine: [GrahaId] = classicalSeven + [.rahu, .kethu]

    /// Sun and Moon only — the luminaries.
    public static let luminaries: [GrahaId] = [.sun, .moon]

    /// Sun…Rahu (eight grahas, used by some dasa lord cycles).
    public static let sunToRahu: [GrahaId] = classicalSeven + [.rahu]
}