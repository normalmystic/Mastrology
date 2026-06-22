
/// One graha's KP significations derived from house significator rows.
public struct KPSinglePlanetSignification: Sendable {
    public let grahaId: GrahaId
    public let graha: any CelestialBody
    public let longitude: Degree
    public let sign: ZodiacSign
    public let signLord: GrahaId
    public let starLord: GrahaId
    public let subLord: GrahaId
    public let subSubLord: GrahaId
    public let housesWhereInStarOfOccupants: [Int]
    public let housesWhereInSubOfOccupants: [Int]
    public let occupiedHouses: [Int]
    public let housesWhereInStarOfSignLord: [Int]
    public let housesWhereInSubOfSignLord: [Int]
    public let ownedHouses: [Int]

    public var all: [Int] {
        housesWhereInStarOfOccupants + housesWhereInSubOfOccupants + occupiedHouses
            + housesWhereInStarOfSignLord + housesWhereInSubOfSignLord + ownedHouses
    }

    public init?(graha id: GrahaId, in h: Horoscope) {
        self.init(graha: id, houseSignificators: KPHouseSignificators(in: h))
    }

    public init?(graha id: GrahaId, houseSignificators: KPHouseSignificators) {
        self.init(graha: id, houses: houseSignificators.houses, in: houseSignificators.horoscope)
    }

    public init?(graha id: GrahaId, houses: [KPSingleHouseSignificator], in h: Horoscope) {
        guard KPLookup.isKPPlanet(id), let graha = h.graha(id) else { return nil }

        self.grahaId = id
        self.graha = graha

        self.longitude = graha.longi
        self.sign = graha.sidereal.sign ?? graha.longi.toZodiacSign(with: h.ctx.display)
        self.signLord = KPLookup.signLord(of: graha)
        self.starLord = KPLookup.starLord(of: graha)
        self.subLord = KPLookup.subLord(of: graha)
        self.subSubLord = KPLookup.subSubLord(of: graha)
        self.housesWhereInStarOfOccupants = Self.houses(in: houses) { $0.grahasInStarOfOccupants.contains(id) }
        self.housesWhereInSubOfOccupants = Self.houses(in: houses) { $0.grahasInSubOfOccupants.contains(id) }
        self.occupiedHouses = Self.houses(in: houses) { $0.occupants.contains(id) }
        self.housesWhereInStarOfSignLord = Self.houses(in: houses) { $0.grahasInStarOfSignLord.contains(id) }
        self.housesWhereInSubOfSignLord = Self.houses(in: houses) { $0.grahasInSubOfSignLord.contains(id) }
        self.ownedHouses = Self.houses(in: houses) { $0.signLords.contains(id) }
    }

    private static func houses(
        in houses: [KPSingleHouseSignificator],
        where includes: (KPSingleHouseSignificator) -> Bool
    ) -> [Int] {
        houses.compactMap { includes($0) ? $0.houseNo : nil }
    }
}
