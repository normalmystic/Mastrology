
public struct KPHouseSignificators: Sendable {
    public let houseNo: Int
    public let cuspName: String
    public let longitude: Degree
    public let signLord: GrahaId
    public let starLord: GrahaId
    public let subLord: GrahaId
    public let subSubLord: GrahaId
    public let grahasInStarOfOccupants: [GrahaId]
    public let occupants: [GrahaId]
    public let grahasInStarOfSignLord: [GrahaId]
    public let signLords: [GrahaId]

    public var all: [GrahaId] {
        grahasInStarOfOccupants + occupants + grahasInStarOfSignLord + signLords
    }

    public init?(houseNo: Int, in h: Horoscope) {
        guard let cusp = KPLookup.cusp(houseNo, in: h) else { return nil }

        let occupants = KPLookup.occupantGrahaIds(of: houseNo, in: h)
        let signLord = KPLookup.signLord(of: cusp)

        self.houseNo = houseNo
        self.cuspName = cusp.name
        self.longitude = cusp.longi
        self.signLord = signLord
        self.starLord = KPLookup.starLord(of: cusp)
        self.subLord = KPLookup.subLord(of: cusp)
        self.subSubLord = KPLookup.subSubLord(of: cusp)
        self.grahasInStarOfOccupants = occupants.flatMap { KPLookup.grahasInStar(of: $0, in: h) }
        self.occupants = occupants
        self.grahasInStarOfSignLord = KPLookup.grahasInStar(of: signLord, in: h)
        self.signLords = [signLord]
    }

    public static func all(in h: Horoscope) -> [KPHouseSignificators] {
        (1...12).compactMap { KPHouseSignificators(houseNo: $0, in: h) }
    }

    public static func grahasInStar(of lord: GrahaId, in h: Horoscope) -> [GrahaId] {
        KPLookup.grahasInStar(of: lord, in: h)
    }
}
