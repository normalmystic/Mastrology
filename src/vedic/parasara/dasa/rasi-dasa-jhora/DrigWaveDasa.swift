//
// Drig Rāśi Daśā (PVR paper variant). The 12-sign Mahā sequence anchors on the
// 9th/10th/11th and appends each anchor's three rāśi-drishti aspected signs in a
// distance + lord tie-break order; Mahā durations are 7/8/9 by modality; the
// child order at every level is the paper antardasa order (seeded from the
// stronger of the parent and its 7th, stepping by modality). Single cycle.

import Foundation

struct DrigWaveDasa: RasiDasaTimelineSource {
    let h: Horoscope

    init(_ horoscope: Horoscope) { self.h = horoscope }

 // house._get_raasi_drishti — sign → 3 aspected signs.
    private static let raasiDrishti: [[Int]] = [
        [4, 7, 10], [3, 6, 9], [5, 8, 11], [1, 7, 10],
        [0, 6, 9], [2, 8, 11], [1, 4, 10], [0, 3, 9],
        [2, 5, 11], [1, 4, 7], [0, 3, 6], [2, 5, 8],
    ]

    func rasiPeriods() throws -> [RasiDasaPeriod] {

        let horoscope = h

        let options = dasaOptions
        let chart = try RasiDasaChart(horoscope: horoscope)
        let depth = options.depth.rawValue

        let lagna = chart.ascendantHouse
        var sequence: [Int] = []
        for offset in [8, 9, 10] {
            let anchor = (lagna + offset) % 12
            sequence.append(anchor)
            sequence.append(contentsOf: Self.paperOrderAspectedThree(chart: chart, anchor: anchor))
        }

        let segments = sequence.map { (sign: $0, years: Self.mahaYearsPaper($0)) }

        var childCache: [Int: [Int]] = [:]
        for rasi in 0..<12 { childCache[rasi] = Self.paperAntardhasaOrder(chart: chart, parentSign: rasi) }

        return RasiDasaWave.periods(
            topSegments: segments,
            childOrder: { childCache[$0] ?? [] },
            depth: depth
        )
    }

    private static func mahaYearsPaper(_ sign: Int) -> Double {
        if RasiDasaSupport.movableSigns.contains(sign) { return 7.0 }
        if RasiDasaSupport.fixedSigns.contains(sign) { return 8.0 }
        return 9.0
    }

 /// drig._paper_order_aspected_three.
    static func paperOrderAspectedThree(chart: RasiDasaChart, anchor: Int) -> [Int] {
        var uniq: [Int] = []
        for raw in raasiDrishti[anchor] {
            let value = mod12(raw)
            if !uniq.contains(value) { uniq.append(value) }
        }

        let zodiacal = RasiDasaSupport.fixedSigns.contains(anchor)
            || (RasiDasaSupport.dualSigns.contains(anchor) && RasiDasaSupport.oddSigns.contains(anchor))
        func dist(_ target: Int) -> Int {
            zodiacal ? distForward(anchor, target) : distBackward(anchor, target)
        }

 // Stable sort: tie-break on original index preserves order.
        let sorted = uniq.enumerated()
            .sorted { ($0.element == $1.element) ? false : (dist($0.element), $0.offset) < (dist($1.element), $1.offset) }
            .map(\.element)

        let anchorLord = chart.houseOwnerIndex(of: anchor, checkDuringDasa: true)

        var out: [Int] = []
        var index = 0
        while index < sorted.count {
            let d0 = dist(sorted[index])
            var group = [sorted[index]]
            var next = index + 1
            while next < sorted.count, dist(sorted[next]) == d0 {
                group.append(sorted[next])
                next += 1
            }

            if group.count == 1 {
                out.append(contentsOf: group)
            } else {
                let prevLord = out.last.map { chart.houseOwnerIndex(of: $0, checkDuringDasa: true) }
                var preferred: Int?
                if let prevLord {
                    preferred = group.first { chart.houseOwnerIndex(of: $0, checkDuringDasa: true) == prevLord }
                }
                if preferred == nil {
                    preferred = group.first { chart.houseOwnerIndex(of: $0, checkDuringDasa: true) == anchorLord }
                }
                if let preferred {
                    out.append(preferred)
                    out.append(contentsOf: group.filter { $0 != preferred })
                } else {
                    out.append(contentsOf: group)
                }
            }
            index = next
        }
        return out
    }

 /// drig._paper_antardhasa_order.
    static func paperAntardhasaOrder(chart: RasiDasaChart, parentSign: Int) -> [Int] {
        let opp = (parentSign + 6) % 12
        let seed = chart.strongerRasi(parentSign, opp)
        let direction = RasiDasaSupport.oddSigns.contains(parentSign) ? 1 : -1

        if RasiDasaSupport.movableSigns.contains(parentSign) {
            return (0..<12).map { mod12(seed + direction * $0) }
        }
        if RasiDasaSupport.fixedSigns.contains(parentSign) {
            let step = 5 * direction
            return (0..<12).map { mod12(seed + step * $0) }
        }
        let step3 = 3 * direction
        let bases = [seed, mod12(seed + 4), mod12(seed + 8)]
        var sequence: [Int] = []
        for base in bases {
            for i in 0..<4 { sequence.append(mod12(base + step3 * i)) }
        }
        return sequence
    }

    private static func distForward(_ a: Int, _ b: Int) -> Int {
        let d = mod12(b - a)
        return d == 0 ? 12 : d
    }

    private static func distBackward(_ a: Int, _ b: Int) -> Int {
        let d = mod12(a - b)
        return d == 0 ? 12 : d
    }

    private static func mod12(_ value: Int) -> Int { ((value % 12) + 12) % 12 }
}

extension DrigWaveDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [RasiDasaDefinition(id: .drig, entrypoint: .getDhasaAntardhasa, multiCycleCount: 2)] } }
