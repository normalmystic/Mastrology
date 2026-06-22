//
// Trikona Rāśi Daśā. Seed = strongest of the trines (1st/5th/9th); the 12-sign
// Mahā progression goes forward when the seed is odd and backward when even;
// Mahā durations reuse Narayana `_dhasa_duration`; the child order at every level
// is forward/backward by the parent sign's parity. Single cycle.

import Foundation

struct TrikonaWaveDasa: RasiDasaTimelineSource {
    let h: Horoscope

    init(_ horoscope: Horoscope) { self.h = horoscope }

    func rasiPeriods() throws -> [RasiDasaPeriod] {

        let horoscope = h

        let options = dasaOptions
        let chart = try RasiDasaChart(horoscope: horoscope)
        let depth = options.depth.rawValue

        let asc = chart.ascendantHouse
        let trines = [asc, (asc + 4) % 12, (asc + 8) % 12]
        let ds1 = chart.strongerRasi(trines[0], trines[1])
        let seed = chart.strongerRasi(ds1, trines[2])

        let progression = Self.run(from: seed, forward: RasiDasaSupport.oddSigns.contains(seed))
        let segments = progression.map {
            (sign: $0, years: Double(NarayanaWaveDasa.dhasaDuration(chart: chart, sign: $0)))
        }

        return RasiDasaWave.periods(
            topSegments: segments,
            childOrder: { Self.run(from: $0, forward: RasiDasaSupport.oddSigns.contains($0)) },
            depth: depth
        )
    }

    private static func run(from seed: Int, forward: Bool) -> [Int] {
        (0..<12).map { (((seed + (forward ? $0 : -$0)) % 12) + 12) % 12 }
    }
}

extension TrikonaWaveDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [RasiDasaDefinition(id: .trikona, entrypoint: .getDhasaAntardhasa)] } }
