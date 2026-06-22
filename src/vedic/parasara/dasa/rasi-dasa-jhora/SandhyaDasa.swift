
import Foundation

struct SandhyaDasa: RasiDasaTimelineSource {
    enum Variant: Sendable {
        case sandhya
        case pachaka
    }

    let h: Horoscope
    let definition: any DasaDefinition
    private let variant: Variant

    init(_ horoscope: Horoscope, variant: Variant = .sandhya, definition: (any DasaDefinition)? = nil) {
        self.h = horoscope
        self.definition = definition ?? Self.definitions[0]
        self.variant = variant
    }

    func rasiPeriods() throws -> [RasiDasaPeriod] {

        let horoscope = h

        let options = dasaOptions
        let chart = try RasiDasaChart(
            horoscope: horoscope,
            chart: options.divisionalChart
        )
        let progression = (0..<12).map { (chart.ascendantHouse + $0) % 12 }
        let segments = progression.map { (sign: $0, years: 10.0) }
        return Self.periods(
            topSegments: segments,
            childWeights: childWeights,
            depth: options.depth.rawValue
        )
    }

    private var childWeights: [Double] {
        switch variant {
        case .sandhya:
            return Array(repeating: 1.0, count: 12)
        case .pachaka:
            return [60.0 / 31.0, 30.0 / 31.0, 30.0 / 31.0, 30.0 / 31.0]
                + Array(repeating: 20.0 / 31.0, count: 8)
        }
    }

    private static func periods(
        topSegments: [(sign: Int, years: Double)],
        childWeights: [Double],
        depth: Int
    ) -> [RasiDasaPeriod] {
        let normalizedDepth = max(1, min(6, depth))
        let totalWeight = childWeights.reduce(0.0, +)
        var rows: [RasiDasaPeriod] = []
        var offset = 0.0

        func expand(_ stack: [Int], _ start: Double, _ years: Double, _ level: Int) -> Double {
            if level >= normalizedDepth {
                rows.append(RasiDasaPeriod(
                    lords: stack.map { ZodiacSign.Name(rawValue: $0 + 1) ?? .Unknown },
                    startOffset: start,
                    durationYears: years
                ))
                return start + years
            }

            let parent = stack.last ?? 0
            var cursor = start
            for index in 0..<12 {
                let child = (parent + index) % 12
                let childYears = totalWeight > 0
                    ? years * childWeights[index] / totalWeight
                    : years / 12.0
                cursor = expand(stack + [child], cursor, childYears, level + 1)
            }
            return cursor
        }

        for segment in topSegments {
            offset = expand([segment.sign], offset, segment.years, 1)
        }
        return rows
    }
}

extension SandhyaDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [RasiDasaDefinition(id: .sandhya, entrypoint: .getDhasaAntardhasa), RasiDasaDefinition(id: .pachaka, entrypoint: .getDhasaAntardhasa)] } }
