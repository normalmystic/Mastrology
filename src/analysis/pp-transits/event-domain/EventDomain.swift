import Foundation

public struct EventType: RawRepresentable, Hashable, Sendable, ExpressibleByStringLiteral, CustomStringConvertible {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public init(stringLiteral value: StringLiteralType) {
        self.init(rawValue: value)
    }

    public var description: String { rawValue }

    public static let marriage = Self(rawValue: "marriage")
    public static let progeny = Self(rawValue: "progeny")
    public static let career = Self(rawValue: "career")
    public static let fame = Self(rawValue: "fame")
    public static let power = Self(rawValue: "power")
    public static let residence = Self(rawValue: "residence")
    public static let abroad = Self(rawValue: "abroad")
    public static let vehicles = Self(rawValue: "vehicles")
    public static let education = Self(rawValue: "education")
    public static let spiritual = Self(rawValue: "spiritual")
    public static let finance = Self(rawValue: "finance")
    public static let body = Self(rawValue: "body")
    public static let accident = Self(rawValue: "accident")
}

public enum TrikonaGroup: String, CaseIterable, Sendable {
    case dharma
    case artha
    case kamaLabha
    case sukhaMoksha

    public var houses: Set<Int> {
        switch self {
        case .dharma: return [1, 5, 9]
        case .artha: return [2, 6, 10]
        case .kamaLabha: return [3, 7, 11]
        case .sukhaMoksha: return [4, 8, 12]
        }
    }

    public var displayName: String {
        switch self {
        case .dharma: return "dharma"
        case .artha: return "artha"
        case .kamaLabha: return "kama/labha"
        case .sukhaMoksha: return "sukha/moksha"
        }
    }
}

public struct EventDomain: Sendable {
    public let type: EventType
    public let label: String
    public let primaryVargas: [DivisionalChart]
    public let naturalKarakas: [GrahaId]
    public let relevantHouses: Set<Int>
    public let emphasizedGroups: [TrikonaGroup]
    public let significanceTemplate: String

    public init(
        type: EventType,
        label: String,
        primaryVargas: [DivisionalChart],
        naturalKarakas: [GrahaId] = [],
        relevantHouses: Set<Int> = [],
        emphasizedGroups: [TrikonaGroup] = [],
        significanceTemplate: String
    ) {
        self.type = type
        self.label = label
        self.primaryVargas = primaryVargas
        self.naturalKarakas = naturalKarakas
        self.relevantHouses = relevantHouses
        self.emphasizedGroups = emphasizedGroups
        self.significanceTemplate = significanceTemplate
    }

    public func significance(contactedPoint: String, anchorDescription: String) -> String {
        significanceTemplate
            .replacingOccurrences(of: "{point}", with: contactedPoint)
            .replacingOccurrences(of: "{anchor}", with: anchorDescription)
            .replacingOccurrences(of: "{event}", with: label)
    }
}

public protocol EventDomainProvider: Sendable {
    var domains: [EventType: EventDomain] { get }
}

public struct EventDomainRegistry: Sendable {
    public static let `default` = EventDomainRegistry(providers: [DefaultEventDomains()])

    private let domainsByType: [EventType: EventDomain]

    public init(providers: [any EventDomainProvider] = [DefaultEventDomains()]) {
        var domains: [EventType: EventDomain] = [:]
        for provider in providers {
            domains.merge(provider.domains) { _, new in new }
        }
        self.domainsByType = domains
    }

    public func domain(for type: EventType) -> EventDomain? {
        domainsByType[type]
    }

    public func vargas(for type: EventType) -> [DivisionalChart] {
        domain(for: type)?.primaryVargas ?? [.rasi]
    }

    public func significance(for type: EventType, contactedPoint: String, anchorDescription: String) -> String {
        domain(for: type)?.significance(contactedPoint: contactedPoint, anchorDescription: anchorDescription)
            ?? "\(anchorDescription) contacts \(contactedPoint), which may be relevant for \(type.rawValue)."
    }
}

public struct DefaultEventDomains: EventDomainProvider {
    public init() {}

    public var domains: [EventType: EventDomain] {
        [
            .marriage: EventDomain(
                type: .marriage,
                label: "marriage",
                primaryVargas: [.navamsa],
                naturalKarakas: [.venus],
                relevantHouses: [7, 9],
                emphasizedGroups: [.kamaLabha, .dharma],
                significanceTemplate: "{anchor} activates {point}, a marriage-sensitive point in the navamsa."
            ),
            .progeny: EventDomain(
                type: .progeny,
                label: "childbirth",
                primaryVargas: [.saptamsa],
                naturalKarakas: [.jupiter],
                relevantHouses: [5, 9],
                emphasizedGroups: [.dharma],
                significanceTemplate: "{anchor} activates {point}, tying the contact to progeny in the saptamsa."
            ),
            .career: EventDomain(
                type: .career,
                label: "career",
                primaryVargas: [.dasamsaJHora],
                naturalKarakas: [.sun, .saturn],
                relevantHouses: [1, 5, 9, 10],
                emphasizedGroups: [.dharma, .artha],
                significanceTemplate: "{anchor} activates {point}, making the dasamsa signature relevant for career."
            ),
            .fame: EventDomain(
                type: .fame,
                label: "fame",
                primaryVargas: [.dasamsaJHora],
                naturalKarakas: [.sun, .jupiter],
                relevantHouses: [1, 5, 9, 10],
                emphasizedGroups: [.dharma, .artha],
                significanceTemplate: "{anchor} activates {point}, linking the contact to name, visibility, and achievement."
            ),
            .power: EventDomain(
                type: .power,
                label: "power",
                primaryVargas: [.dasamsaJHora],
                naturalKarakas: [.sun, .saturn],
                relevantHouses: [1, 5, 9, 10],
                emphasizedGroups: [.dharma, .artha],
                significanceTemplate: "{anchor} activates {point}, a power and authority signature in the dasamsa."
            ),
            .residence: EventDomain(
                type: .residence,
                label: "residence",
                primaryVargas: [.chaturthamsa],
                naturalKarakas: [.moon, .venus],
                relevantHouses: [4, 9, 12],
                emphasizedGroups: [.sukhaMoksha],
                significanceTemplate: "{anchor} activates {point}, connecting the transit to home and residence matters."
            ),
            .abroad: EventDomain(
                type: .abroad,
                label: "going abroad",
                primaryVargas: [.chaturthamsa],
                naturalKarakas: [.rahu],
                relevantHouses: [4, 9, 12],
                emphasizedGroups: [.dharma, .sukhaMoksha],
                significanceTemplate: "{anchor} activates {point}, a relocation/foreign-travel signature in the D-4."
            ),
            .vehicles: EventDomain(
                type: .vehicles,
                label: "vehicles",
                primaryVargas: [.shodasamsa],
                naturalKarakas: [.venus],
                relevantHouses: [4, 6, 8],
                emphasizedGroups: [.sukhaMoksha, .artha],
                significanceTemplate: "{anchor} activates {point}, relevant to vehicles in the shodasamsa."
            ),
            .accident: EventDomain(
                type: .accident,
                label: "accident",
                primaryVargas: [.shodasamsa, .rasi],
                naturalKarakas: [.mars, .saturn],
                relevantHouses: [6, 8, 12],
                emphasizedGroups: [.artha, .sukhaMoksha],
                significanceTemplate: "{anchor} activates {point}, a stress signature involving injury or vehicle risk."
            ),
            .education: EventDomain(
                type: .education,
                label: "education",
                primaryVargas: [.chaturvimsamsa],
                naturalKarakas: [.jupiter, .mercury],
                relevantHouses: [4, 5, 9],
                emphasizedGroups: [.dharma, .sukhaMoksha],
                significanceTemplate: "{anchor} activates {point}, connecting the contact to education and distinction."
            ),
            .spiritual: EventDomain(
                type: .spiritual,
                label: "spiritual experience",
                primaryVargas: [.vimsamsa],
                naturalKarakas: [.jupiter, .kethu],
                relevantHouses: [5, 8, 9, 12],
                emphasizedGroups: [.dharma, .sukhaMoksha],
                significanceTemplate: "{anchor} activates {point}, a moksha-oriented signature in the vimsamsa."
            ),
            .finance: EventDomain(
                type: .finance,
                label: "finance",
                primaryVargas: [.horaParivrittiDwaya],
                naturalKarakas: [.jupiter, .venus],
                relevantHouses: [2, 3, 7, 9, 11],
                emphasizedGroups: [.artha, .kamaLabha],
                significanceTemplate: "{anchor} activates {point}, linking the contact to financial gain."
            ),
            .body: EventDomain(
                type: .body,
                label: "body",
                primaryVargas: [.rasi],
                naturalKarakas: [.sun, .moon],
                relevantHouses: [1, 6, 8],
                emphasizedGroups: [.dharma, .artha, .sukhaMoksha],
                significanceTemplate: "{anchor} activates {point}, making the signature bodily or health-related."
            )
        ]
    }
}
