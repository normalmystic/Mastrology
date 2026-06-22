
import Foundation

struct SthiraDasa: RasiDasaTimelineSource {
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
        let progression = (0..<12).map { (seed + $0) % 12 }
        let segments = progression.map { (sign: $0, years: Double(Self.duration(of: $0))) }

        return RasiDasaWave.periods(
            topSegments: segments,
            childOrder: { parent in (0..<12).map { (parent + $0) % 12 } },
            depth: options.depth.rawValue
        )
    }

    private static func duration(of sign: Int) -> Int {
        if RasiDasaSupport.movableSigns.contains(sign) { return 7 }
        if RasiDasaSupport.fixedSigns.contains(sign) { return 8 }
        return 9
    }
}

extension SthiraDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [RasiDasaDefinition(id: .sthira, entrypoint: .getDhasaAntardhasa)] } }
