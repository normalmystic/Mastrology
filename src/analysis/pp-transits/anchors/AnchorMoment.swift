import Foundation

public enum AnchorKind: String, Sendable {
    case stationary
    case conjunction
    case trine120
    case opposition180
    case trine240
    case solarEclipse
    case lunarEclipse

    public var displayName: String {
        switch self {
        case .stationary: return "stationary transit"
        case .conjunction: return "exact conjunction"
        case .trine120: return "exact 120 degree trine"
        case .opposition180: return "exact seventh / opposition"
        case .trine240: return "exact 240 degree trine"
        case .solarEclipse: return "solar eclipse"
        case .lunarEclipse: return "lunar eclipse"
        }
    }

    public var targetSeparation: Degree? {
        switch self {
        case .conjunction: return Degree(0)
        case .trine120: return Degree(120)
        case .opposition180: return Degree(180)
        case .trine240: return Degree(240)
        default: return nil
        }
    }
}

public struct AnchorMoment: Identifiable, Sendable {
    public let id: String
    public let kind: AnchorKind
    public let bodies: [GrahaId]
    public let foundUT: Double
    public let foundMoment: Moment
    public let rasiLongitudes: [GrahaId: Degree]
    public let divisionalLongitudes: [String: [GrahaId: Degree]]
    public let note: String?

    public init(
        kind: AnchorKind,
        bodies: [GrahaId],
        foundUT: Double,
        foundMoment: Moment,
        rasiLongitudes: [GrahaId: Degree] = [:],
        divisionalLongitudes: [String: [GrahaId: Degree]] = [:],
        note: String? = nil
    ) {
        self.kind = kind
        self.bodies = bodies
        self.foundUT = foundUT
        self.foundMoment = foundMoment
        self.rasiLongitudes = rasiLongitudes
        self.divisionalLongitudes = divisionalLongitudes
        self.note = note
        self.id = "\(kind.rawValue)-\(bodies.map(\.rawValue).joined(separator: "-"))-\(foundUT)"
    }

    public var description: String {
        let bodyText = bodies.map(NatalDivisionalChart.displayName).joined(separator: "-")
        return "\(bodyText) \(kind.displayName)"
    }
}
