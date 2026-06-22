//
// Tara dasa is Vimsottari-shaped (proportional sub-periods, 120-year span) but
// with a custom nine-planet lord ring per method, a chart-derived starting lord
// (strongest planet among Lagna kendras, via FindStronger_JHora), and a
// Moon-nakshatra back-dated first maha.

public struct TaraDasa: GrahaDasaTimelineSource {
    public let h: Horoscope

    public init(_ h: Horoscope) { self.h = h }

    public func grahaPeriods() throws -> [GrahaDasaPeriod] {

        let horoscope = h

        let options = dasaOptions
        let rows = try RasiDasaChart.rows(from: horoscope, chart: options.divisionalChart)

        let (lords, durations) = Self.method(for: options.taraMethod)
        let humanSpan = lords.reduce(0.0) { $0 + (durations[$1] ?? 0.0) }
        guard let mahaLord = startingLord(rows: rows, lords: lords, durations: durations) else { return [] }

        let oneStar = Nakshatra27.arcLength
        let moon = rows.first { $0.id == "1" }?.absoluteLongitude ?? 0.0
        let nak = Int(moon / oneStar)
        let remainder = moon - Double(nak) * oneStar
        let elapsed = remainder / oneStar * (durations[mahaLord] ?? 0.0)

        var maha: [DasaPeriodTree.Maha<GrahaId>] = []
        var cursor = -elapsed
        var lord = mahaLord
        for _ in lords {
            let duration = durations[lord] ?? 0.0
            maha.append(.init(token: lord, startOffset: cursor, durationYears: duration))
            cursor += duration
            lord = nextLord(after: lord, lords: lords)
        }

        let leaves = DasaPeriodTree.expand(maha: maha, targetDepth: options.depth.rawValue) { parentLord, _, parentDuration in
            var children: [(token: GrahaId, durationYears: Double)] = []
            var lord = parentLord
            for _ in lords {
                children.append((lord, parentDuration * ((durations[lord] ?? 0.0) / humanSpan)))
                lord = nextLord(after: lord, lords: lords)
            }
            return children
        }

        return leaves.map {
            GrahaDasaPeriod(lords: $0.tokens, startOffset: $0.startOffset, durationYears: $0.durationYears)
        }
    }

    private func startingLord(rows: [RasiChartRow], lords: [GrahaId], durations: [GrahaId: Double]) -> GrahaId? {
        let ascSign = (rows.first { $0.id == "L" }?.sign ?? 1) - 1
        var housePlanetList: [Int: [String]] = [:]
        for row in rows where Self.upToKetu.contains(row.id) {
            housePlanetList[row.sign - 1, default: []].append(row.id)
        }

 // Kendra groups from Lagna (1/4/7/10), sorted by occupant count desc (stable).
        var groups: [[String]] = []
        for offset in [0, 3, 6, 9] {
            let house = FixNumber.withinRange_ExcludeUpper(offset + ascSign, lower: 0, upper: 12)
            let group = housePlanetList[house] ?? []
            if !group.isEmpty { groups.append(group) }
        }
        let sortedGroups = groups.enumerated().sorted { left, right in
            if left.element.count != right.element.count { return left.element.count > right.element.count }
            return left.offset < right.offset
        }
        var ds = sortedGroups.flatMap { $0.element }
        ds.removeAll { $0 == "L" }
        guard let firstId = ds.first, var stronger = DasaLordValue.graha(fromWireValue:firstId) else { return nil }

        if ds.count >= 2 {
            for candidateId in ds.dropFirst() {
                guard let candidate = DasaLordValue.graha(fromWireValue:candidateId) else { continue }
                stronger = FindStronger_JHora.strongerPlanet(from: rows, candidate, stronger)
            }
        }
        return stronger
    }

    private func nextLord(after lord: GrahaId, lords: [GrahaId]) -> GrahaId {
        guard let index = lords.firstIndex(of: lord) else { return lord }
        return lords[FixNumber.withinRange_ExcludeUpper(index + 1, lower: 0, upper: lords.count)]
    }

    private static func method(for type: VedicCalculationOptions.DasaCalcOptions.TaraType) -> (lords: [GrahaId], durations: [GrahaId: Double]) {
        switch type {
        case .sanjayRath:
            return (
                [.venus, .moon, .kethu, .saturn, .jupiter, .mercury, .rahu, .mars, .sun],
                [.venus: 20, .moon: 10, .kethu: 7, .saturn: 19, .jupiter: 16, .mercury: 17, .rahu: 18, .mars: 7, .sun: 6]
            )
        case .parasara:
            return (
                [.venus, .sun, .moon, .mars, .rahu, .jupiter, .saturn, .mercury, .kethu],
                [.venus: 20, .sun: 6, .moon: 10, .mars: 7, .rahu: 18, .jupiter: 16, .saturn: 19, .mercury: 17, .kethu: 7]
            )
        }
    }

    private static let upToKetu: Set<String> = ["L", "0", "1", "2", "3", "4", "5", "6", "7", "8"]
}

extension TaraDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [GrahaDasaDefinition(id: .tara, entrypoint: .getDhasaBhukthi)] } }
