//
// Kendraadhi Rāśi Daśā. Seed = stronger of (Lagna|Atmakaraka) vs its 7th; the
// 12-sign Mahā progression visits the kendras of the first three houses; Mahā
// durations reuse Narayana `_dhasa_duration`; a complement (12 − dur) cycle
// follows; antardasa order runs forward/backward from each parent sign with the
// Saturn/Ketu exceptions.

import Foundation

struct KendradhiDasa: RasiDasaTimelineSource {
    enum Variant: Sendable {
        case lagna
        case karaka(index: Int)
    }

    let h: Horoscope
    let definition: any DasaDefinition
    private let variant: Variant

    init(_ horoscope: Horoscope, variant: Variant, definition: (any DasaDefinition)? = nil) {
        self.h = horoscope
        self.definition = definition ?? Self.definitions[0]
        self.variant = variant
    }

 // kendras()[:3] flattened (1-based) → offsets (k - 1).
    private static let kendraOffsets = [0, 3, 6, 9, 1, 4, 7, 10, 2, 5, 8, 11]

    func rasiPeriods() throws -> [RasiDasaPeriod] {

        let horoscope = h

        let options = dasaOptions
        let chart = try RasiDasaChart(horoscope: horoscope)
        let depth = options.depth.rawValue

        let seedBase: Int
        switch variant {
        case .lagna:
            seedBase = chart.ascendantHouse
        case .karaka(let index):
            let karakas = chart.charaKarakaIndices
            let safeIndex = (1...8).contains(index) ? index : 1
            let planet = karakas.indices.contains(safeIndex - 1) ? karakas[safeIndex - 1] : 0
            seedBase = chart.house(ofPlanet: planet) ?? chart.ascendantHouse
        }
        let seed = chart.strongerRasi(seedBase, (seedBase + 6) % 12)

        let direction: Int
        if chart.house(ofPlanet: RasiDasaSupport.saturnId) == seed {
            direction = 1
        } else if chart.house(ofPlanet: RasiDasaSupport.ketuId) == seed {
            direction = -1
        } else if RasiDasaSupport.oddSigns.contains(seed) {
            direction = 1
        } else {
            direction = -1
        }

        let progression = Self.kendraOffsets.map { Self.mod12(seed + direction * $0) }
        let cycle1 = progression.map { Double(NarayanaWaveDasa.dhasaDuration(chart: chart, sign: $0)) }

        var segments: [(sign: Int, years: Double)] = []
        for (index, lord) in progression.enumerated() { segments.append((lord, cycle1[index])) }
        for (index, lord) in progression.enumerated() { segments.append((lord, max(0.0, 12.0 - cycle1[index]))) }

        var childCache: [Int: [Int]] = [:]
        for rasi in 0..<12 { childCache[rasi] = Self.childOrder(chart: chart, parentSign: rasi) }

        return RasiDasaWave.periods(
            topSegments: segments,
            childOrder: { childCache[$0] ?? [] },
            depth: depth
        )
    }

 /// kendradhi_rasi._antardhasa(parent_sign, p_to_h).
    static func childOrder(chart: RasiDasaChart, parentSign: Int) -> [Int] {
        var direction = -1
        if chart.house(ofPlanet: RasiDasaSupport.saturnId) == parentSign || RasiDasaSupport.oddSigns.contains(parentSign) {
            direction = 1
        }
        if chart.house(ofPlanet: RasiDasaSupport.ketuId) == parentSign { direction *= -1 }
        return (0..<12).map { mod12(parentSign + direction * $0) }
    }

    private static func mod12(_ value: Int) -> Int { ((value % 12) + 12) % 12 }
}

extension KendradhiDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [RasiDasaDefinition(id: .lagnaKendraadhi, entrypoint: .lagnaKendradhiRasiDhasa, multiCycleCount: 2), RasiDasaDefinition(id: .karakaKendraadhi, entrypoint: .karakaKendradhiRasiDhasa, multiCycleCount: 2)] } }
