//
// Navāṁśa Rāśi Daśā. Built on the D-9 chart. Seed = dhasa_adhipati_list[navamsa
// lagna sign]; the Mahā sequence is 12 forward (odd seed) or the reversed style
// (even seed); each Mahā is a fixed 9 years; child order at every level is 12
// signs forward from antardhasa_list[parent]. Single cycle.

import Foundation

struct NavamsaWaveDasa: RasiDasaTimelineSource {
    let h: Horoscope

    init(_ horoscope: Horoscope) { self.h = horoscope }

    private static let adhipatiList = [0, 4, 6, 10, 0, 4, 6, 10, 0, 4, 6, 10]
    private static let antardhasaList = [6, 0, 8, 10, 4, 8, 6, 0, 8, 10, 4, 8]
    private static let mahaYears = 9.0

    func rasiPeriods() throws -> [RasiDasaPeriod] {

        let horoscope = h

        let options = dasaOptions
        let chart = try RasiDasaChart(horoscope: horoscope, chart: .navamsa)
        let depth = options.depth.rawValue

        let navamsaLagna = chart.ascendantHouse
        let seed = Self.adhipatiList[navamsaLagna]

        let progression: [Int] = RasiDasaSupport.evenSigns.contains(seed)
            ? (0..<12).map { (((seed + 6 - $0) % 12) + 12) % 12 }
            : (0..<12).map { (seed + $0) % 12 }

        let segments = progression.map { (sign: $0, years: Self.mahaYears) }

        return RasiDasaWave.periods(
            topSegments: segments,
            childOrder: { Self.childOrder(parentSign: $0) },
            depth: depth
        )
    }

    static func childOrder(parentSign: Int) -> [Int] {
        let seed = antardhasaList[parentSign]
        return (0..<12).map { (seed + $0) % 12 }
    }
}

extension NavamsaWaveDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [RasiDasaDefinition(id: .navamsa, entrypoint: .getDhasaAntardhasa)] } }
