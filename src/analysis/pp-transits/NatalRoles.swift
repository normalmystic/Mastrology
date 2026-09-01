import Foundation

public struct NatalRoles: Sendable {
    public let chart: NatalDivisionalChart
    public let eventDomain: EventDomain?

    public init(chart: NatalDivisionalChart, eventDomain: EventDomain? = nil) {
        self.chart = chart
        self.eventDomain = eventDomain
    }

    public func labels(for body: GrahaId) -> [String] {
        var labels = chart.roleLabels(for: body)
        if isMaraka(body) {
            labels.append("maraka")
        }
        labels.append(contentsOf: dignityLabels(for: body))
        if let group = trikonaGroup(for: body) {
            labels.append("\(group.displayName) group")
        }
        if isRelevantToEvent(body) {
            labels.append("event-domain lord")
        }
        if eventDomain?.naturalKarakas.contains(body) == true {
            labels.append("\(eventDomain?.label ?? "event") karaka")
        }
        if isInTwelfthFromAtmakaraka(body) {
            labels.append("12th from atmakaraka")
        }
        if ownsTwelfthFromAtmakaraka(body) {
            labels.append("12th-from-AK lord")
        }
        labels.append(contentsOf: dispositorLabels(for: body))
        labels.append(contentsOf: emptyRelevantHouseAspectLabels(for: body))
        return Array(dictPreservingOrder: labels)
    }

    public func isMaraka(_ body: GrahaId) -> Bool {
        !Set(chart.housesOwned(by: body)).intersection([2, 7]).isEmpty
    }

    public func trikonaGroup(for body: GrahaId) -> TrikonaGroup? {
        let owned = Set(chart.housesOwned(by: body))
        return TrikonaGroup.allCases.first { !owned.intersection($0.houses).isEmpty }
    }

    public func isRelevantToEvent(_ body: GrahaId) -> Bool {
        guard let eventDomain else { return false }
        if eventDomain.naturalKarakas.contains(body) { return true }
        let owned = Set(chart.housesOwned(by: body))
        return !owned.intersection(eventDomain.relevantHouses).isEmpty
    }

    public func dignityLabels(for body: GrahaId) -> [String] {
        guard let position = chart.position(of: body),
              let sign = ZodiacSign.Name(rawValue: position.sign) else {
            return []
        }
        if VedicPlanetAttributes.isExalted(body, in: sign) { return ["exalted"] }
        if VedicPlanetAttributes.isDebilitated(body, in: sign) { return ["debilitated"] }
        if VedicPlanetAttributes.isInOwnHouse(body, in: sign) { return ["own sign"] }
        if VedicPlanetAttributes.moolaTrikonaSign(of: body) == sign { return ["moolatrikona"] }
        return []
    }

    public func isInTwelfthFromAtmakaraka(_ body: GrahaId) -> Bool {
        guard let ak = chart.atmakaraka,
              let akPosition = chart.position(of: ak),
              let bodyPosition = chart.position(of: body) else {
            return false
        }
        return bodyPosition.sign == DivisionalLongitude.normalizedSign(akPosition.sign + 11)
    }

    public func ownsTwelfthFromAtmakaraka(_ body: GrahaId) -> Bool {
        guard let ak = chart.atmakaraka,
              let akPosition = chart.position(of: ak) else {
            return false
        }
        let twelfthSign = DivisionalLongitude.normalizedSign(akPosition.sign + 11)
        return chart.lords(ofSign: twelfthSign).contains(body)
    }

    public func dispositors(of body: GrahaId) -> [GrahaId] {
        guard let position = chart.position(of: body) else { return [] }
        return chart.lords(ofSign: position.sign)
    }

    public func isDispositor(_ possibleDispositor: GrahaId, of body: GrahaId) -> Bool {
        dispositors(of: body).contains(possibleDispositor)
    }

    public func dispositorLabels(for body: GrahaId) -> [String] {
        VedicChart.standardBodies
            .filter { $0 != body && isDispositor(body, of: $0) }
            .map { "dispositor of \(NatalDivisionalChart.displayName($0))" }
    }

    public func emptyRelevantHouseAspectLabels(for body: GrahaId) -> [String] {
        guard let eventDomain,
              let position = chart.position(of: body) else {
            return []
        }
        let occupiedSigns = Set(chart.positions.values.map(\.sign))
        return eventDomain.relevantHouses.sorted().compactMap { house in
            let sign = chart.sign(ofHouse: house)
            guard !occupiedSigns.contains(sign),
                  ParashariAspect.aspectKind(fromSign: position.sign, toSign: sign) != nil else {
                return nil
            }
            return "aspects empty \(house.ordinal) house"
        }
    }

    public func rajaYogaPair(_ first: GrahaId, _ second: GrahaId) -> (kendraHouse: Int, trikonaHouse: Int)? {
        chart.rajaYogaLordPairs().first { pair in
            (pair.kendraLord == first && pair.trikonaLord == second)
                || (pair.kendraLord == second && pair.trikonaLord == first)
        }.map { ($0.kendraHouse, $0.trikonaHouse) }
    }

    public func description(for point: SensitivePoint) -> String {
        let roleText = point.roles.isEmpty ? "sensitive point" : point.roles.joined(separator: ", ")
        return "\(point.label) \(point.longitude.formattedPVR()) (\(roleText))"
    }
}

private extension Array where Element == String {
    init(dictPreservingOrder values: [String]) {
        var seen = Set<String>()
        self = values.filter { seen.insert($0).inserted }
    }
}

private extension Int {
    var ordinal: String {
        let suffix: String
        switch self {
        case 11, 12, 13:
            suffix = "th"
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
