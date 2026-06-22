//
// Chara (K.N. Rao) Rāśi Daśā. Mahā progression runs forward from Lagna, or in
// reverse when the 9th house is even-footed; Mahā durations follow the Narayana
// `_dhasa_duration` rule (standard lord). With antardhasa_method = 2 the child
// order is the full Mahā progression at every level. Single cycle.

import Foundation

struct CharaWaveDasa: RasiDasaTimelineSource {
    let h: Horoscope

    init(_ horoscope: Horoscope) { self.h = horoscope }

    func rasiPeriods() throws -> [RasiDasaPeriod] {

        let horoscope = h

        let options = dasaOptions
        let chart = try RasiDasaChart(horoscope: horoscope)
        let depth = options.depth.rawValue

        let asc = chart.ascendantHouse
        let ninth = (asc + 8) % 12
        let progression: [Int] = RasiDasaSupport.evenFootedSigns.contains(ninth)
            ? (0..<12).map { (((asc + 12 - $0) % 12) + 12) % 12 }
            : (0..<12).map { (asc + $0) % 12 }

        let segments = progression.map {
            (sign: $0, years: Double(NarayanaWaveDasa.dhasaDuration(chart: chart, sign: $0)))
        }

        return RasiDasaWave.periods(
            topSegments: segments,
            childOrder: { _ in progression },
            depth: depth
        )
    }
}

extension CharaWaveDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [RasiDasaDefinition(id: .chara, entrypoint: .getDhasaAntardhasa)] } }
