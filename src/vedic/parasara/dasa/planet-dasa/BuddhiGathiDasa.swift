//
// Buddhi Gathi builds a chart-derived (planet, duration) progression by walking
// houses from the 4th, ordering each house's planets by descending longitude,
// and deriving durations from house distance with exaltation/debilitation tweaks
// (using the shared house-strength table in FindStronger_JHora). Sub-periods
// equal-split each parent over the same planet ring.

public struct BuddhiGathiDasa: GrahaDasaTimelineSource {
    public let h: Horoscope

    public init(_ h: Horoscope) { self.h = h }

    private static let house4 = 3
    private static let maxCycles = 2

    public func grahaPeriods() throws -> [GrahaDasaPeriod] {

        let horoscope = h

        let options = dasaOptions
        let rows = try RasiDasaChart.rows(from: horoscope, chart: options.divisionalChart)

        let progression = buildProgression(rows: rows)
        guard !progression.isEmpty else { return [] }
        let baseOrder = progression.map(\.lord)
        let count = baseOrder.count

        var maha: [DasaPeriodTree.Maha<GrahaId>] = []
        var cursor = 0.0
        for _ in 0..<Self.maxCycles {
            for (lord, duration) in progression where duration > 0 {
                maha.append(.init(token: lord, startOffset: cursor, durationYears: duration))
                cursor += duration
            }
        }

        let leaves = DasaPeriodTree.expand(maha: maha, targetDepth: options.depth.rawValue) { parentLord, _, parentDuration in
            let startIndex = baseOrder.firstIndex(of: parentLord) ?? 0
            let subDuration = parentDuration / Double(count)
            return (0..<count).map { (token: baseOrder[(startIndex + $0) % count], durationYears: subDuration) }
        }

        return leaves.map {
            GrahaDasaPeriod(lords: $0.tokens, startOffset: $0.startOffset, durationYears: $0.durationYears)
        }
    }

    private func buildProgression(rows: [RasiChartRow]) -> [(lord: GrahaId, duration: Double)] {
        let ascHouse = (rows.first { $0.graha == .lagna }?.signNumber ?? 1) - 1

        var signByPlanet: [Int: Int] = [:]
        var longitudeByPlanet: [Int: Double] = [:]
        var planetsBySign: [Int: [Int]] = [:]
        for row in rows {
            guard let planet = row.graha.grahaIndex, row.isGrahaUpToKetu else { continue }
            let sign0 = row.signNumber - 1
            signByPlanet[planet] = sign0
            longitudeByPlanet[planet] = row.longitudeInSign
            planetsBySign[sign0, default: []].append(planet)
        }

        var progression: [(lord: GrahaId, duration: Double)] = []
        var h1 = 0
        for h in 0..<12 {
            let hs = FixNumber.withinRange_ExcludeUpper(ascHouse + Self.house4 + h, lower: 0, upper: 12)
            let planets = (planetsBySign[hs] ?? []).sorted { left, right in
                let leftLong = longitudeByPlanet[left] ?? 0
                let rightLong = longitudeByPlanet[right] ?? 0
                if leftLong != rightLong { return leftLong > rightLong }
                return left < right
            }
            for planet in planets {
                guard let graha = DasaLordValue.graha(fromIndex: planet) else { continue }
                let planetSign = signByPlanet[planet] ?? 0
                var duration = Double(FixNumber.withinRange_ExcludeUpper(ascHouse + h1 + 12 - planetSign, lower: 0, upper: 12))
                switch FindStronger_JHora.houseStrength(planet: planet, sign: planetSign) {
                case FindStronger_JHora.exaltedUccham: duration += 1
                case FindStronger_JHora.debilitatedNeecham: duration -= 1
                default: break
                }
                progression.append((graha, duration))
                h1 += 1
            }
        }
        return progression
    }
}

extension BuddhiGathiDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [GrahaDasaDefinition(id: .buddhiGathi, entrypoint: .getDhasaBhukthi, multiCycleCount: 2)] } }
