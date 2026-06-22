//
// Planet-centric view derived from `KPHouseSignificators`: for each graha, list
// the houses it signifies at each KP strength level.
public struct KPPlanetSignifications: Sendable {
    public let graha: GrahaId
    public let signLord: GrahaId
    public let starLord: GrahaId
    public let subLord: GrahaId
    public let subSubLord: GrahaId
    public let housesWhereInStarOfOccupants: [Int]
    public let occupiedHouses: [Int]
    public let housesWhereInStarOfSignLord: [Int]
    public let ownedHouses: [Int]

    public var all: [Int] {
        housesWhereInStarOfOccupants + occupiedHouses + housesWhereInStarOfSignLord + ownedHouses
    }

    public init?(graha id: GrahaId, in h: Horoscope) {
        self.init(graha: id, in: h, houseSignificators: KPHouseSignificators.all(in: h))
    }

    public init?(graha id: GrahaId, in h: Horoscope, houseSignificators: [KPHouseSignificators]) {
        guard KPLookup.isKPPlanet(id), let graha = h.graha(id) else { return nil }

        self.graha = id
        self.signLord = KPLookup.signLord(of: graha)
        self.starLord = KPLookup.starLord(of: graha)
        self.subLord = KPLookup.subLord(of: graha)
        self.subSubLord = KPLookup.subSubLord(of: graha)
        self.housesWhereInStarOfOccupants = Self.houses(in: houseSignificators) { $0.grahasInStarOfOccupants.contains(id) }
        self.occupiedHouses = Self.houses(in: houseSignificators) { $0.occupants.contains(id) }
        self.housesWhereInStarOfSignLord = Self.houses(in: houseSignificators) { $0.grahasInStarOfSignLord.contains(id) }
        self.ownedHouses = Self.houses(in: houseSignificators) { $0.signLords.contains(id) }
    }

    public static func all(in h: Horoscope) -> [KPPlanetSignifications] {
        let houseSignificators = KPHouseSignificators.all(in: h)
        return h.grahas.compactMap {
            KPPlanetSignifications(graha: $0.code, in: h, houseSignificators: houseSignificators)
        }
    }

    private static func houses(
        in houseSignificators: [KPHouseSignificators],
        where includes: (KPHouseSignificators) -> Bool
    ) -> [Int] {
        houseSignificators.compactMap { includes($0) ? $0.houseNo : nil }
    }
}
