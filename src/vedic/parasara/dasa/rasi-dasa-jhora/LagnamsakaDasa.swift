
import Foundation

struct LagnamsakaDasa: RasiDasaTimelineSource {
    let h: Horoscope

    init(_ horoscope: Horoscope) { self.h = horoscope }

    func rasiPeriods() throws -> [RasiDasaPeriod] {

        let horoscope = h

        let options = dasaOptions
        let seedChart = try RasiDasaChart(horoscope: horoscope, chart: .navamsa)
        let chart = try RasiDasaChart(
            horoscope: horoscope,
            chart: options.divisionalChart
        )
        let seed = seedChart.ascendantHouse

        var progression = NarayanaWaveDasa.normalProgression[seed]
        if chart.house(ofPlanet: RasiDasaSupport.ketuId) == seed {
            progression = NarayanaWaveDasa.ketuProgression[seed]
        } else if chart.house(ofPlanet: RasiDasaSupport.saturnId) == seed {
            progression = NarayanaWaveDasa.saturnProgression[seed]
        }

        let cycle1 = progression.map { Double(NarayanaWaveDasa.dhasaDuration(chart: chart, sign: $0)) }
        var segments: [(sign: Int, years: Double)] = []
        for (index, lord) in progression.enumerated() {
            segments.append((lord, cycle1[index]))
        }
        for (index, lord) in progression.enumerated() {
            segments.append((lord, max(0.0, 12.0 - cycle1[index])))
        }

        var antarCache: [Int: [Int]] = [:]
        for rasi in 0..<12 { antarCache[rasi] = NarayanaWaveDasa.antardhasaOrder(chart: chart, dhasaRasi: rasi) }

        return RasiDasaWave.periods(
            topSegments: segments,
            childOrder: { antarCache[$0] ?? [] },
            depth: options.depth.rawValue
        )
    }
}

extension LagnamsakaDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [RasiDasaDefinition(id: .lagnamsaka, entrypoint: .getDhasaAntardhasa, multiCycleCount: 2)] } }
