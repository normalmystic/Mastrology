
/// All twelve KP house significators for a chart.
public struct KPHouseSignificators: Sendable {
    public let horoscope: Horoscope
    public let houses: [KPSingleHouseSignificator]


    public func planetSignifications() -> KPPlanetSignifications {
        KPPlanetSignifications(from: self)
    }

    public func dataTable() -> DataTable {
        KPHouseSignificatorsTable(self).dataTable()
    }

    public init(in h: Horoscope) {
        self.horoscope = h
        self.houses = (1...12).compactMap { KPSingleHouseSignificator(houseNo: $0, in: h) }
    }

    public subscript(houseNo: Int) -> KPSingleHouseSignificator? {
        houses.first { $0.houseNo == houseNo }
    }

    public static func grahasInStar(of lord: GrahaId, in h: Horoscope) -> [GrahaId] {
        KPLookup.grahasInStar(of: lord, in: h)
    }

    public static func grahasInSub(of lord: GrahaId, in h: Horoscope) -> [GrahaId] {
        KPLookup.grahasInSub(of: lord, in: h)
    }
}
