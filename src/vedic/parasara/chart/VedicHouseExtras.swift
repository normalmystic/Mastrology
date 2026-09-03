import Foundation

public struct VedicArgalaRow: Sendable, Equatable {
    public let house: Int
    public let argala: [Int: [GrahaId]]
    public let virodhargala: [Int: [GrahaId]]

    public init(house: Int, argala: [Int: [GrahaId]], virodhargala: [Int: [GrahaId]]) {
        self.house = house
        self.argala = argala
        self.virodhargala = virodhargala
    }
}

public struct VedicBaadhaka: Sendable, Equatable {
    public let sign: Int
    public let baadhakaSign: Int
    public let planets: [GrahaId]

    public init(sign: Int, baadhakaSign: Int, planets: [GrahaId]) {
        self.sign = sign
        self.baadhakaSign = baadhakaSign
        self.planets = planets
    }
}

public struct VedicLongevityMarkers: Sendable, Equatable {
    public let rudra: GrahaId
    public let rudraSign: ZodiacSign.Name
    public let trishoolaSigns: [ZodiacSign.Name]
    public let brahma: GrahaId?
    public let maheshwara: GrahaId?

    public init(rudra: GrahaId, rudraSign: ZodiacSign.Name, trishoolaSigns: [ZodiacSign.Name], brahma: GrahaId?, maheshwara: GrahaId?) {
        self.rudra = rudra
        self.rudraSign = rudraSign
        self.trishoolaSigns = trishoolaSigns
        self.brahma = brahma
        self.maheshwara = maheshwara
    }
}

public extension VedicChart {
    func argala() -> [VedicArgalaRow] {
        guard let chart = try? RasiDasaChart(horoscope: horoscope) else { return [] }
        let ascendant = chart.ascendantHouse
        return (0..<12).map { house in
            VedicArgalaRow(
                house: house + 1,
                argala: Self.argalaOffsets.enumerated().reduce(into: [:]) { rows, item in
                    let sign = (house + ascendant + item.element - 1) % 12
                    rows[Self.argalaOffsets[item.offset]] = Self.grahas(in: sign, rows: chart.rows)
                },
                virodhargala: Self.virodhargalaOffsets.enumerated().reduce(into: [:]) { rows, item in
                    let sign = (house + ascendant + item.element - 1) % 12
                    rows[Self.virodhargalaOffsets[item.offset]] = Self.grahas(in: sign, rows: chart.rows)
                }
            )
        }
    }

    func baadhaka(for sign: Int? = nil) -> VedicBaadhaka? {
        guard let chart = try? RasiDasaChart(horoscope: horoscope) else { return nil }
        let sign0 = (sign.map { max(1, min(12, $0)) } ?? (chart.ascendantHouse + 1)) - 1
        guard Self.baadhakas.indices.contains(sign0) else { return nil }
        let row = Self.baadhakas[sign0]
        return VedicBaadhaka(
            sign: sign0 + 1,
            baadhakaSign: row.sign + 1,
            planets: row.planets.compactMap { DasaLordValue.graha(fromIndex: $0) }
        )
    }

    func marakas() -> [GrahaId] {
        guard let chart = try? RasiDasaChart(horoscope: horoscope) else { return [] }
        let ascendant = chart.ascendantHouse
        let marakaSigns = [(ascendant + 1) % 12, (ascendant + 6) % 12]
        let owners = marakaSigns.map { FindStronger_JHora.houseOwner(from: chart.rows, sign: $0 + 1) }
        let ownerSigns = Set(owners.compactMap { Self.house(of: $0, rows: chart.rows) })
        let occupants = (0...8).compactMap { planet -> GrahaId? in
            guard let house = chart.house(ofPlanet: planet), marakaSigns.contains(house) || ownerSigns.contains(house) else {
                return nil
            }
            return DasaLordValue.graha(fromIndex: planet)
        }
        return Self.uniqueGrahas(owners + occupants)
    }

    func longevityMarkers() -> VedicLongevityMarkers? {
        guard let chart = try? RasiDasaChart(horoscope: horoscope),
              let rudra = Self.rudra(from: chart.rows),
              let rudraSign0 = Self.house(of: rudra, rows: chart.rows)
        else { return nil }

        return VedicLongevityMarkers(
            rudra: rudra,
            rudraSign: ZodiacSign.Name(rawValue: rudraSign0 + 1) ?? .Unknown,
            trishoolaSigns: [rudraSign0, (rudraSign0 + 4) % 12, (rudraSign0 + 8) % 12]
                .compactMap { ZodiacSign.Name(rawValue: $0 + 1) },
            brahma: FindStronger_JHora.brahmaGraha(from: chart.rows),
            maheshwara: Self.maheshwara(from: chart.rows)
        )
    }

    private static func rudra(from rows: [RasiChartRow]) -> GrahaId? {
        guard let lagna = rows.first(where: { $0.graha == .lagna })?.signNumber else { return nil }
        let lagna0 = lagna - 1
        let seventh0 = (lagna0 + 6) % 12
        let eighthLord = FindStronger_JHora.houseOwner(from: rows, sign: rudraEighthHouse[lagna0] + 1)
        let seventhEighthLord = FindStronger_JHora.houseOwner(from: rows, sign: rudraEighthHouse[seventh0] + 1)
        return FindStronger_JHora.strongerPlanet(from: rows, eighthLord, seventhEighthLord)
    }

    private static func maheshwara(from rows: [RasiChartRow]) -> GrahaId? {
        guard let atma = FindStronger_JHora.charaKarakas(from: rows).first,
              var atmaHouse = rows.first(where: { $0.graha == atma }).map({ $0.signNumber - 1 })
        else { return nil }

        var maheshwara = FindStronger_JHora.houseOwner(from: rows, sign: ((atmaHouse + 7) % 12) + 1)
        if let maheshwaraIndex = DasaLordValue.grahaIndex(maheshwara),
           let maheshwaraHouse = house(of: maheshwara, rows: rows),
           standardHouseOwner(maheshwaraIndex) == maheshwaraHouse {
            atmaHouse = maheshwaraHouse
            let eighthLord = FindStronger_JHora.houseOwner(from: rows, sign: ((atmaHouse + 7) % 12) + 1)
            let twelfthLord = FindStronger_JHora.houseOwner(from: rows, sign: ((atmaHouse + 11) % 12) + 1)
            maheshwara = FindStronger_JHora.strongerPlanet(from: rows, eighthLord, twelfthLord)
        }

        guard let maheshwaraHouse = house(of: maheshwara, rows: rows),
              let rahuHouse = house(of: .rahu, rows: rows),
              let ketuHouse = house(of: .kethu, rows: rows)
        else { return maheshwara }

        if maheshwaraHouse == rahuHouse || maheshwaraHouse == ketuHouse
            || rahuHouse == (maheshwaraHouse + 7) % 12
            || ketuHouse == (maheshwaraHouse + 7) % 12 {
            maheshwara = FindStronger_JHora.houseOwner(from: rows, sign: ((atmaHouse + 5) % 12) + 1)
        }
        if maheshwara == .rahu { return .mercury }
        if maheshwara == .kethu { return .jupiter }
        return maheshwara
    }

    private static func grahas(in sign: Int, rows: [RasiChartRow]) -> [GrahaId] {
        rows.compactMap { row in
            guard row.signNumber == sign + 1, row.isGrahaUpToKetu else { return nil }
            return row.graha
        }
    }

    private static func house(of graha: GrahaId, rows: [RasiChartRow]) -> Int? {
        return rows.first { $0.graha == graha }.map { $0.signNumber - 1 }
    }

    private static func uniqueGrahas(_ grahas: [GrahaId]) -> [GrahaId] {
        OrderedGrahas(grahas: grahas).grahas
    }

    private static let argalaOffsets = [2, 4, 5, 11]
    private static let virodhargalaOffsets = [12, 10, 9, 3]
    private static let rudraEighthHouse = [7, 2, 9, 8, 3, 10, 1, 8, 3, 2, 9, 4]
    private static func standardHouseOwner(_ signIndex: Int) -> Int {
        VedicLookup.lord(ofSignIndex: signIndex).grahaIndex ?? 0
    }
    private static let baadhakas: [(sign: Int, planets: [Int])] = [
        (10, [6, 7]), (9, [6]), (8, [4]), (1, [5]), (0, [2]), (11, [4]),
        (4, [0]), (3, [1]), (2, [3]), (7, [2, 8]), (6, [5]), (5, [3]),
    ]
}
