
import Foundation

struct RaashiyankaDasa: RasiDasaTimelineSource {
    let h: Horoscope

    init(_ horoscope: Horoscope) { self.h = horoscope }

    func rasiPeriods() throws -> [RasiDasaPeriod] {

        let horoscope = h

        let options = dasaOptions
        let chart = try RasiDasaChart(
            horoscope: horoscope,
            chart: options.divisionalChart
        )
        let navamsa = try RasiDasaChart(horoscope: horoscope, chart: .navamsa)
        let progression = Self.progression(
            chart: chart,
            navamsa: navamsa,
            method: options.raashiyankaProgressionMethod
        )
        let durations = Dictionary(uniqueKeysWithValues: (0..<12).map {
            ($0, Double(Self.duration(chart: chart, sign: $0, method: options.raashiyankaDurationMethod)))
        })

        return Self.periods(
            progression: progression,
            durations: durations,
            split: options.raashiyankaSublevelSplit,
            depth: options.depth.rawValue
        )
    }

    private static func progression(
        chart: RasiDasaChart,
        navamsa: RasiDasaChart,
        method: VedicCalculationOptions.DasaCalcOptions.RaashiyankaProgressionMethod
    ) -> [Int] {
        let asc = chart.ascendantHouse
        let lord = RasiDasaSupport.standardHouseOwners[asc]
        let lordNavamsa = navamsa.house(ofPlanet: lord) ?? asc
        let seed: Int
        switch method {
        case .taraChandShastri:
            seed = lordNavamsa
        case .ganeshDuttPathak:
            let lordD1 = chart.house(ofPlanet: lord) ?? asc
            seed = chart.strongerRasi(asc, lordD1) == asc ? navamsa.ascendantHouse : lordNavamsa
        }
        return (0..<12).map { (seed + $0) % 12 }
    }

    private static func duration(
        chart: RasiDasaChart,
        sign: Int,
        method: VedicCalculationOptions.DasaCalcOptions.RaashiyankaDurationMethod
    ) -> Int {
        switch method {
        case .knRao:
            let lord = RasiDasaSupport.standardHouseOwners[sign]
            let lordHouse = chart.house(ofPlanet: lord) ?? sign
            if lordHouse == sign { return 12 }
            if lordHouse == (sign + 6) % 12 { return 10 }
            let years = RasiDasaSupport.evenSigns.contains(sign)
                ? (sign - lordHouse + 1 + 12) % 12
                : (lordHouse - sign + 1 + 12) % 12
            return years == 0 ? 12 : years
        case .sanjayRath:
            if RasiDasaSupport.movableSigns.contains(sign) { return 7 }
            if RasiDasaSupport.fixedSigns.contains(sign) { return 8 }
            return 9
        case .reference:
            let lord = chart.houseOwnerIndex(of: sign)
            let lordHouse = chart.house(ofPlanet: lord) ?? sign
            var years = RasiDasaSupport.evenSigns.contains(sign)
                ? (sign - lordHouse + 1 + 12) % 12
                : (lordHouse - sign + 1 + 12) % 12
            let strength = FindStronger_JHora.houseStrength(planet: lord, sign: lordHouse)
            if years <= 0 || strength == 5 {
                years = 12
            }
            if lordHouse == (sign + 6) % 12 {
                years = 10
            }
            return years
        }
    }

    private static func periods(
        progression: [Int],
        durations: [Int: Double],
        split: VedicCalculationOptions.DasaCalcOptions.RaashiyankaSublevelSplit,
        depth: Int
    ) -> [RasiDasaPeriod] {
        let normalizedDepth = max(1, min(6, depth))
        var rows: [RasiDasaPeriod] = []
        var offset = 0.0

        func rotate(toStartAt sign: Int) -> [Int] {
            guard let index = progression.firstIndex(of: sign) else { return progression }
            return (0..<12).map { progression[(index + $0) % 12] }
        }

        func childYears(parentYears: Double, signs: [Int]) -> [Double] {
            switch split {
            case .equal:
                return Array(repeating: parentYears / 12.0, count: 12)
            case .proportional:
                let raw = signs.map { durations[$0] ?? 0.0 }
                let total = raw.reduce(0.0, +)
                return total > 0 ? raw.map { parentYears * $0 / total } : Array(repeating: parentYears / 12.0, count: 12)
            }
        }

        func expand(stack: [Int], start: Double, years: Double, level: Int) -> Double {
            if level >= normalizedDepth {
                rows.append(RasiDasaPeriod(
                    lords: stack.map { ZodiacSign.Name(rawValue: $0 + 1) ?? .Unknown },
                    startOffset: start,
                    durationYears: years
                ))
                return start + years
            }
            let signs = rotate(toStartAt: stack.last ?? progression[0])
            let yearsByChild = childYears(parentYears: years, signs: signs)
            var cursor = start
            for (sign, childDuration) in zip(signs, yearsByChild) {
                cursor = expand(stack: stack + [sign], start: cursor, years: childDuration, level: level + 1)
            }
            return cursor
        }

        for sign in progression {
            offset = expand(stack: [sign], start: offset, years: durations[sign] ?? 0.0, level: 1)
        }
        return rows
    }
}

extension RaashiyankaDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [RasiDasaDefinition(id: .raashiyanka, entrypoint: .getDhasaBhukthi)] } }
