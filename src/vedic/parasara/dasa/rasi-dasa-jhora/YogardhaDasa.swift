
import Foundation

struct YogardhaDasa: RasiDasaTimelineSource {
    let h: Horoscope

    init(_ horoscope: Horoscope) { self.h = horoscope }

    func rasiPeriods() throws -> [RasiDasaPeriod] {

        let horoscope = h

        let options = dasaOptions
        let chart = try RasiDasaChart(
            horoscope: horoscope,
            chart: options.divisionalChart
        )
        let asc = chart.ascendantHouse
        let seed = chart.strongerRasi(asc, (asc + 6) % 12)
        let progression = RasiDasaSupport.evenSigns.contains(seed)
            ? (0..<12).map { (seed + 12 - $0) % 12 }
            : (0..<12).map { (seed + $0) % 12 }

        let levelOrders = Self.levelOrders(from: progression, depth: options.depth.rawValue)
        let segments = progression.map {
            (sign: $0, years: 0.5 * (Double(NarayanaWaveDasa.dhasaDuration(chart: chart, sign: $0)) + Double(Self.sthiraDuration($0))))
        }
        return Self.periods(
            topSegments: segments,
            levelOrders: levelOrders,
            depth: options.depth.rawValue
        )
    }

    private static func levelOrders(from first: [Int], depth: Int) -> [Int: [Int]] {
        var result = [1: first]
        guard depth > 1 else { return result }
        for level in 2...depth {
            let previous = result[level - 1] ?? first
            result[level] = Array(previous.dropFirst()) + [previous[0]]
        }
        return result
    }

    private static func sthiraDuration(_ sign: Int) -> Int {
        if RasiDasaSupport.movableSigns.contains(sign) { return 7 }
        if RasiDasaSupport.fixedSigns.contains(sign) { return 8 }
        return 9
    }

    private static func periods(
        topSegments: [(sign: Int, years: Double)],
        levelOrders: [Int: [Int]],
        depth: Int
    ) -> [RasiDasaPeriod] {
        let normalizedDepth = max(1, min(6, depth))
        var rows: [RasiDasaPeriod] = []
        var offset = 0.0

        func expand(stack: [Int], start: Double, years: Double, level: Int) -> Double {
            if level >= normalizedDepth {
                rows.append(RasiDasaPeriod(
                    lords: stack.map { ZodiacSign.Name(rawValue: $0 + 1) ?? .Unknown },
                    startOffset: start,
                    durationYears: years
                ))
                return start + years
            }
            var cursor = start
            let children = levelOrders[level + 1] ?? []
            for child in children {
                cursor = expand(stack: stack + [child], start: cursor, years: years / 12.0, level: level + 1)
            }
            return cursor
        }

        for segment in topSegments {
            offset = expand(stack: [segment.sign], start: offset, years: segment.years, level: 1)
        }
        return rows
    }
}

extension YogardhaDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [RasiDasaDefinition(id: .yogardha, entrypoint: .getDhasaAntardhasa)] } }
