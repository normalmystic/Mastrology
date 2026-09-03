
import Foundation

struct KarakaDasa: KarakaDasaTimelineSource {
    let h: Horoscope

    init(_ horoscope: Horoscope) { self.h = horoscope }

    func karakaPeriods() throws -> [TupleDasaPeriod] {

        let horoscope = h

        let options = dasaOptions
        let chart = try RasiDasaChart(
            horoscope: horoscope,
            chart: options.divisionalChart
        )
        let karakas = Self.karakaIndices(from: chart)
        let asc = chart.ascendantHouse
        let distances = Dictionary(uniqueKeysWithValues: karakas.map {
            ($0, Double(((chart.house(ofPlanet: $0) ?? asc) - asc + 12) % 12))
        })
        let lifespan = distances.values.reduce(0.0, +)
        guard lifespan > 0 else { return [] }

        var rows: [TupleDasaPeriod] = []
        var offset = 0.0
        let depth = options.depth.rawValue

        func pair(_ planet: Int) -> [DasaLordValue] {
            let index = karakas.firstIndex(of: planet) ?? 0
            return [
                .label("'\(Self.names[index])'"),
                DasaLordValue.graha(fromIndex: planet).map(DasaLordValue.graha) ?? .label("\(planet)"),
            ]
        }

        func children(for parent: Int) -> [Int] {
            guard let index = karakas.firstIndex(of: parent) else { return karakas }
            return Array(karakas[(index + 1)..<karakas.count]) + Array(karakas[0...index])
        }

        func expand(parent: Int, stack: [[DasaLordValue]], start: Double, years: Double, level: Int) -> Double {
            var cursor = start
            for child in children(for: parent) {
                let childYears = years * ((distances[child] ?? 0.0) / lifespan)
                let nextStack = stack + [pair(child)]
                if level >= depth {
                    rows.append(TupleDasaPeriod(
                        lords: nextStack,
                        startOffset: cursor,
                        durationYears: (childYears * 1_000.0).rounded() / 1_000.0
                    ))
                } else {
                    _ = expand(parent: child, stack: nextStack, start: cursor, years: childYears, level: level + 1)
                }
                cursor += childYears
            }
            return cursor
        }

        for karaka in karakas {
            let years = distances[karaka] ?? 0.0
            if depth == 1 {
                rows.append(TupleDasaPeriod(
                    lords: [pair(karaka)],
                    startOffset: offset,
                    durationYears: (years * 100.0).rounded() / 100.0
                ))
                offset += years
            } else {
                _ = expand(parent: karaka, stack: [pair(karaka)], start: offset, years: years, level: 2)
                offset += years
            }
        }
        return rows
    }

    private static let names = [
        "atma_karaka", "amatya_karaka", "bhratri_karaka", "maitri_karaka",
        "pitri_karaka", "putra_karaka", "jnaati_karaka", "data_karaka",
    ]

    private static func karakaIndices(from chart: RasiDasaChart) -> [Int] {
        chart.rows
            .compactMap { row -> (Int, Double)? in
                guard let index = row.graha.grahaIndex, (0...7).contains(index) else { return nil }
                let longitude = index == RasiDasaSupport.rahuId ? 30.0 - row.longitudeInSign : row.longitudeInSign
                return (index, longitude)
            }
            .sorted { $0.1 > $1.1 }
            .map(\.0)
    }
}

extension KarakaDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [KarakaDasaDefinition(id: .karaka(.karaka), domain: .karaka, entrypoint: .getDhasaAntardhasa, resultShape: .tupleLord)] } }
