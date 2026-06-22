
/// Planet-centric KP significators for chart display.
public struct KPPlanetSignificationsTable {
    public let significators: KPPlanetSignifications
    public let horoscope: Horoscope
    public let display: DisplayContext

    public var planets: [KPSinglePlanetSignification] { significators.planets }

    public init(_ horoscope: Horoscope) {
        self.significators = KPPlanetSignifications(in: horoscope)
        self.horoscope = horoscope
        self.display = horoscope.ctx.display
    }

    public init(_ significators: KPPlanetSignifications) {
        self.significators = significators
        self.horoscope = significators.horoscope
        self.display = significators.horoscope.ctx.display
    }

    public init(_ houseTable: KPHouseSignificatorsTable) {
        self.init(KPPlanetSignifications(from: houseTable.significators) )
    }

    public func dataTable() -> DataTable {
        var table = DataTable(columns: KPPlanetSignificationsColumn.allCases.map(\.tableColumn))
        for planet in planets {
            table.addRow(Row(planet, horoscope: horoscope, display: display))
        }
        return table
    }

    private struct Row: DataTableRow {
        let cells: [String]

        init(_ planet: KPSinglePlanetSignification, horoscope: Horoscope, display: DisplayContext) {
            let body = KPSignificatorsFormat.grahaAbbr(planet.grahaId, display: display)

            let star = planet.graha.sidereal.star as? Nakshatra27 ?? planet.graha.sidereal.longitude.toNakshatra27()

            cells = [
                body,
                planet.longitude.formattedDMS(),
                KPSignificatorsFormat.grahaAbbr(planet.signLord, display: display),
                KPSignificatorsFormat.grahaAbbr(planet.starLord, display: display),
                KPSignificatorsFormat.grahaAbbr(planet.subLord, display: display),
                KPSignificatorsFormat.grahaAbbr(planet.subSubLord, display: display),
                "\(TextReportFormatting.nakshatraName(star.code, display: display))(\(planet.graha.longi.toNakshatra27Pada()))",

                KPSignificatorsFormat.houseList(planet.housesWhereInStarOfOccupants),
                KPSignificatorsFormat.houseList(planet.housesWhereInSubOfOccupants),
                KPSignificatorsFormat.houseList(planet.occupiedHouses),
                KPSignificatorsFormat.houseList(planet.housesWhereInStarOfSignLord),
                KPSignificatorsFormat.houseList(planet.housesWhereInSubOfSignLord),
                KPSignificatorsFormat.houseList(planet.ownedHouses),
            ]
        }
    }
}

public enum KPPlanetSignificationsColumn: CaseIterable, Sendable {
    case body
    case longitude
    case sign
    case star
    case sub
    case subSub
    case nakshatra
    case inOccStar
    case inOccSub
    case occupants
    case inSignStar
    case inSignSub
    case signlord

    public var title: String {
        switch self {
        case .body: return "Body"
        case .longitude: return "Longitude"
        case .sign: return "Sign"
        case .star: return "Star"
        case .sub: return "Sub"
        case .subSub: return "SubSub"
        case .nakshatra: return "Nakshatra"
        case .inOccStar: return "In Occ Star"
        case .inOccSub: return "In Occ Sub"
        case .occupants: return "Occupants"
        case .inSignStar: return "In Sign Star"
        case .inSignSub: return "In Sign Sub"
        case .signlord: return "Lord"
        }
    }

    public var width: Int {
        switch self {
        case .body: return 10
        case .longitude: return 12
        case .sign, .star, .sub, .subSub: return 6
        case .signlord: return 8
        case .nakshatra: return 14
        case .inOccStar, .inOccSub, .inSignStar, .inSignSub: return 14
        case .occupants: return 12
        }
    }

    public var alignment: DataTable.Alignment {
        switch self {
        case .longitude: return .right
        default: return .left
        }
    }

    var tableColumn: DataTable.Column {
        DataTable.Column(title, width: width, alignment: alignment)
    }
}
