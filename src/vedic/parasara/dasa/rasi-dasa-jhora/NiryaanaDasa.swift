//
// Niryaana Shoola Rāśi Daśā. Seed = stronger of 2nd vs 8th; Mahā progression
// runs forward (odd seed) or backward (even seed); Mahā durations are 7/8/9 by
// modality (movable/fixed/dual → 7/8/9, here mapped as fixed 8, dual 9, else 7).
// A complement cycle follows with md2 = round(12 − basis, 2). The child order at
// every level is the Narayana antardasa order.

import Foundation

struct NiryaanaDasa: RasiDasaTimelineSource {
    let h: Horoscope

    init(_ horoscope: Horoscope) { self.h = horoscope }

    func rasiPeriods() throws -> [RasiDasaPeriod] {

        let horoscope = h

        let options = dasaOptions
        let chart = try RasiDasaChart(horoscope: horoscope)
        let depth = options.depth.rawValue

        let asc = chart.ascendantHouse
        let seed = chart.strongerRasi((asc + 1) % 12, (asc + 7) % 12)

        let direction = RasiDasaSupport.evenSigns.contains(seed) ? -1 : 1
        let progression = (0..<12).map { (((seed + direction * $0) % 12) + 12) % 12 }

        var segments: [(sign: Int, years: Double)] = []
        for lord in progression { segments.append((lord, Self.mahaYears(lord))) }
        for lord in progression {
            let mdYears = Self.mahaYears(lord)
            let basis = depth == 1 ? mdYears : mdYears / 12.0
            let md2 = max(0.0, (((12.0 - basis) * 100.0).rounded()) / 100.0)
            segments.append((lord, md2))
        }

        var antarCache: [Int: [Int]] = [:]
        for rasi in 0..<12 { antarCache[rasi] = NarayanaWaveDasa.antardhasaOrder(chart: chart, dhasaRasi: rasi) }

        return RasiDasaWave.periods(
            topSegments: segments,
            childOrder: { antarCache[$0] ?? [] },
            depth: depth
        )
    }

    private static func mahaYears(_ sign: Int) -> Double {
        if RasiDasaSupport.fixedSigns.contains(sign) { return 8.0 }
        if RasiDasaSupport.dualSigns.contains(sign) { return 9.0 }
        return 7.0
    }
}

extension NiryaanaDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [RasiDasaDefinition(id: .niryaana, entrypoint: .getDhasaBhukthi, multiCycleCount: 2)] } }
