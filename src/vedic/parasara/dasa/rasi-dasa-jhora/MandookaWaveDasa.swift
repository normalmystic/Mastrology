//
// Mandooka (K.N. Rao) Rāśi Daśā. Seed = stronger of Lagna vs 7th; the global
// 12-sign order comes from the `dhasa_order` table indexed by seed and a
// direction flag (even seed → reverse); Mahā durations use the K.N. Rao "lord
// distance" rule; child order rotates the global order to start at each parent.
// Single cycle.

import Foundation

struct MandookaWaveDasa: RasiDasaTimelineSource {
    let h: Horoscope

    init(_ horoscope: Horoscope) { self.h = horoscope }

    func rasiPeriods() throws -> [RasiDasaPeriod] {

        let horoscope = h

        let options = dasaOptions
        let chart = try RasiDasaChart(horoscope: horoscope)
        let depth = options.depth.rawValue

        let asc = chart.ascendantHouse
        let seed = chart.strongerRasi(asc, (asc + 6) % 12)
        let reverse = RasiDasaSupport.evenSigns.contains(seed)
        let globalOrder = Self.dhasaOrder[seed]?[reverse ? 1 : 0] ?? (0..<12).map { (seed + $0) % 12 }

        let segments = globalOrder.map {
            (sign: $0, years: Double(Self.knRaoDuration(chart: chart, sign: $0)))
        }

        return RasiDasaWave.periods(
            topSegments: segments,
            childOrder: { Self.rotate(globalOrder, toStartAt: $0) },
            depth: depth
        )
    }

 /// _dhasa_duration_kn_rao: standard lord distance, with conjunction/7th rules.
    static func knRaoDuration(chart: RasiDasaChart, sign: Int) -> Int {
        let lord = RasiDasaSupport.standardHouseOwners[sign]
        let houseOfLord = chart.house(ofPlanet: lord) ?? sign
        var period = RasiDasaSupport.evenSigns.contains(sign)
            ? mod12(sign - houseOfLord + 1)
            : mod12(houseOfLord - sign + 1)
        if houseOfLord == sign { period = 12 }
        if houseOfLord == (sign + 6) % 12 { period = 10 }
        return period
    }

    private static func rotate(_ order: [Int], toStartAt sign: Int) -> [Int] {
        guard let index = order.firstIndex(of: sign) else { return order }
        return (0..<12).map { order[(index + $0) % 12] }
    }

    private static func mod12(_ value: Int) -> Int { ((value % 12) + 12) % 12 }

 // mandooka.dhasa_order — seed sign → (forward order, reverse order).
    static let dhasaOrder: [Int: [[Int]]] = [
        0: [[0, 3, 6, 9, 2, 5, 8, 11, 1, 4, 7, 10], [0, 9, 6, 3, 2, 11, 8, 5, 1, 10, 7, 4]],
        3: [[3, 6, 9, 0, 2, 5, 8, 11, 1, 4, 7, 10], [3, 0, 9, 6, 2, 11, 8, 5, 1, 10, 7, 4]],
        6: [[6, 9, 0, 3, 2, 5, 8, 11, 1, 4, 7, 10], [6, 3, 0, 9, 2, 11, 8, 5, 1, 10, 7, 4]],
        9: [[9, 0, 3, 6, 2, 5, 8, 11, 1, 4, 7, 10], [9, 6, 3, 0, 2, 11, 8, 5, 1, 10, 7, 4]],
        2: [[2, 5, 8, 11, 1, 4, 7, 10, 0, 3, 6, 9], [2, 11, 8, 5, 1, 10, 7, 4, 0, 9, 6, 3]],
        5: [[5, 8, 11, 2, 1, 4, 7, 10, 0, 3, 6, 9], [5, 2, 11, 8, 1, 10, 7, 4, 0, 9, 6, 3]],
        8: [[8, 11, 2, 5, 1, 4, 7, 10, 0, 3, 6, 9], [8, 5, 2, 11, 1, 10, 7, 4, 0, 9, 6, 3]],
        11: [[11, 2, 5, 8, 1, 4, 7, 10, 0, 3, 6, 9], [11, 8, 5, 2, 1, 10, 7, 4, 0, 9, 6, 3]],
        1: [[1, 4, 7, 10, 0, 3, 6, 9, 2, 5, 8, 11], [1, 10, 7, 4, 0, 9, 6, 3, 2, 11, 8, 5]],
        4: [[4, 7, 10, 1, 0, 3, 6, 9, 2, 5, 8, 11], [4, 1, 10, 7, 0, 9, 6, 3, 2, 11, 8, 5]],
        7: [[7, 10, 1, 4, 0, 3, 6, 9, 2, 5, 8, 11], [7, 4, 1, 10, 0, 9, 6, 3, 2, 11, 8, 5]],
        10: [[10, 1, 4, 7, 0, 3, 6, 9, 2, 5, 8, 11], [10, 7, 4, 1, 0, 9, 6, 3, 2, 11, 8, 5]],
    ]
}

extension MandookaWaveDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [RasiDasaDefinition(id: .mandooka, entrypoint: .getDhasaAntardhasa)] } }
