//
// Shoola Rāśi Daśā. Mahā seed = stronger of the house_index house (default 1st)
// vs its 7th; the Mahā progression runs forward through 12 signs, each 9 years.
// Antardasa (option 2) seeds from the stronger of the parent and its 7th, then
// runs forward through 12 signs. Single cycle.

import Foundation

struct ShoolaWaveDasa: RasiDasaTimelineSource {
    let h: Horoscope

    init(_ horoscope: Horoscope) { self.h = horoscope }

    func rasiPeriods() throws -> [RasiDasaPeriod] {

        let horoscope = h

        let options = dasaOptions
        let chart = try RasiDasaChart(horoscope: horoscope)
        let depth = options.depth.rawValue

        let asc = chart.ascendantHouse
        let base = asc // house_index = 1
        let seed = chart.strongerRasi(base, (base + 6) % 12)

        let progression = (0..<12).map { (seed + $0) % 12 }
        let segments = progression.map { (sign: $0, years: 9.0) }

        return RasiDasaWave.periods(
            topSegments: segments,
            childOrder: { Self.childOrder(chart: chart, parentSign: $0) },
            depth: depth
        )
    }

 /// antardhasa_seed_option == 2: stronger(parent, 7th), then forward 12.
    static func childOrder(chart: RasiDasaChart, parentSign: Int) -> [Int] {
        let seed = chart.strongerRasi(parentSign, (parentSign + 6) % 12)
        return (0..<12).map { (seed + $0) % 12 }
    }
}

extension ShoolaWaveDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [RasiDasaDefinition(id: .shoola, entrypoint: .getDhasaBhukthi)] } }
