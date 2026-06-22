//
// Sudasa (Sree-lagna kendraadhi) Rāśi Daśā. Seed = Sree-lagna sign; the Mahā
// progression visits the kendras of the first three houses (direction by parity
// with Saturn/Ketu exceptions); Mahā durations follow Narayana `_dhasa_duration`
// with the first Mahā scaled by the fraction of the Sree-lagna sign still to
// elapse; a complement cycle (12 − dur/12^(depth−1)) follows. Child order uses
// the antardhasa_option=2 seed (stronger of parent and 7th).

import Foundation

struct SudasaDasa: RasiDasaTimelineSource {
    let h: Horoscope

    init(_ horoscope: Horoscope) { self.h = horoscope }

 // kendras()[:3] flattened (1-based) → offsets (k - 1).
    private static let kendraOffsets = [0, 3, 6, 9, 1, 4, 7, 10, 2, 5, 8, 11]

    func rasiPeriods() throws -> [RasiDasaPeriod] {

        let horoscope = h

        let options = dasaOptions
        let chart = try RasiDasaChart(horoscope: horoscope)
        let depth = options.depth.rawValue

        let (slHouse, slLongitude) = Self.sreeLagna(chart: chart)
        let slFractionLeft = (30.0 - slLongitude) / 30.0

        var direction = RasiDasaSupport.oddSigns.contains(slHouse) ? 1 : -1
        if chart.house(ofPlanet: RasiDasaSupport.saturnId) == slHouse {
            direction = 1
        } else if chart.house(ofPlanet: RasiDasaSupport.ketuId) == slHouse {
            direction *= -1
        }

        let progression = Self.kendraOffsets.map { Self.mod12(slHouse + direction * $0) }
        let durations = progression.map { Double(NarayanaWaveDasa.dhasaDuration(chart: chart, sign: $0)) }

        let depthDivisor = pow(12.0, Double(depth - 1))

        var segments: [(sign: Int, years: Double)] = []
        for (index, lord) in progression.enumerated() {
            let years = index == 0 ? durations[index] * slFractionLeft : durations[index]
            segments.append((lord, years))
        }
        for (index, lord) in progression.enumerated() {
            let basis = durations[index] / depthDivisor
            let md2 = 12.0 - basis
            if md2 <= 0 { continue }
            segments.append((lord, md2))
        }

        var childCache: [Int: [Int]] = [:]
        for rasi in 0..<12 { childCache[rasi] = Self.childOrderOption2(chart: chart, parentSign: rasi) }

        return RasiDasaWave.periods(
            topSegments: segments,
            childOrder: { childCache[$0] ?? [] },
            depth: depth
        )
    }

 /// sudasa._antardhasa(..., antardhasa_option=2).
    static func childOrderOption2(chart: RasiDasaChart, parentSign: Int) -> [Int] {
        let seed = chart.strongerRasi(parentSign, (parentSign + 6) % 12)
        let direction = RasiDasaSupport.evenSigns.contains(seed) ? 1 : -1
        return (0..<12).map { mod12(seed + direction * $0) }
    }

 /// drik.sree_lagna for the rasi (D-1) chart → (sign 0…11, longitude in sign).
    static func sreeLagna(chart: RasiDasaChart) -> (house: Int, longitude: Double) {
        let ascLong = chart.ascendantLongitude ?? 0.0
        let moonLong = chart.absoluteLongitude(ofPlanet: 1) ?? 0.0
        let oneStar = 360.0 / 27.0
        let remainder = moonLong.truncatingRemainder(dividingBy: oneStar)
        let sreeLong = ascLong + remainder * 27.0
        var normalized = sreeLong.truncatingRemainder(dividingBy: 360.0)
        if normalized < 0 { normalized += 360.0 }

        var house = Int(normalized / 30.0)
        var longitude = normalized - Double(house) * 30.0
        let oneArcSecond = 1.0 / 3600.0
        if Int(longitude + oneArcSecond) == 30 {
            longitude = 0.0
            house = (house + 1) % 12
        }
        return (house, longitude)
    }

    private static func mod12(_ value: Int) -> Int { ((value % 12) + 12) % 12 }
}

extension SudasaDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [RasiDasaDefinition(id: .sudasa, entrypoint: .getDhasaBhukthi, multiCycleCount: 2)] } }
