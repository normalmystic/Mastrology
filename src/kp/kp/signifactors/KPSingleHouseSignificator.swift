
public struct KPSingleHouseSignificator: Sendable {
    public let houseNo: Int
    public let cuspName: String
    public let longitude: Degree
    public let sign: ZodiacSign
    public let signLord: GrahaId
    public let starLord: GrahaId
    public let subLord: GrahaId
    public let subSubLord: GrahaId
    public let grahasInStarOfOccupants: [GrahaId]
    public let grahasInSubOfOccupants: [GrahaId]
    public let occupants: [GrahaId]
    public let grahasInStarOfSignLord: [GrahaId]
    public let grahasInSubOfSignLord: [GrahaId]
    public let signLords: [GrahaId]

    public var all: [GrahaId] {
        grahasInStarOfOccupants + grahasInSubOfOccupants + occupants
            + grahasInStarOfSignLord + grahasInSubOfSignLord + signLords
    }


    public func formattedLongitude() -> String {
        longitude.formattedDMS()
    }

    public init?(houseNo: Int, in h: Horoscope) {
        guard let cusp = KPLookup.cusp(houseNo, in: h) else { return nil }

        let occupants = KPLookup.occupantGrahaIds(of: houseNo, in: h)
        let signLord = KPLookup.signLord(of: cusp)

        self.houseNo = houseNo
        self.cuspName = cusp.name
        self.longitude = cusp.longi
        self.sign = cusp.sidereal.sign ?? cusp.longi.toZodiacSign(with: h.ctx.display)
        self.signLord = signLord
        self.starLord = KPLookup.starLord(of: cusp)
        self.subLord = KPLookup.subLord(of: cusp)
        self.subSubLord = KPLookup.subSubLord(of: cusp)
        self.grahasInStarOfOccupants = occupants.flatMap { KPLookup.grahasInStar(of: $0, in: h) }
        self.grahasInSubOfOccupants = occupants.flatMap { KPLookup.grahasInSub(of: $0, in: h) }
        self.occupants = occupants
        self.grahasInStarOfSignLord = KPLookup.grahasInStar(of: signLord, in: h)
        self.grahasInSubOfSignLord = KPLookup.grahasInSub(of: signLord, in: h)
        self.signLords = [signLord]
    }
}
