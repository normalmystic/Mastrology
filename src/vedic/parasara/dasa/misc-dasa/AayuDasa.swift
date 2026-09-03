//
// JHora marks this source module as not fully implemented. This dasa preserves
// the current selectable JHora behavior as-is; it does not repair or reinterpret
// the underlying longevity rules.

import Foundation

struct AayuDasa: MixedDasaTimelineSource {
    let h: Horoscope
    let definition: any DasaDefinition
    private let forcedType: VedicCalculationOptions.DasaCalcOptions.AayurType?

    init(
        _ horoscope: Horoscope,
        forcedType: VedicCalculationOptions.DasaCalcOptions.AayurType? = nil,
        definition: (any DasaDefinition)? = nil
    ) {
        self.h = horoscope
        self.definition = definition ?? Self.definitions[0]
        self.forcedType = forcedType
    }

    func mixedPeriods() throws -> [MixedDasaPeriod] {

        let horoscope = h

        let options = dasaOptions
        let rasi = try RasiDasaChart(horoscope: horoscope)
        let explicitType = forcedType ?? (options.aayurType == .none ? nil : options.aayurType)
        let selectedType = explicitType ?? Self.autoType(from: rasi)
        let durations = try Self.durations(
            type: selectedType,
            horoscope: horoscope,
            rasi: rasi
        )
        let order = Self.progression(type: selectedType, explicitType: explicitType, rasi: rasi)
        let depth = max(1, min(6, options.depth.rawValue))
        var rows: [MixedDasaPeriod] = []
        var offset = 0.0

        func rounded(_ value: Double) -> Double {
            guard options.roundDuration else { return value }
            let scale = pow(10.0, Double(depth + 1))
            return (value * scale).rounded() / scale
        }

        func expand(level: Int, start: Double, years: Double, stack: [DasaLordValue]) {
            let childYears = years / Double(order.count)
            var cursor = start
            for lord in order {
                let nextStack = stack + [DasaLordValue.graha(lord)]
                if level >= depth {
                    rows.append(MixedDasaPeriod(
                        lords: nextStack,
                        startOffset: cursor,
                        durationYears: rounded(childYears)
                    ))
                } else {
                    expand(level: level + 1, start: cursor, years: childYears, stack: nextStack)
                }
                cursor += childYears
            }
        }

        for lord in order {
            let years = durations[lord] ?? 0.0
            if depth == 1 {
                rows.append(MixedDasaPeriod(lords: [DasaLordValue.graha(lord)], startOffset: offset, durationYears: rounded(years)))
            } else {
                expand(level: 2, start: offset, years: years, stack: [DasaLordValue.graha(lord)])
            }
            offset += years
        }
        return rows
    }

    private static func autoType(from rasi: RasiDasaChart) -> VedicCalculationOptions.DasaCalcOptions.AayurType {
        let sunMoon = FindStronger_JHora.strongerPlanet(from: rasi.rows, .sun, .moon)
        let sunMoonHouse = house(of: DasaLordValue.grahaWireValue(sunMoon), in: rasi) ?? rasi.ascendantHouse
        let strongerSign = FindStronger_JHora.strongerRasi(from: rasi.rows, rasi.ascendantHouse + 1, sunMoonHouse + 1) - 1
        if strongerSign == rasi.ascendantHouse { return .amsa }
        return sunMoon == .sun ? .pinda : .nisarga
    }

    private static func progression(
        type: VedicCalculationOptions.DasaCalcOptions.AayurType,
        explicitType: VedicCalculationOptions.DasaCalcOptions.AayurType?,
        rasi: RasiDasaChart
    ) -> [GrahaId] {
        let seedLord: String
        switch explicitType ?? type {
        case .pinda:
            seedLord = "0"
        case .nisarga:
            seedLord = "1"
        case .amsa:
            seedLord = explicitType == nil ? "L" : "2"
        case .none:
            seedLord = "L"
        }

        let seedHouse = house(of: seedLord, in: rasi) ?? rasi.ascendantHouse
        var order = orderPlanetsFromKendras(of: seedHouse, in: rasi, includeLagna: true)
        if ["0", "1", "L"].contains(seedLord),
           let seedGraha = DasaLordValue.graha(fromWireValue: seedLord) {
            order.removeAll { $0 == seedGraha }
            order.insert(seedGraha, at: 0)
        }
        return order
    }

    private static func durations(
        type: VedicCalculationOptions.DasaCalcOptions.AayurType,
        horoscope: Horoscope,
        rasi: RasiDasaChart
    ) throws -> [GrahaId: Double] {
        var result: [GrahaId: Double]
        switch type {
        case .pinda:
            result = applyHaranas(base: pindaBase(rasi: rasi), horoscope: horoscope, rasi: rasi, isAmsayu: false)
        case .nisarga:
            result = applyHaranas(base: nisargaBase(rasi: rasi), horoscope: horoscope, rasi: rasi, isAmsayu: false)
        case .amsa, .none:
            let base = amsaBase(rasi: rasi)
            let harana = applyHaranas(base: base, horoscope: horoscope, rasi: rasi, isAmsayu: true)
            let bharana = try bharanaFactors(horoscope: horoscope, rasi: rasi)
            result = Dictionary(uniqueKeysWithValues: harana.map { key, value in
                (key, value * (bharana[key] ?? 1.0))
            })
        }
        result[.lagna] = try lagnaLongevity(
            horoscope: horoscope,
            rasi: rasi
        )
        return result
    }

    private static func pindaBase(rasi: RasiDasaChart) -> [GrahaId: Double] {
        longevityBase(rasi: rasi, full: pindaFullLongevity)
    }

    private static func nisargaBase(rasi: RasiDasaChart) -> [GrahaId: Double] {
        longevityBase(rasi: rasi, full: nisargaFullLongevity)
    }

    private static func longevityBase(rasi: RasiDasaChart, full: [Double]) -> [GrahaId: Double] {
        Dictionary(uniqueKeysWithValues: (0...6).compactMap { planet in
            guard let graha = DasaLordValue.graha(fromIndex: planet) else { return nil }
            let longitude = rasi.absoluteLongitude(ofPlanet: planet) ?? 0.0
            let arc = FixNumber.withinRange_ExcludeUpper(
                360.0 + longitude - deepExaltation[planet],
                lower: 0.0,
                upper: 360.0
            )
            let years = arc > 180.0
                ? full[planet] * arc / 360.0
                : full[planet] - full[planet] * arc / 360.0
            return (graha, years)
        })
    }

    private static func amsaBase(rasi: RasiDasaChart) -> [GrahaId: Double] {
        Dictionary(uniqueKeysWithValues: (0...6).compactMap { planet in
            guard let graha = DasaLordValue.graha(fromIndex: planet) else { return nil }
            let longitude = rasi.absoluteLongitude(ofPlanet: planet) ?? 0.0
            return (graha, (longitude * 60.0 / 200.0).truncatingRemainder(dividingBy: 12.0))
        })
    }

    private static func applyHaranas(
        base: [GrahaId: Double],
        horoscope: Horoscope,
        rasi: RasiDasaChart,
        isAmsayu: Bool
    ) -> [GrahaId: Double] {
        let chart = VedicChart(horoscope)
        let combust = Set(pyJHoraCombustPlanets(rasi: rasi).compactMap(DasaLordValue.graha(fromIndex:)))
        let retrograde = Set(pyJHoraRetrogradePlanets(rasi: rasi).compactMap(DasaLordValue.graha(fromIndex:)))
        let benefics = Set(chart.conditions().benefics)
        let malefics = Set(chart.conditions().malefics)

        return Dictionary(uniqueKeysWithValues: base.map { graha, value in
            guard let planet = graha.grahaIndex, (0...6).contains(planet) else { return (graha, value) }
            let factors = [
                astangataFactor(planet: planet, combust: combust, retrograde: retrograde),
                shatruKshetraFactor(planet: planet, rasi: rasi, retrograde: retrograde),
                chakrapataFactor(planet: planet, rasi: rasi, benefics: benefics, malefics: malefics),
                isAmsayu ? 1.0 : krurodayaFactor(planet: planet, rasi: rasi, benefics: benefics, malefics: malefics),
            ]
            return (graha, value * (factors.min() ?? 1.0))
        })
    }

    private static func astangataFactor(planet: Int, combust: Set<GrahaId>, retrograde: Set<GrahaId>) -> Double {
        guard ![5, 6].contains(planet) else { return 1.0 }
        guard let graha = DasaLordValue.graha(fromIndex: planet) else { return 1.0 }
        return combust.contains(graha) || retrograde.contains(graha) ? 0.5 : 1.0
    }

    private static func pyJHoraRetrogradePlanets(rasi: RasiDasaChart) -> [Int] {
        guard let sunLongitude = rasi.absoluteLongitude(ofPlanet: 0) else { return [] }
        return JHoraSolarAndRetrograde.heuristicRetrogradePlanetIndices(
            sunLongitude: sunLongitude,
            comparison: .strictUnwrappedRange
        ) { planet in
            rasi.absoluteLongitude(ofPlanet: planet)
        }
    }

    private static func pyJHoraCombustPlanets(rasi: RasiDasaChart) -> [Int] {
        guard let sunLongitude = rasi.absoluteLongitude(ofPlanet: 0) else { return [] }
        let retrograde = Set(pyJHoraRetrogradePlanets(rasi: rasi))
        let directRanges = [12.0, 17.0, 14.0, 10.0, 11.0, 15.0]
        let retrogradeRanges = [12.0, 8.0, 12.0, 11.0, 8.0, 16.0]
        return (1...6).filter { planet in
            guard let longitude = rasi.absoluteLongitude(ofPlanet: planet) else { return false }
            let ranges = retrograde.contains(planet) ? retrogradeRanges : directRanges
            let index = planet - 2 >= 0 ? planet - 2 : ranges.count - 1
            let range = ranges[index]
            return longitude >= sunLongitude - range && longitude <= sunLongitude + range
        }
    }

    private static func shatruKshetraFactor(planet: Int, rasi: RasiDasaChart, retrograde: Set<GrahaId>) -> Double {
        guard planet != 2,
              let sign = rasi.house(ofPlanet: planet),
              FindStronger_JHora.houseStrength(planet: planet, sign: sign) == 1,
              let graha = DasaLordValue.graha(fromIndex: planet),
              !retrograde.contains(graha)
        else { return 1.0 }
        return 2.0 / 3.0
    }

    private static func chakrapataFactor(
        planet: Int,
        rasi: RasiDasaChart,
        benefics: Set<GrahaId>,
        malefics: Set<GrahaId>
    ) -> Double {
        guard let sign = rasi.house(ofPlanet: planet) else { return 1.0 }
        let relative = ((sign - rasi.ascendantHouse + 12) % 12) + 1
        guard relative > 6, let factors = subhaAsubhaFactors[relative] else { return 1.0 }
        guard let graha = DasaLordValue.graha(fromIndex: planet) else { return 1.0 }
        if benefics.contains(graha) { return factors.benefic }
        if malefics.contains(graha) { return factors.malefic }
        return 1.0
    }

    private static func krurodayaFactor(
        planet: Int,
        rasi: RasiDasaChart,
        benefics: Set<GrahaId>,
        malefics: Set<GrahaId>
    ) -> Double {
        guard let graha = DasaLordValue.graha(fromIndex: planet),
              malefics.contains(graha),
              rasi.house(ofPlanet: planet) == rasi.ascendantHouse,
              let ascendantLongitude = rasi.ascendantLongitude
        else { return 1.0 }
        let base = 1.0 - ascendantLongitude / 360.0
        return beneficAspectingAscendant(rasi: rasi, benefics: benefics) ? 0.5 * base : base
    }

    private static func beneficAspectingAscendant(rasi: RasiDasaChart, benefics: Set<GrahaId>) -> Bool {
        benefics.compactMap(DasaLordValue.grahaIndex).contains { planet in
            guard let sign = rasi.house(ofPlanet: planet) else { return false }
            return grahaAspectTargets(from: sign, planet: planet).contains(rasi.ascendantHouse)
        }
    }

    private static func bharanaFactors(horoscope: Horoscope, rasi: RasiDasaChart) throws -> [GrahaId: Double] {
        let retrograde = Set(pyJHoraRetrogradePlanets(rasi: rasi).compactMap(DasaLordValue.graha(fromIndex:)))
        var result: [GrahaId: Double] = Dictionary(uniqueKeysWithValues: (0...6).compactMap { planet in
            DasaLordValue.graha(fromIndex: planet).map { ($0, 1.0) }
        })
        for planet in 0...6 {
            guard let graha = DasaLordValue.graha(fromIndex: planet) else { continue }
            let sign = rasi.house(ofPlanet: planet) ?? 0
            if retrograde.contains(graha) || [4, 5].contains(FindStronger_JHora.houseStrength(planet: planet, sign: sign)) {
                result[graha] = 3.0
            }
            let navamsaSign = pyJHoraNavamsaSign(planet: planet, rasi: rasi) ?? sign
            let drekkanaSign = pyJHoraDrekkanaSign(planet: planet, rasi: rasi) ?? sign
            if sign == navamsaSign
                || FindStronger_JHora.houseStrength(planet: planet, sign: navamsaSign) == 5
                || FindStronger_JHora.houseStrength(planet: planet, sign: drekkanaSign) == 5 {
                result[graha] = 2.0
            }
        }
        return result
    }

    private static func pyJHoraDrekkanaSign(planet: Int, rasi: RasiDasaChart) -> Int? {
        guard let graha = DasaLordValue.graha(fromIndex: planet),
              let row = rasi.rows.first(where: { $0.graha == graha }) else { return nil }
        let segment = Int(row.longitudeInSign / 10.0)
        return (row.signNumber - 1 + segment * 4) % 12
    }

    private static func pyJHoraNavamsaSign(planet: Int, rasi: RasiDasaChart) -> Int? {
        guard let graha = DasaLordValue.graha(fromIndex: planet),
              let row = rasi.rows.first(where: { $0.graha == graha }) else { return nil }
        let sign = row.signNumber - 1
        let segment = Int(row.longitudeInSign / (30.0 / 9.0))
        let seed: Int
        switch sign {
        case 0, 4, 8:
            seed = 0
        case 3, 7, 11:
            seed = 3
        case 2, 6, 10:
            seed = 6
        default:
            seed = 9
        }
        return (seed + segment) % 12
    }

    private static func lagnaLongevity(
        horoscope: Horoscope,
        rasi: RasiDasaChart
    ) throws -> Double {
        let varga = try RasiDasaChart(horoscope: horoscope, chart: .navamsa)
        let ascSign = rasi.ascendantHouse
        let ascLord = rasi.houseOwnerIndex(of: ascSign)
        let vargaAscSign = varga.ascendantHouse
        let vargaAscLord = varga.houseOwnerIndex(of: vargaAscSign)
        let rasiStrength = FindStronger_JHora.houseStrength(planet: ascLord, sign: ascSign)
        let vargaStrength = FindStronger_JHora.houseStrength(planet: vargaAscLord, sign: vargaAscSign)
        let longitude = vargaStrength > rasiStrength
            ? (varga.ascendantLongitude ?? rasi.ascendantLongitude ?? 0.0)
            : (rasi.ascendantLongitude ?? 0.0)
        return longitude / 30.0
    }

    private static func orderPlanetsFromKendras(of baseHouse: Int, in rasi: RasiDasaChart, includeLagna: Bool) -> [GrahaId] {
        let offsets = RasiDasaSupport.kendraOffsets
        var result: [GrahaId] = []
        for offset in offsets {
            let house = (baseHouse + offset) % 12
            let rows = rasi.rows
                .filter { row in
                    row.signNumber - 1 == house
                        && (includeLagna || row.graha != .lagna)
                        && row.isLagnaOrSunToSaturn
                }
                .sorted { $0.longitudeInSign > $1.longitudeInSign }
            result.append(contentsOf: rows.map(\.graha))
        }
        return result
    }

    private static func house(of id: String, in rasi: RasiDasaChart) -> Int? {
        guard let graha = DasaLordValue.graha(fromWireValue: id) else { return nil }
        return rasi.rows.first { $0.graha == graha }.map { $0.signNumber - 1 }
    }

    private static func grahaAspectTargets(from sign: Int, planet: Int) -> Set<Int> {
        let offsets: [Int]
        switch planet {
        case 2: offsets = [3, 6, 7]
        case 4: offsets = [4, 6, 8]
        case 6: offsets = [2, 6, 9]
        default: offsets = [6]
        }
        return Set(offsets.map { (sign + $0) % 12 })
    }

    private static let pindaFullLongevity = [19.0, 25.0, 15.0, 12.0, 15.0, 21.0, 20.0]
    private static let nisargaFullLongevity = [20.0, 1.0, 2.0, 9.0, 18.0, 20.0, 50.0]
    private static let deepExaltation = [10.0, 33.0, 298.0, 165.0, 95.0, 357.0, 200.0]
    private static let subhaAsubhaFactors: [Int: (benefic: Double, malefic: Double)] = [
        12: (0.0, 0.5),
        11: (0.5, 0.75),
        10: (2.0 / 3.0, 5.0 / 6.0),
        9: (3.0 / 4.0, 7.0 / 8.0),
        8: (4.0 / 5.0, 9.0 / 10.0),
        7: (5.0 / 6.0, 11.0 / 12.0),
    ]
}

extension AayuDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [GrahaDasaDefinition(id: .aayu, entrypoint: .getDhasaAntardhasa), GrahaDasaDefinition(id: .pindaAayu, entrypoint: .getDhasaAntardhasa), GrahaDasaDefinition(id: .nisargaAayu, entrypoint: .getDhasaAntardhasa), GrahaDasaDefinition(id: .amsaAayu, entrypoint: .getDhasaAntardhasa)] } }
