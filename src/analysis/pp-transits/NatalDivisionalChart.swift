import Foundation

public enum SensitivePointKind: String, Sendable {
    case graha
    case lagna
    case arudha
    case house
}

public struct SensitivePoint: Identifiable, Sendable {
    public let id: String
    public let kind: SensitivePointKind
    public let label: String
    public let body: GrahaId?
    public let longitude: DivisionalLongitude
    public let roles: [String]

    public init(
        id: String,
        kind: SensitivePointKind,
        label: String,
        body: GrahaId?,
        longitude: DivisionalLongitude,
        roles: [String] = []
    ) {
        self.id = id
        self.kind = kind
        self.label = label
        self.body = body
        self.longitude = longitude
        self.roles = roles
    }
}

public struct NatalDivisionalChart: Sendable {
    public let horoscope: Horoscope
    public let chart: DivisionalChart
    public let positions: [GrahaId: DivisionalLongitude]
    public let lagnaSign: Int
    public let atmakaraka: GrahaId?
    public let arudhaPoints: [String: DivisionalLongitude]

    public init(
        horoscope: Horoscope,
        chart: DivisionalChart,
        arudhaPoints: [String: DivisionalLongitude] = [:],
        reckonDivisionalLongitudesFromEndWhenReverseReckoningSigns: Bool? = nil
    ) {
        self.horoscope = horoscope
        self.chart = chart

        let vedic = VedicChart(horoscope)
        let reverseReckoning = reckonDivisionalLongitudesFromEndWhenReverseReckoningSigns
            ?? (horoscope.ctx.calcOptions as? VedicCalculationOptions)?
                .Varga
                .reckonDivisionalLongitudesFromEndWhenReverseReckoningSigns
            ?? false
        var projected: [GrahaId: DivisionalLongitude] = [:]
        for body in VedicChart.standardBodies {
            if let longitude = vedic.longitude(of: body) {
                projected[body] = DivisionalLongitude(
                    source: longitude,
                    chart: chart,
                    reckonDivisionalLongitudesFromEndWhenReverseReckoningSigns: reverseReckoning
                )
            }
        }
        self.positions = projected
        self.lagnaSign = projected[.lagna]?.sign ?? 1
        self.atmakaraka = KarakaPopulator.populateKarakas(in: horoscope).first { $0.info == "AK" }?.id
        self.arudhaPoints = arudhaPoints
    }

    public func position(of body: GrahaId) -> DivisionalLongitude? {
        positions[body]
    }

    public func house(ofSign sign: Int) -> Int {
        ParashariAspect.inclusiveSignDistance(from: lagnaSign, to: sign)
    }

    public func sign(ofHouse house: Int) -> Int {
        DivisionalLongitude.normalizedSign(lagnaSign + house - 1)
    }

    public func lords(ofSign sign: Int) -> [GrahaId] {
        var result = [Self.simpleLord(ofSign: sign)]
        if DivisionalLongitude.normalizedSign(sign) == 8 { result.append(.kethu) }
        if DivisionalLongitude.normalizedSign(sign) == 11 { result.append(.rahu) }
        return result
    }

    public func lords(ofHouse house: Int) -> [GrahaId] {
        lords(ofSign: sign(ofHouse: house))
    }

    public func housesOwned(by body: GrahaId) -> [Int] {
        (1...12).filter { lords(ofHouse: $0).contains(body) }
    }

    public func yogakarakas() -> [GrahaId] {
        let kendras: Set<Int> = [1, 4, 7, 10]
        let trikonas: Set<Int> = [1, 5, 9]
        return VedicChart.standardBodies.filter { body in
            let houses = Set(housesOwned(by: body))
            return !houses.intersection(kendras).isEmpty && !houses.intersection(trikonas).isEmpty
        }
    }

    public func rajaYogaLordPairs() -> [(kendraLord: GrahaId, trikonaLord: GrahaId, kendraHouse: Int, trikonaHouse: Int)] {
        let kendras = [1, 4, 7, 10]
        let trikonas = [1, 5, 9]
        var pairs: [(GrahaId, GrahaId, Int, Int)] = []
        for kendra in kendras {
            for trikona in trikonas {
                for kendraLord in lords(ofHouse: kendra) {
                    for trikonaLord in lords(ofHouse: trikona) where kendraLord != .unknown && trikonaLord != .unknown {
                        pairs.append((kendraLord, trikonaLord, kendra, trikona))
                    }
                }
            }
        }
        return pairs
    }

    public func sensitivePoints() -> [SensitivePoint] {
        var points: [SensitivePoint] = []

        for body in VedicChart.standardBodies {
            guard let longitude = positions[body] else { continue }
            if body == .lagna {
                points.append(SensitivePoint(
                    id: "lagna",
                    kind: .lagna,
                    label: "Lagna",
                    body: .lagna,
                    longitude: longitude,
                    roles: ["lagna"]
                ))
            } else {
                points.append(SensitivePoint(
                    id: body.rawValue,
                    kind: .graha,
                    label: Self.displayName(body),
                    body: body,
                    longitude: longitude,
                    roles: roleLabels(for: body)
                ))
            }
        }

        for (label, longitude) in arudhaPoints.sorted(by: { $0.key < $1.key }) {
            points.append(SensitivePoint(
                id: label,
                kind: .arudha,
                label: label,
                body: nil,
                longitude: longitude,
                roles: ["arudha pada"]
            ))
        }

        return points
    }

    public func roleLabels(for body: GrahaId) -> [String] {
        var roles: [String] = []
        let owned = housesOwned(by: body)
        roles += owned.map { "\($0.ordinal) lord" }
        if body == atmakaraka { roles.append("atmakaraka") }
        if yogakarakas().contains(body) { roles.append("yogakaraka") }
        if Set(owned).intersection([2, 7]).isEmpty == false { roles.append("maraka") }
        return roles
    }

    public static func displayName(_ body: GrahaId) -> String {
        switch body {
        case .sun: return "Sun"
        case .moon: return "Moon"
        case .mars: return "Mars"
        case .mercury: return "Mercury"
        case .jupiter: return "Jupiter"
        case .venus: return "Venus"
        case .saturn: return "Saturn"
        case .rahu: return "Rahu"
        case .kethu: return "Ketu"
        case .lagna: return "Lagna"
        default: return body.rawValue.capitalized
        }
    }

    private static func simpleLord(ofSign sign: Int) -> GrahaId {
        let code = ZodiacSign.Name(rawValue: DivisionalLongitude.normalizedSign(sign)) ?? .Unknown
        return VedicLookup.SimpleLordOfZodiacHouse(code)
    }
}

private extension Int {
    var ordinal: String {
        let suffix: String
        switch self {
        case 11, 12, 13: suffix = "th"
        default:
            switch self % 10 {
            case 1: suffix = "st"
            case 2: suffix = "nd"
            case 3: suffix = "rd"
            default: suffix = "th"
            }
        }
        return "\(self)\(suffix)"
    }
}
