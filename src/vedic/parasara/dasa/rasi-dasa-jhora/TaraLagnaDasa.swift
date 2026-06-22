
import Foundation

struct TaraLagnaDasa: RasiDasaTimelineSource {
    let h: Horoscope

    init(_ horoscope: Horoscope) { self.h = horoscope }

    func rasiPeriods() throws -> [RasiDasaPeriod] {

        let horoscope = h

        let options = dasaOptions
        let chart = try RasiDasaChart(
            horoscope: horoscope,
            chart: options.divisionalChart
        )
        guard let moonLongitude = chart.absoluteLongitude(ofPlanet: RasiDasaSupport.moonId) else { return [] }
        let twelfth = Int((moonLongitude.truncatingRemainder(dividingBy: 360.0)
            .truncatingRemainder(dividingBy: 360.0 / 27.0)) / ((360.0 / 27.0) / 12.0))
        let seed = (chart.ascendantHouse + twelfth) % 12
        let progression = RasiDasaSupport.evenSigns.contains(seed)
            ? (0..<12).map { (seed + 12 - $0) % 12 }
            : (0..<12).map { (seed + $0) % 12 }

        let akPlanet = chart.charaKarakaIndices.first ?? 0
        let akSign = chart.house(ofPlanet: akPlanet) ?? chart.ascendantHouse
        let childOrder = [1, 5, 7, 10].contains(akSign)
            ? (0..<12).map { (akSign + 12 - $0) % 12 }
            : (0..<12).map { (akSign + $0) % 12 }

        return RasiDasaWave.periods(
            topSegments: progression.map { (sign: $0, years: 9.0) },
            childOrder: { _ in childOrder },
            depth: options.depth.rawValue
        )
    }
}

extension TaraLagnaDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [RasiDasaDefinition(id: .taraLagna, entrypoint: .getDhasaAntardhasa)] } }
