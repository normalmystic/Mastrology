
/// Sidereal graha positions for Vedic chart display.
public struct VedicBodyTable {
    private let horoscope: Horoscope
    private let display: DisplayContext
    public var options: VedicBodyTableOptions

    public init(
        _ horoscope: Horoscope,
        display: DisplayContext,
        options: VedicBodyTableOptions = .default
    ) {
        self.horoscope = horoscope
        self.display = display
        self.options = options
    }

    public func dataTable() -> DataTable {
        var table = DataTable(columns: options.columns.map(\.tableColumn))
        let karakas = options.includeKarakas ? KarakaPopulator.populateKarakas(in: horoscope) : []
        let karakaMap = Dictionary(uniqueKeysWithValues: karakas.map { ($0.id, $0.info) })
        // JHora uses PK/GK instead of PuK/JK
        let jhoraKarakaMap: [GrahaId: String] = karakaMap.mapValues { abbr in
            switch abbr {
            case "PuK": return "PK"
            case "JK": return "GK"
            default: return abbr
            }
        }
        for id in options.bodyOrder {
            guard let graha = horoscope.graha(id) else { continue }
            let suffix = options.includeKarakas ? jhoraKarakaMap[id] : nil
            table.addRow(Row(graha, display: display, options: options, karakaSuffix: suffix))
        }
        return table
    }

    private struct Row: DataTableRow {
        let cells: [String]

        init(_ graha: any Graha, display: DisplayContext, options: VedicBodyTableOptions, karakaSuffix: String?) {
            let fields = Fields(graha, display: display, nakshatraDisplay: options.nakshatraDisplay, bodyNameStyle: options.bodyNameStyle, karakaSuffix: karakaSuffix)
            cells = options.columns.map { fields.value(for: $0) }
        }
    }

    private struct Fields {
        let body: String
        let longitude: String
        let nakshatra: String
        let pada: String
        let rasi: String
        let navamsa: String

        init(_ graha: any Graha, display: DisplayContext, nakshatraDisplay: VedicNakshatraDisplay, bodyNameStyle: VedicBodyNameStyle, karakaSuffix: String?) {
            let sidereal = graha.sidereal
            let sign = sidereal.sign ?? graha.sidereal.longitude.toZodiacSign(with: display)
            let star = sidereal.star as? Nakshatra27
                ?? graha.sidereal.longitude.toNakshatra27() as Nakshatra27
            let navamsaSign = graha.sidereal.longitude.toNavamsaSign(with: display)

            body = Self.formatBodyName(graha, display: display, style: bodyNameStyle, karakaSuffix: karakaSuffix)
            longitude = sidereal.formattedLongitude(in: sign)
            nakshatra = Self.formatNakshatra(star, display: nakshatraDisplay)
            pada = "\(graha.sidereal.longitude.toNakshatra27Pada())"
            rasi = sign.abbr ?? "--"
            navamsa = navamsaSign.abbr ?? "--"
        }

        func value(for column: VedicBodyColumn) -> String {
            switch column {
            case .body: return body
            case .longitude: return longitude
            case .nakshatra: return nakshatra
            case .pada: return pada
            case .rasi: return rasi
            case .navamsa: return navamsa
            }
        }

        private static func formatBodyName(_ graha: any Graha, display: DisplayContext, style: VedicBodyNameStyle, karakaSuffix: String?) -> String {
            let base: String
            switch style {
            case .default:
                base = VedicPlanetAttributes.displayName(for: graha, display: display)
            case .jhora:
                // JHora: plain name + uppercase (R) for retrograde, no dignity markers
                let name = graha.code == .kethu ? "Ketu" : graha.name
                if graha.sidereal.retrograde() {
                    base = "\(name) (R)"
                } else {
                    base = name
                }
            }
            // Append karaka suffix if provided (e.g. "- GK")
            if let suffix = karakaSuffix, !suffix.isEmpty {
                return "\(base) - \(suffix)"
            }
            return base
        }

        private static func formatNakshatra(_ star: Nakshatra27, display: VedicNakshatraDisplay) -> String {
            switch display {
            case .standard:
                return star.abbr ?? "---"
            case .jhora:
                return jhoraNakshatraAbbr(star)
            }
        }

        private static func jhoraNakshatraAbbr(_ star: Nakshatra27) -> String {
            switch star.code {
            case .Aswini: return "Aswi"
            case .Bharani: return "Bhar"
            case .Krittika: return "Krit"
            case .Rohini: return "Rohi"
            case .Mrigarirsa: return "Mrig"
            case .Aridra: return "Ardr"
            case .Punarvasu: return "Puna"
            case .Pushya: return "Push"
            case .Aslesha: return "Asre"
            case .Makha: return "Magh"
            case .PoorvaPhalguni: return "PPha"
            case .UttaraPhalguni: return "UPha"
            case .Hasta: return "Hast"
            case .Chittra: return "Chit"
            case .Swati: return "Swat"
            case .Vishaka: return "Visa"
            case .Anuradha: return "Anu"
            case .Jyestha: return "Jye"
            case .Moola: return "Mool"
            case .PoorvaShada: return "PSha"
            case .UttaraShada: return "USha"
            case .Sravana: return "Srav"
            case .Dhanishta: return "Dhan"
            case .Satabisha: return "Sata"
            case .PoorvaBhadra: return "PBha"
            case .UttaraBhadra: return "UBha"
            case .Revati: return "Reva"
            default: return star.abbr ?? "---"
            }
        }
    }
}

/// Which graha-position fields to include as columns in a `VedicBodyTable`.
public enum VedicBodyColumn: String, CaseIterable, Sendable {
    case body
    case longitude
    case nakshatra
    case pada
    case rasi
    case navamsa

    public var title: String {
        switch self {
        case .body: return "Body"
        case .longitude: return "Longitude"
        case .nakshatra: return "Nakshatra"
        case .pada: return "Pada"
        case .rasi: return "Rasi"
        case .navamsa: return "Navamsa"
        }
    }

    public var width: Int {
        switch self {
        case .body: return 23
        case .longitude: return 16
        case .nakshatra: return 9
        case .pada: return 4
        case .rasi: return 4
        case .navamsa: return 7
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

public enum VedicNakshatraDisplay: Sendable {
    case standard
    case jhora
}

public enum VedicBodyNameStyle: Sendable {
    case `default`
    case jhora
}

public struct VedicBodyTableOptions {
    public var columns: [VedicBodyColumn]
    public var bodyOrder: [GrahaId]
    public var nakshatraDisplay: VedicNakshatraDisplay
    public var bodyNameStyle: VedicBodyNameStyle
    public var includeKarakas: Bool

    public init(
        columns: [VedicBodyColumn],
        bodyOrder: [GrahaId] = Self.defaultBodyOrder,
        nakshatraDisplay: VedicNakshatraDisplay = .standard,
        bodyNameStyle: VedicBodyNameStyle = .default,
        includeKarakas: Bool = false
    ) {
        self.columns = columns
        self.bodyOrder = bodyOrder
        self.nakshatraDisplay = nakshatraDisplay
        self.bodyNameStyle = bodyNameStyle
        self.includeKarakas = includeKarakas
    }

    public static var defaultBodyOrder: [GrahaId] {
        [.lagna, .sun, .moon, .mars, .mercury, .jupiter, .venus, .saturn, .rahu, .kethu]
    }

    public static var `default`: VedicBodyTableOptions {
        VedicBodyTableOptions(
            columns: [.body, .longitude, .nakshatra, .pada, .rasi, .navamsa]
        )
    }

    public static var jhora: VedicBodyTableOptions {
        VedicBodyTableOptions(
            columns: [.body, .longitude, .nakshatra, .pada, .rasi, .navamsa],
            nakshatraDisplay: .jhora,
            bodyNameStyle: .jhora,
            includeKarakas: true
        )
    }
}