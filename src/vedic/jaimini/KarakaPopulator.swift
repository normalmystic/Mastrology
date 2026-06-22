

public enum KarakaPopulator {
    private static let karakaAbbreviations = ["AK", "AmK", "BK", "MK", "PiK", "PuK", "JK", "DK"]
    private static let karakaCandidates: [GrahaId] = [
        .sun, .moon, .mars, .mercury, .jupiter, .venus, .saturn, .rahu,
    ]

    public static func populateKarakas(in horoscope: Horoscope) -> [PlanetExtraInfo] {
        let sorted = BodyKarakaComparer.sort(
            karakaCandidates.compactMap { horoscope.graha($0) }
        )

        var karakaIndices = [GrahaId: Int]()
        for (index, item) in sorted.enumerated() {
            karakaIndices[item.code] = index
        }

        return horoscope.grahas.compactMap { graha -> PlanetExtraInfo? in
            guard canBeKaraka(graha.code),
                  let index = karakaIndices[graha.code],
                  index < karakaAbbreviations.count
            else { return nil }
            return PlanetExtraInfo(id: graha.code, info: karakaAbbreviations[index])
        }
    }

    public static func canBeKaraka(_ graha: GrahaId) -> Bool {
        karakaCandidates.contains(graha)
    }
}

/// Karaka abbreviation or other per-graha display metadata.
public struct PlanetExtraInfo: Equatable, Sendable {
    public let id: GrahaId
    public let info: String

    public init(id: GrahaId, info: String) {
        self.id = id
        self.info = info
    }
}
