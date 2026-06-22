
import Foundation

struct ChathurvidhaUttharaDasa: RasiDasaTimelineSource {
    enum Method: Sendable {
        case lagna
        case kendra
        case trikona
        case dasha
    }

    let h: Horoscope
    let definition: any DasaDefinition
    private let method: Method

    init(_ horoscope: Horoscope, method: Method, definition: (any DasaDefinition)? = nil) {
        self.h = horoscope
        self.definition = definition ?? Self.definitions[0]
        self.method = method
    }

    func rasiPeriods() throws -> [RasiDasaPeriod] {

        let horoscope = h

        let options = dasaOptions
        let chart = try RasiDasaChart(
            horoscope: horoscope,
            chart: options.divisionalChart
        )
        let seed = seed(in: chart)
        return Self.periods(
            seed: seed,
            totalYears: 78.0,
            depth: options.depth.rawValue
        )
    }

    private func seed(in chart: RasiDasaChart) -> Int {
        let asc = chart.ascendantHouse
        switch method {
        case .lagna:
            return asc
        case .kendra:
            return chart.strongestRasi(in: [asc, (asc + 3) % 12, (asc + 6) % 12, (asc + 9) % 12])
        case .trikona:
            return chart.strongestRasi(in: [asc, (asc + 4) % 12, (asc + 8) % 12])
        case .dasha:
            return chart.strongestRasi(in: (0..<12).map { (asc + $0) % 12 })
        }
    }

    private static func periods(seed: Int, totalYears: Double, depth: Int) -> [RasiDasaPeriod] {
        let normalizedDepth = max(1, min(6, depth))
        var rows: [RasiDasaPeriod] = []

        func expand(seed: Int, start: Double, years: Double, level: Int, stack: [Int]) -> Double {
            var cursor = start
            for index in 0..<12 {
                let sign = (seed + index) % 12
                let childYears = years * Double(index + 1) / 78.0
                let path = stack + [sign]
                if level >= normalizedDepth {
                    rows.append(RasiDasaPeriod(
                        lords: path.map { ZodiacSign.Name(rawValue: $0 + 1) ?? .Unknown },
                        startOffset: cursor,
                        durationYears: childYears
                    ))
                    cursor += childYears
                } else {
                    cursor = expand(seed: sign, start: cursor, years: childYears, level: level + 1, stack: path)
                }
            }
            return cursor
        }

        _ = expand(seed: seed, start: 0.0, years: totalYears, level: 1, stack: [])
        return rows
    }
}

extension ChathurvidhaUttharaDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [RasiDasaDefinition(id: .chathurvidhaLagnaUtthara, entrypoint: .getDhasaAntardhasa), RasiDasaDefinition(id: .chathurvidhaKendraUtthara, entrypoint: .getDhasaAntardhasa), RasiDasaDefinition(id: .chathurvidhaTrikonaUtthara, entrypoint: .getDhasaAntardhasa), RasiDasaDefinition(id: .chathurvidhaDashaUtthara, entrypoint: .getDhasaAntardhasa)] } }
