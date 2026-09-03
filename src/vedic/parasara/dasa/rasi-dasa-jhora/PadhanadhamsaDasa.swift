
import Foundation

struct PadhanadhamsaDasa: RasiDasaTimelineSource {
    let h: Horoscope

    init(_ horoscope: Horoscope) { self.h = horoscope }

    func rasiPeriods() throws -> [RasiDasaPeriod] {

        let horoscope = h

        let options = dasaOptions
        let d1 = try RasiDasaChart(horoscope: horoscope)
        let d9KM = try RasiDasaChart(rows: Self.krishnaMishraNavamsaRows(from: d1.rows))
        let al = Self.arudhaLagna(in: d1)
        let alLord: Int
        if al == 7 {
            alLord = DasaLordValue.grahaIndex(FindStronger_JHora.strongerPlanet(from: d9KM.rows, .mars, .kethu)) ?? 2
        } else if al == 10 {
            alLord = DasaLordValue.grahaIndex(FindStronger_JHora.strongerPlanet(from: d9KM.rows, .saturn, .rahu)) ?? 6
        } else {
            alLord = d1.houseOwnerIndex(of: al)
        }
        let lordSign = d9KM.house(ofPlanet: alLord) ?? al
        let seed = d9KM.strongerRasi(lordSign, (lordSign + 6) % 12)
        let progression = Self.progression(from: seed)
        return Self.periods(chart: d9KM, topOrder: progression, depth: options.depth.rawValue)
    }

    private static func krishnaMishraNavamsaRows(from rows: [RasiChartRow]) -> [RasiChartRow] {
        rows.map { row in
            let sourceSign = row.signNumber - 1
            let part = Int(row.longitudeInSign / (30.0 / 9.0))
            let seedAndDirection: (seed: Int, direction: Int)
            switch sourceSign {
            case 0, 4, 8:
                seedAndDirection = (0, 1)
            case 3, 7, 11:
                seedAndDirection = (3, -1)
            case 6, 10, 2:
                seedAndDirection = (6, 1)
            default:
                seedAndDirection = (9, -1)
            }
            let sign = ((seedAndDirection.seed + seedAndDirection.direction * part) % 12 + 12) % 12
            return RasiChartRow(
                graha: row.graha,
                sign: ZodiacSign.Name(rawValue: sign + 1) ?? .Unknown,
                longitudeInSign: (row.longitudeInSign * 9.0).truncatingRemainder(dividingBy: 30.0)
            )
        }
    }

    private static func arudhaLagna(in chart: RasiDasaChart) -> Int {
        let houseSign = chart.ascendantHouse
        let lord = chart.houseOwnerIndex(of: houseSign)
        let lordSign = chart.house(ofPlanet: lord) ?? houseSign
        let signsBetween = RasiDasaSupport.countRasis(houseSign, lordSign)
        var arudha = (lordSign + signsBetween - 1) % 12
        let signsFromHouse = RasiDasaSupport.countRasis(houseSign, arudha) - 1
        if signsFromHouse == 0 || signsFromHouse == 6 {
            arudha = (arudha + 9) % 12
        }
        return arudha
    }

    private static func progression(from seed: Int) -> [Int] {
        let direction = RasiDasaSupport.oddSigns.contains(seed) ? 1 : -1
        if RasiDasaSupport.fixedSigns.contains(seed) {
            return (0..<12).map { ((seed + direction * $0 * 5) % 12 + 12) % 12 }
        }
        if RasiDasaSupport.movableSigns.contains(seed) {
            return (0..<12).map { ((seed + direction * $0) % 12 + 12) % 12 }
        }
        return [1, 4, 7, 10, 5, 8, 11, 2, 9, 12, 3, 6].map {
            ((seed + direction * ($0 - 1)) % 12 + 12) % 12
        }
    }

    private static func duration(chart: RasiDasaChart, sign: Int) -> Int {
        let lord = chart.houseOwnerIndex(of: sign)
        let lordSign = chart.house(ofPlanet: lord) ?? sign
        if lordSign == sign { return 12 }
        if lordSign == (sign + 6) % 12 { return 10 }
        return RasiDasaSupport.countRasis(sign, lordSign, direction: RasiDasaSupport.oddSigns.contains(sign) ? 1 : -1)
    }

    private static func periods(chart: RasiDasaChart, topOrder: [Int], depth: Int) -> [RasiDasaPeriod] {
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
            for child in Self.progression(from: stack.last ?? 0) {
                cursor = expand(stack: stack + [child], start: cursor, years: years / 12.0, level: level + 1)
            }
            return cursor
        }

        for sign in topOrder {
            let years = Double(Self.duration(chart: chart, sign: sign))
            offset = expand(stack: [sign], start: offset, years: years, level: 1)
        }
        return rows
    }
}

private extension RasiDasaChart {
    init(rows: [RasiChartRow]) {
        self.rows = rows
    }
}

extension PadhanadhamsaDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [RasiDasaDefinition(id: .padhanadhamsa, entrypoint: .getDhasaAntardhasa)] } }
