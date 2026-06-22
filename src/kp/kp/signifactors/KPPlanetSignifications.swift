
/// All graha KP significations for a chart.
public struct KPPlanetSignifications: Sendable {
    public let horoscope: Horoscope
    public let planets: [KPSinglePlanetSignification]

    public func dataTable() -> DataTable {
        KPPlanetSignificationsTable(self).dataTable()
    }

    public init(houses: [KPSingleHouseSignificator], in h: Horoscope) {
        self.horoscope = h
        self.planets = h.grahas.compactMap {
            KPSinglePlanetSignification(graha: $0.code, houses: houses, in: h)
        }
    }

    public init(from houseSignificators: KPHouseSignificators) {
        self.init(houses: houseSignificators.houses, in: houseSignificators.horoscope)
    }

    public init(in h: Horoscope) {
        self.init(from: KPHouseSignificators(in: h))
    }

    public subscript(_ id: GrahaId) -> KPSinglePlanetSignification? {
        planets.first { $0.grahaId == id }
    }

}
