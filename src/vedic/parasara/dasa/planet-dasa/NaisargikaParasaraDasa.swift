//
// JHora's Naisargika differs from the Sanjay Rath variant in
// `NaisargikaGrahaDasa`: bhukthis are house-selected relative to the parent
// lord's sign (Lagna + Sun…Saturn only) and split equally, so this is a distinct
// sibling class rather than a reuse of the existing calculation. Lords are JHora ids
// ("0"…"6"/"L").

public struct NaisargikaParasaraDasa: GrahaDasaTimelineSource {
    public let h: Horoscope

    public init(_ h: Horoscope) { self.h = h }

    public func grahaPeriods() throws -> [GrahaDasaPeriod] {

        let horoscope = h

        let options = dasaOptions
        let rows = try RasiDasaChart.rows(from: horoscope, chart: options.divisionalChart)

 // JHora keeps only Lagna + Sun…Saturn for Naisargika positions.
        var signByLord: [GrahaId: Int] = [:]
        var housePlanetList: [Int: [GrahaId]] = [:]
        for row in rows {
            guard let lord = DasaLordValue.graha(fromWireValue: row.id),
                  Self.includedLords.contains(lord) else { continue }
            let sign0 = row.sign - 1
            signByLord[lord] = sign0
            housePlanetList[sign0, default: []].append(lord)
        }
        guard signByLord[.lagna] != nil else { throw DasaCalculationError.missingBody("Lagna") }

        var bhukthiHouseList = Self.bhukthiHouseList
        if options.naisargikaAntardhasaOption1 {
            bhukthiHouseList = bhukthiHouseList.filter { !Self.exemptList1.contains($0) }
        }
        if options.naisargikaAntardhasaOption2 {
            bhukthiHouseList = bhukthiHouseList.filter { !Self.exemptList2.contains($0) }
        }

        var maha: [DasaPeriodTree.Maha<GrahaId>] = []
        var cursor = 0.0
        for (lord, duration) in Self.mahaSequence {
            maha.append(.init(token: lord, startOffset: cursor, durationYears: Double(duration)))
            cursor += Double(duration)
        }

        let leaves = DasaPeriodTree.expand(maha: maha, targetDepth: options.depth.rawValue) { parentLord, _, parentDuration in
            let children = bhukthis(
                for: parentLord,
                signByLord: signByLord,
                housePlanetList: housePlanetList,
                bhukthiHouseList: bhukthiHouseList,
                mahaLordHasNoAntardhasa: options.mahadhasaLordHasNoAntardhasa
            )
            guard !children.isEmpty else { return [] }
            let childDuration = parentDuration / Double(children.count)
            return children.map { (token: $0, durationYears: childDuration) }
        }

        return leaves.map {
            GrahaDasaPeriod(lords: $0.tokens, startOffset: $0.startOffset, durationYears: $0.durationYears)
        }
    }

    private func bhukthis(
        for parentLord: GrahaId,
        signByLord: [GrahaId: Int],
        housePlanetList: [Int: [GrahaId]],
        bhukthiHouseList: [Int],
        mahaLordHasNoAntardhasa: Bool
    ) -> [GrahaId] {
        let lordHouse = signByLord[parentLord] ?? signByLord[.lagna] ?? 0
        var bhukthis: [GrahaId] = []
        for offset in bhukthiHouseList {
            let house = FixNumber.withinRange_ExcludeUpper(offset + lordHouse, lower: 0, upper: 12)
            for planet in housePlanetList[house] ?? [] {
                bhukthis.append(planet)
            }
        }
        bhukthis.removeAll { [.lagna, .rahu, .kethu].contains($0) }
        if mahaLordHasNoAntardhasa, parentLord != .lagna {
            bhukthis.removeAll { $0 == parentLord }
        }
        return bhukthis
    }

    private static let includedLords: Set<GrahaId> = [.lagna, .sun, .moon, .mars, .mercury, .jupiter, .venus, .saturn]
    private static let bhukthiHouseList = [0, 3, 6, 9, 1, 4, 7, 10, 2, 5, 8, 11]
    private static let exemptList1 = [2, 9]
    private static let exemptList2 = [1, 5, 10, 11]

 // dhasa_adhipathi_dict insertion order: Moon, Mars, Mercury, Venus, Jupiter,
 // Sun, Saturn, Lagna.
    private static let mahaSequence: [(lord: GrahaId, duration: Int)] = [
        (.moon, 1), (.mars, 2), (.mercury, 9), (.venus, 20),
        (.jupiter, 18), (.sun, 20), (.saturn, 50), (.lagna, 12),
    ]
}

extension NaisargikaParasaraDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [GrahaDasaDefinition(id: .naisargika, entrypoint: .getDhasaBhukthi)] } }
