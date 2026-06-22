
import Foundation

struct ParyaayaDasa: RasiDasaTimelineSource {
    let h: Horoscope

    init(_ horoscope: Horoscope) { self.h = horoscope }

    func rasiPeriods() throws -> [RasiDasaPeriod] {

        let horoscope = h

        let options = dasaOptions
        let divisionalChart = options.divisionalChart == .rasi ? DivisionalChart.shashthamsa : options.divisionalChart
        let chart = try RasiDasaChart(horoscope: horoscope, chart: divisionalChart)
        let depth = options.depth.rawValue
        let scale = options.useTribhagiVariation ? (1.0 / 3.0) : 1.0
        let cycles = options.useTribhagiVariation ? 6 : 2

        let seed = (chart.ascendantHouse + divisionalChart.divisions - 1) % 12
        let (_, topOrder) = Self.lords(chart: chart, seed: seed)
        var rows: [RasiDasaPeriod] = []
        var offset = 0.0

        func expand(stack: [Int], start: Double, years: Double, level: Int) -> Double {
            if level >= depth {
                rows.append(RasiDasaPeriod(
                    lords: stack.map { ZodiacSign.Name(rawValue: $0 + 1) ?? .Unknown },
                    startOffset: start,
                    durationYears: years
                ))
                return start + years
            }
            let (_, children) = Self.lords(chart: chart, seed: stack.last ?? seed)
            var cursor = start
            for child in children {
                cursor = expand(stack: stack + [child], start: cursor, years: years / 12.0, level: level + 1)
            }
            return cursor
        }

        for _ in 0..<cycles {
            for sign in topOrder {
                let years = Double(Self.duration(chart: chart, sign: sign)) * scale
                offset = expand(stack: [sign], start: offset, years: years, level: 1)
            }
        }
        return rows
    }

    private static func lords(chart: RasiDasaChart, seed: Int) -> (Int, [Int]) {
        if RasiDasaSupport.dualSigns.contains(seed) {
            let trines = [seed, (seed + 4) % 12, (seed + 8) % 12]
            let strongest = chart.strongestRasi(in: trines)
            let signs = sequence(from: strongest, offsets: [1, 5, 9, 2, 6, 10, 3, 7, 11, 4, 8, 12])
            return (1, RasiDasaSupport.evenFootedSigns.contains(strongest) ? reverseSequence(from: strongest, offsets: [1, 5, 9, 2, 6, 10, 3, 7, 11, 4, 8, 12]) : signs)
        }

        if RasiDasaSupport.movableSigns.contains(seed) {
            let quadrants = [seed, (seed + 3) % 12, (seed + 6) % 12, (seed + 9) % 12]
            let strongest = chart.strongestRasi(in: quadrants)
            let offsets = [1, 4, 7, 10, 2, 5, 8, 11, 3, 6, 9, 12]
            let signs = sequence(from: strongest, offsets: offsets)
            return (2, RasiDasaSupport.evenFootedSigns.contains(strongest) ? reverseSequence(from: strongest, offsets: offsets) : signs)
        }

        let strongest = chart.strongerRasi(seed, (seed + 6) % 12)
        let offsets = [1, 7, 2, 8, 3, 9, 4, 10, 5, 11, 6, 12]
        let signs = sequence(from: strongest, offsets: offsets)
        return (3, RasiDasaSupport.evenFootedSigns.contains(strongest) ? reverseSequence(from: strongest, offsets: offsets) : signs)
    }

    private static func duration(chart: RasiDasaChart, sign: Int) -> Int {
        let lord = chart.houseOwnerIndex(of: sign)
        let lordHouse = chart.house(ofPlanet: lord) ?? sign
        return RasiDasaSupport.evenSigns.contains(sign)
            ? (sign + 13 - lordHouse) % 12
            : (lordHouse + 13 - sign) % 12
    }

    private static func sequence(from start: Int, offsets: [Int]) -> [Int] {
        offsets.map { (start + $0 - 1) % 12 }
    }

    private static func reverseSequence(from start: Int, offsets: [Int]) -> [Int] {
        offsets.map { (start - $0 + 13) % 12 }
    }
}

extension ParyaayaDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [RasiDasaDefinition(id: .paryaaya, entrypoint: .getDhasaAntardhasa, multiCycleCount: 2)] } }
