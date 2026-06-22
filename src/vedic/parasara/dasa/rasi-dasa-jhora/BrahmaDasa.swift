
import Foundation

struct BrahmaDasa: RasiDasaTimelineSource {
    let h: Horoscope

    init(_ horoscope: Horoscope) { self.h = horoscope }

    func rasiPeriods() throws -> [RasiDasaPeriod] {

        let horoscope = h

        let options = dasaOptions
        let chart = try RasiDasaChart(
            horoscope: horoscope,
            chart: options.divisionalChart
        )
        let brahma = FindStronger_JHora.brahmaGraha(from: chart.rows)
            .flatMap { DasaLordValue.grahaIndex($0) }
        let seed = brahma.flatMap { chart.house(ofPlanet: $0) } ?? chart.ascendantHouse
        let progression = RasiDasaSupport.evenSigns.contains(seed)
            ? (0..<12).map { (seed + 18 - $0) % 12 }
            : (0..<12).map { (seed + $0) % 12 }
        let segments = progression.map { (sign: $0, years: Double(Self.duration(chart: chart, sign: $0))) }

        return RasiDasaWave.periods(
            topSegments: segments,
            childOrder: { parent in (0..<12).map { (parent + $0) % 12 } },
            depth: options.depth.rawValue
        )
    }

    private static func duration(chart: RasiDasaChart, sign: Int) -> Int {
        let lordOfSixth = chart.houseOwnerIndex(of: (sign + 5) % 12)
        let lordHouse = chart.house(ofPlanet: lordOfSixth) ?? sign
        var years = RasiDasaSupport.evenSigns.contains(sign)
            ? (sign + 13 - lordHouse) % 12
            : (lordHouse + 13 - sign) % 12
        years -= 1

        if lordHouse == sign {
            years = 0
        } else {
            let strength = FindStronger_JHora.houseStrength(planet: lordOfSixth, sign: lordHouse)
            if strength == FindStronger_JHora.debilitatedNeecham {
                years -= 1
            } else if strength == FindStronger_JHora.exaltedUccham {
                years += 1
            }
        }
        return years
    }
}

extension BrahmaDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [RasiDasaDefinition(id: .brahma, entrypoint: .getDhasaAntardhasa)] } }
