
/// House-centric KP significators for chart display.
public struct KPHouseSignificatorsTable {
    public let significators: KPHouseSignificators
    public let display: DisplayContext
    public let horoscope: Horoscope?

    public var houses: [KPSingleHouseSignificator] { significators.houses }

    public init(_ horoscope: Horoscope) {
        self.significators = KPHouseSignificators(in: horoscope)
        self.display = horoscope.ctx.display
        self.horoscope = horoscope
    }

    public init(_ significators: KPHouseSignificators) {
        self.significators = significators
        self.display = significators.horoscope.ctx.display
        self.horoscope = significators.horoscope
    }

    public func dataTable() -> DataTable {
        var table = DataTable(columns: KPHouseSignificatorsColumn.allCases.map(\.tableColumn))
        for house in houses {
            table.addRow(Row(house, display: display))
        }
        return table
    }

    private struct Row: DataTableRow {
        let cells: [String]

        init(_ house: KPSingleHouseSignificator, display: DisplayContext) {
            cells = [
                house.cuspName,
                house.formattedLongitude(),
                KPSignificatorsFormat.grahaAbbr(house.signLord, display: display),
                KPSignificatorsFormat.grahaAbbr(house.starLord, display: display),
                KPSignificatorsFormat.grahaAbbr(house.subLord, display: display),
                KPSignificatorsFormat.grahaAbbr(house.subSubLord, display: display),
                KPSignificatorsFormat.grahaList(house.grahasInStarOfOccupants, display: display),
                KPSignificatorsFormat.grahaList(house.grahasInSubOfOccupants, display: display),
                KPSignificatorsFormat.grahaList(house.occupants, display: display),
                KPSignificatorsFormat.grahaList(house.grahasInStarOfSignLord, display: display),
                KPSignificatorsFormat.grahaList(house.grahasInSubOfSignLord, display: display),
                KPSignificatorsFormat.grahaList(house.signLords, display: display),
            ]
        }
    }
}

public enum KPHouseSignificatorsColumn: CaseIterable, Sendable {
    case house
    case longitude
    case sign
    case star
    case sub
    case subSub
    case inOccStar
    case inOccSub
    case occupants
    case inSignStar
    case inSignSub
    case signlord

    public var title: String {
        switch self {
        case .house: return "Ho"
        case .longitude: return "Longitude"
        case .sign: return "Sign"
        case .star: return "Star"
        case .sub: return "Sub"
        case .subSub: return "SubSub"
        case .inOccStar: return "In Occ Star"
        case .inOccSub: return "In Occ Sub"
        case .occupants: return "Occupants"
        case .inSignStar: return "In Sign Star"
        case .inSignSub: return "In Sign Sub"
        case .signlord: return "Sign Lord"
        }
    }

    public var width: Int {
        switch self {
        case .house: return 10
        case .sign, .star, .sub, .subSub: return 6
        case .signlord: return 10
        case .inOccStar, .inOccSub, .inSignStar, .inSignSub: return 15
        case .occupants: return 15
        case .longitude: return 10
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
