//
// Subset: uccha, oja-yugma, kendra, drekkana, dig, nathonnatha, paksha, tribhaaga,
// abda, masa, vara, hora, naisargika

import Foundation

public struct ShadBalaComponentTotals: Sendable, Equatable {
    public let sthana: [GrahaId: Double]
    public let kaala: [GrahaId: Double]
    public let dig: [GrahaId: Double]
    public let cheshta: [GrahaId: Double]
    public let naisargika: [GrahaId: Double]
    public let drik: [GrahaId: Double]
    public let totalVirupas: [GrahaId: Double]
    public let rupas: [GrahaId: Double]
    public let requiredRupas: [GrahaId: Double]
    public let requiredRatio: [GrahaId: Double]
}

public struct BhavaBalaTotals: Sendable, Equatable {
    public let virupas: [Int: Double]
    public let rupas: [Int: Double]
    public let requiredRatio: [Int: Double]
}

public struct ShadBalas {
    private let horoscope: Horoscope
    private let suntime: SunTime

    public init(_ horoscope: Horoscope) {
        self.horoscope = horoscope
        self.suntime = SunTime(moment: horoscope.moment, context: horoscope.ctx)
    }

    private func verifyGraha(_ graha: GrahaId) {
        assert([GrahaId.sun, .moon, .mars, .mercury, .jupiter, .venus, .saturn].contains(graha))
    }

    public func ucchaBala(_ graha: GrahaId) -> Double {
        verifyGraha(graha)
        guard let body = horoscope.graha(graha) else { return 0 }
        let debLon = Self.debilitationDegree(graha)
        let posLon = body.sidereal.longitude
        var diff = posLon.sub(debLon).value
        if diff > 180 { diff = 360 - diff }
        return (diff / 180.0) * 60.0
    }

    public func getsOjaBala(_ graha: GrahaId) -> Bool {
        switch graha {
        case .moon, .venus: return false
        default: return true
        }
    }

    public func ojaYugmaHelper(_ graha: GrahaId, sign: ZodiacSign.Name) -> Double {
        if getsOjaBala(graha) {
            return DivisionalSignPlacement.odd(sign) ? 15.0 : 0.0
        }
        return DivisionalSignPlacement.odd(sign) ? 0.0 : 15.0
    }

    public func ojaYugmaRasyAmsaBala(_ graha: GrahaId) -> Double {
        verifyGraha(graha)
        guard let body = horoscope.graha(graha) else { return 0 }
        let rasiSign = VedicPlanetAttributes.sign(of: body)
        let navamsaSign = ZodiacSign.Name(
            rawValue: DivisionalChartPosition(longitude: body.sidereal.longitude, chart: .navamsa).sign
        ) ?? .Unknown
        return ojaYugmaHelper(graha, sign: rasiSign) + ojaYugmaHelper(graha, sign: navamsaSign)
    }

    public func kendraBala(_ graha: GrahaId) -> Double {
        verifyGraha(graha)
        guard let body = horoscope.graha(graha),
              let lagna = horoscope.graha(.lagna) else { return 0 }
        let diff = Varga.numHousesBetween(
            VedicPlanetAttributes.sign(of: lagna).rawValue,
            VedicPlanetAttributes.sign(of: body).rawValue
        )
        switch diff % 3 {
        case 1: return 60
        case 2: return 30
        default: return 15
        }
    }

    public func drekkanaBala(_ graha: GrahaId) -> Double {
        verifyGraha(graha)
        guard let body = horoscope.graha(graha) else { return 0 }
        let part = Self.partOfZodiacHouse(body)
        if part == 1, [.sun, .jupiter, .mars].contains(graha) { return 15 }
        if part == 2, [.saturn, .mercury].contains(graha) { return 15 }
        if part == 3, [.moon, .venus].contains(graha) { return 15 }
        return 0
    }

    public func digBala(_ graha: GrahaId) -> Double {
        verifyGraha(graha)
        guard let body = horoscope.graha(graha),
              let lagna = horoscope.graha(.lagna) else { return 0 }

        let powerlessHouse: [GrahaId: Int] = [
            .sun: 4, .moon: 10, .mars: 4, .mercury: 7, .jupiter: 7, .venus: 10, .saturn: 1
        ]
        guard let house = powerlessHouse[graha] else { return 0 }

        let lagBase = lagna.sidereal.longitude.toZodiacSignBase()
        var debLon = Degree(lagBase)
        debLon = debLon.add(Double(house) * 30.0 + 15.0)
        let posLon = body.sidereal.longitude
        var diff = posLon.sub(debLon).value
        if diff > 180 { diff = 360 - diff }
        return (diff / 180.0) * 60.0
    }

    public func nathonnathaBala(_ graha: GrahaId) -> Double {
        verifyGraha(graha)
        if graha == .mercury { return 60 }

        let lmtMidnight = suntime.lmtOffset * 24.0
        let lmtNoon = 12.0 + suntime.lmtOffset * 24.0
        var diff: Double
        if horoscope.moment.doubleValue > lmtNoon {
            diff = lmtMidnight - horoscope.moment.doubleValue
        } else {
            diff = horoscope.moment.doubleValue - lmtMidnight
        }

        while diff < 0 { diff += 12.0 }
        diff = diff / 12.0 * 60.0

        if [.moon, .mars, .saturn].contains(graha) {
            diff = 60 - diff
        }
        return diff
    }

    public func pakshaBala(_ graha: GrahaId) -> Double {
        verifyGraha(graha)
        guard let moon = horoscope.graha(.moon),
              let sun = horoscope.graha(.sun) else { return 0 }

        var diff = moon.sidereal.longitude.sub(sun.sidereal.longitude).value
        if diff > 180 { diff = 360 - diff }
        let shubha = diff / 3.0
        let paapa = 60.0 - shubha

        switch graha {
        case .sun, .mars, .saturn: return paapa
        case .moon: return shubha * 2.0
        default: return shubha
        }
    }

    public func tribhaagaBala(_ graha: GrahaId) -> Double {
        verifyGraha(graha)
        var ruler = GrahaId.jupiter

        if suntime.isDayTime() {
            let length = (suntime.sunset - suntime.sunrise) / 3
            let offset = horoscope.moment.doubleValue - suntime.sunrise
            let part = Int(floor(offset / length))
            switch part {
            case 0: ruler = .mercury
            case 1: ruler = .sun
            default: ruler = .saturn
            }
        } else {
            let length = (suntime.nextSunrise + 24.0 - suntime.sunset) / 3
            var offset = horoscope.moment.doubleValue - suntime.sunset
            if offset < 0 { offset += 24 }
            let part = Int(floor(offset / length))
            switch part {
            case 0: ruler = .moon
            case 1: ruler = .venus
            default: ruler = .mars
            }
        }

        if graha == .jupiter || graha == ruler { return 60 }
        return 0
    }

    public func naisargikaBala(_ graha: GrahaId) -> Double {
        verifyGraha(graha)
        switch graha {
        case .sun: return 60
        case .moon: return 51.43
        case .mars: return 17.14
        case .mercury: return 25.70
        case .jupiter: return 34.28
        case .venus: return 42.85
        case .saturn: return 8.57
        default: return 0
        }
    }

    public func kalaHelper() -> (yearLord: GrahaId, monthLord: GrahaId) {
        let ephemeris = horoscope.ctx.siderealEphemeris
        let m = horoscope.moment
        let utArghana = ephemeris.julianDayUT(Moment(1827, 5, 2, 12, 0, 0, m.place))
        let utNoon = ephemeris.julianDayUT(m.getNoonMoment())

        var diff = utNoon - utArghana
        if diff >= 0 {
            let quo = floor(diff / 360.0)
            diff -= quo * 360.0
        } else {
            let pdiff = -diff
            let quo = ceil(pdiff / 360.0)
            diff += quo * 360.0
        }

        let diffYear = diff
        while diff > 30.0 { diff -= 30.0 }
        let diffMonth = diff
        while diff > 7 { diff -= 7.0 }

        let yearLord = VedicLookup.weekdayRuler(
            ephemeris.weekday(forJulianDay: utNoon - diffYear)
        )
        let monthLord = VedicLookup.weekdayRuler(
            ephemeris.weekday(forJulianDay: utNoon - diffMonth)
        )
        return (yearLord, monthLord)
    }

    public func abdaBala(_ graha: GrahaId) -> Double {
        verifyGraha(graha)
        let helpers = kalaHelper()
        return helpers.yearLord == graha ? 15.0 : 0.0
    }

    public func masaBala(_ graha: GrahaId) -> Double {
        verifyGraha(graha)
        let helpers = kalaHelper()
        return helpers.monthLord == graha ? 30.0 : 0.0
    }

    public func varaBala(_ graha: GrahaId) -> Double {
        verifyGraha(graha)
        return VedicLookup.weekdayRuler(suntime.wday) == graha ? 45.0 : 0.0
    }

    public func horaBala(_ graha: GrahaId) -> Double {
        verifyGraha(graha)
        let horai = Horai(suntime: suntime, sunTimings: horoscope.ctx.calcOptions.SunTimings)
        return horai.horaiLord == graha ? 60.0 : 0.0
    }

    public func harshaBala() -> [GrahaId: Double] {
        guard let lagna = horoscope.graha(.lagna) else { return [:] }
        let ascendant = signIndex0(of: lagna)
        let dayTime = suntime.isDayTime()
        var result: [GrahaId: Double] = [:]
        for graha in Self.shadBalaGrahas {
            guard let body = horoscope.graha(graha), let index = Self.index(of: graha) else { continue }
            let sign = signIndex0(of: body)
            let relativeHouse = (sign - ascendant + 12) % 12
            var score = 0.0
            if Self.harshaBalaHouses[index] == relativeHouse { score += 5 }
            let strength = FindStronger_JHora.houseStrength(planet: index, sign: sign)
            if strength > Self.friendStrength || Self.housesOwnedBy(graha).contains(sign) { score += 5 }
            if Self.femininePlanets.contains(index), Self.harshaBalaFeminineHouses.contains(relativeHouse) {
                score += 5
            } else if Self.masculinePlanets.contains(index), Self.harshaBalaMasculineHouses.contains(relativeHouse) {
                score += 5
            }
            if dayTime, Self.masculinePlanets.contains(index) {
                score += 5
            } else if !dayTime, Self.femininePlanets.contains(index) {
                score += 5
            }
            result[graha] = score
        }
        return result
    }

    public func sapthavargajaBala() -> [GrahaId: Double] {
        var result: [GrahaId: Double] = [:]
        for graha in Self.shadBalaGrahas {
            guard let body = horoscope.graha(graha), let planet = Self.index(of: graha) else { continue }
            var score = 0.0
            for factor in Self.sapthavargajaFactors {
                let sign = divisionalSignIndex0(of: body, factor: factor)
                if sign == Self.moolaTrikonaSigns[planet], factor == 1 {
                    score += 45
                } else if FindStronger_JHora.houseStrength(planet: planet, sign: sign) == Self.ownerStrength {
                    score += 30
                } else {
                    score += Self.relationBala(planet: planet, sign: sign)
                }
            }
            result[graha] = round2(score)
        }
        return result
    }

    public func panchaVargeeyaBala() -> [GrahaId: Double] {
        var result: [GrahaId: Double] = [:]
        for graha in Self.shadBalaGrahas {
            guard let body = horoscope.graha(graha), let planet = Self.index(of: graha) else { continue }
            let rasiSign = signIndex0(of: body)
            let kshetra = Self.kshetraBala(planet: planet, sign: rasiSign)
            let uchcha = ucchaBala(graha)
            let hadda = Self.haddaBala(planet: planet, sign: rasiSign, longitudeInSign: longitudeInSign(of: body))
            let drekkana = Self.vargaRelationshipBala(planet: planet, sign: divisionalSignIndex0(of: body, factor: 3), own: 10, friend: 5, enemy: 2.5)
            let navamsa = Self.vargaRelationshipBala(planet: planet, sign: divisionalSignIndex0(of: body, factor: 9), own: 5, friend: 2.5, enemy: 1.25)
 // JHora divides by four here even though five sub-scores are summed.
            result[graha] = round2((kshetra + uchcha + hadda + drekkana + navamsa) / 4.0)
        }
        return result
    }

    public func dwadhasaVargeeyaBala() -> [GrahaId: Int] {
        var result = Dictionary(uniqueKeysWithValues: Self.shadBalaGrahas.map { ($0, 0) })
        for factor in 1...12 {
            for graha in Self.shadBalaGrahas {
                guard let body = horoscope.graha(graha), let planet = Self.index(of: graha) else { continue }
                let sign = divisionalSignIndex0(of: body, factor: factor)
                if FindStronger_JHora.houseStrength(planet: planet, sign: sign) >= Self.friendStrength {
                    result[graha, default: 0] += 1
                }
            }
        }
        return result
    }

    public func sthanaBalaTotals() -> [GrahaId: Double] {
        let sapthavargaja = sapthavargajaBala()
        return Self.scoreMap { graha in
            round2(
                ucchaBala(graha)
                    + (sapthavargaja[graha] ?? 0)
                    + ojaYugmaRasyAmsaBala(graha)
                    + kendraBala(graha)
                    + drekkanaBala(graha)
            )
        }
    }

    public func kaalaBalaTotals() -> [GrahaId: Double] {
        Self.scoreMap { graha in
            round2(
                nathonnathaBala(graha)
                    + pakshaBala(graha)
                    + tribhaagaBala(graha)
                    + abdaBala(graha)
                    + masaBala(graha)
                    + varaBala(graha)
                    + horaBala(graha)
            )
        }
    }

    public func cheshtaBala() -> [GrahaId: Double] {
        Self.scoreMap { graha in
            guard ![GrahaId.sun, .moon].contains(graha),
                  let body = horoscope.graha(graha)
            else { return 0 }
            return min(60, round2(abs(body.sidereal.NumericSpeed) * 30.0))
        }
    }

    public func aspectRelationshipTable(includeNodes: Bool = true) -> [[Double]] {
        let grahas = includeNodes ? Self.aspectGrahas : Self.shadBalaGrahas
        return grahas.map { aspecting in
            grahas.map { aspected in
                guard let source = horoscope.graha(aspecting), let target = horoscope.graha(aspected),
                      let aspectingIndex = Self.aspectIndex(of: aspecting)
                else { return 0 }
                let angle = FixNumber.withinRange_ExcludeUpper(
                    target.sidereal.longitude.value - source.sidereal.longitude.value,
                    lower: 0,
                    upper: 360
                )
                return round2(DetailedShadBala.pvrDrikAspectValue(angle: angle, aspectingPlanet: aspectingIndex))
            }
        }
    }

    public func drikBala() -> [GrahaId: Double] {
        let table = aspectRelationshipTable(includeNodes: false)
        var result: [GrahaId: Double] = [:]
        for (aspectedColumn, aspected) in Self.shadBalaGrahas.enumerated() {
            var benefic = 0.0
            var malefic = 0.0
            for (aspectingRow, aspecting) in Self.shadBalaGrahas.enumerated() {
                if Self.naturalBenefics.contains(aspecting) {
                    benefic += table[aspectingRow][aspectedColumn]
                }
                if Self.naturalMalefics.contains(aspecting) {
                    malefic += table[aspectingRow][aspectedColumn]
                }
            }
            result[aspected] = round2((benefic - malefic) / 4.0)
        }
        return result
    }

    public func totals() -> ShadBalaComponentTotals {
        let sthana = sthanaBalaTotals()
        let kaala = kaalaBalaTotals()
        let dig = Self.scoreMap { digBala($0) }
        let cheshta = cheshtaBala()
        let naisargika = Self.scoreMap { naisargikaBala($0) }
        let drik = drikBala()
        var totalVirupas: [GrahaId: Double] = [:]
        var rupas: [GrahaId: Double] = [:]
        var ratio: [GrahaId: Double] = [:]
        for graha in Self.shadBalaGrahas {
            let sthanaValue = sthana[graha] ?? 0
            let kaalaValue = kaala[graha] ?? 0
            let digValue = dig[graha] ?? 0
            let cheshtaValue = cheshta[graha] ?? 0
            let naisargikaValue = naisargika[graha] ?? 0
            let drikValue = drik[graha] ?? 0
            let total = round2(sthanaValue + kaalaValue + digValue + cheshtaValue + naisargikaValue + drikValue)
            totalVirupas[graha] = total
            let rupa = round2(total / 60.0)
            rupas[graha] = rupa
            if let required = Self.requiredRupas[graha] {
                ratio[graha] = round2(rupa / required)
            }
        }
        return ShadBalaComponentTotals(
            sthana: sthana,
            kaala: kaala,
            dig: dig,
            cheshta: cheshta,
            naisargika: naisargika,
            drik: drik,
            totalVirupas: totalVirupas,
            rupas: rupas,
            requiredRupas: Self.requiredRupas,
            requiredRatio: ratio
        )
    }

    public func bhavaBala() -> BhavaBalaTotals {
        guard let lagna = horoscope.graha(.lagna) else {
            return BhavaBalaTotals(virupas: [:], rupas: [:], requiredRatio: [:])
        }
        let ascendant = signIndex0(of: lagna)
        let shad = totals().totalVirupas
        var virupas: [Int: Double] = [:]
        var rupas: [Int: Double] = [:]
        var ratio: [Int: Double] = [:]
        for house in 1...12 {
            let sign = (ascendant + house - 1) % 12
            let owner = Self.houseOwners[sign]
            let ownerGraha = Self.graha(for: owner)
            let value = round2(shad[ownerGraha] ?? 0)
            virupas[house] = value
            let rupa = round2(value / 60.0)
            rupas[house] = rupa
            ratio[house] = round2(rupa / Self.minimumBhavaBalaRupa)
        }
        return BhavaBalaTotals(virupas: virupas, rupas: rupas, requiredRatio: ratio)
    }

    private static func exaltationDegree(_ graha: GrahaId) -> Degree {
        let value: Double
        switch graha {
        case .sun: value = 10
        case .moon: value = 33
        case .mars: value = 298
        case .mercury: value = 165
        case .jupiter: value = 95
        case .venus: value = 357
        case .saturn: value = 200
        default: value = 0
        }
        return Degree(value)
    }

    private static func debilitationDegree(_ graha: GrahaId) -> Degree {
        exaltationDegree(graha).add(180)
    }

    private static func partOfZodiacHouse(_ graha: any Graha, divisions: Int = 3) -> Int {
        let offset = graha.sidereal.longitude.value - graha.sidereal.longitude.toZodiacSignBase()
        return Int(floor(offset / (30.0 / Double(divisions)))) + 1
    }

    private func signIndex0(of graha: any Graha) -> Int {
        graha.sidereal.longitude.toZodiacSignNumber() - 1
    }

    private func longitudeInSign(of graha: any Graha) -> Double {
        graha.sidereal.longitude.value - Double(signIndex0(of: graha)) * 30.0
    }

    private func divisionalSignIndex0(of graha: any Graha, factor: Int) -> Int {
        switch factor {
        case 1:
            return signIndex0(of: graha)
        default:
            return DivisionalChart(kind: Self.divisionalKind(for: factor)).sign(of: graha.sidereal.longitude) - 1
        }
    }

    private func round2(_ value: Double) -> Double { Self.round2(value) }

    private static func scoreMap(_ score: (GrahaId) -> Double) -> [GrahaId: Double] {
        Dictionary(uniqueKeysWithValues: shadBalaGrahas.map { ($0, score($0)) })
    }

    private static func index(of graha: GrahaId) -> Int? {
        switch graha {
        case .sun: return 0
        case .moon: return 1
        case .mars: return 2
        case .mercury: return 3
        case .jupiter: return 4
        case .venus: return 5
        case .saturn: return 6
        default: return nil
        }
    }

    private static func aspectIndex(of graha: GrahaId) -> Int? {
        switch graha {
        case .sun: return 0
        case .moon: return 1
        case .mars: return 2
        case .mercury: return 3
        case .jupiter: return 4
        case .venus: return 5
        case .saturn: return 6
        case .rahu: return 7
        case .kethu: return 8
        default: return nil
        }
    }

    private static func graha(for index: Int) -> GrahaId {
        shadBalaGrahas[index]
    }

    private static func housesOwnedBy(_ graha: GrahaId) -> [Int] {
        guard let index = index(of: graha) else { return [] }
        return houseOwners.enumerated().compactMap { sign, owner in owner == index ? sign : nil }
    }

    private static func kshetraBala(planet: Int, sign: Int) -> Double {
        let strength = FindStronger_JHora.houseStrength(planet: planet, sign: sign)
        if strength > friendStrength { return 30 }
        if strength == friendStrength { return 15 }
        if strength == enemyStrength { return 7.5 }
        return 0
    }

    private static func vargaRelationshipBala(planet: Int, sign: Int, own: Double, friend: Double, enemy: Double) -> Double {
        let strength = FindStronger_JHora.houseStrength(planet: planet, sign: sign)
        if strength > friendStrength { return own }
        if strength == friendStrength { return friend }
        if strength == enemyStrength { return enemy }
        return 0
    }

    private static func relationBala(planet: Int, sign: Int) -> Double {
        switch FindStronger_JHora.houseStrength(planet: planet, sign: sign) {
        case 4, 5: return 22.5
        case 3: return 15
        case 2: return 7.5
        case 1: return 3.75
        default: return 1.875
        }
    }

    private static func haddaBala(planet: Int, sign: Int, longitudeInSign: Double) -> Double {
        guard let lord = haddaLords[sign].first(where: { longitudeInSign <= $0.limit })?.planet else { return 0 }
        if lord == planet { return 15 }
        if friendlyPlanets[planet].contains(lord) { return 7.5 }
        if enemyPlanets[planet].contains(lord) { return 3.75 }
        return 0
    }

    private static func divisionalKind(for factor: Int) -> DivisionalChartKind {
        switch factor {
        case 2: return .hora
        case 3: return .drekkana
        case 4: return .chaturthamsa
        case 5: return .panchamsa
        case 6: return .shashthamsa
        case 7: return .saptamsa
        case 8: return .ashtamsa
        case 9: return .navamsa
        case 10: return .dasamsa
        case 11: return .rudramsa
        case 12: return .dwadasamsa
        case 30: return .trimsamsa
        default: return .rasi
        }
    }

    private static func round2(_ value: Double) -> Double {
        (value * 100).rounded() / 100
    }

    public static let shadBalaGrahas: [GrahaId] = [.sun, .moon, .mars, .mercury, .jupiter, .venus, .saturn]

    private static let aspectGrahas: [GrahaId] = [.sun, .moon, .mars, .mercury, .jupiter, .venus, .saturn, .rahu, .kethu]
    private static let naturalBenefics: Set<GrahaId> = [.moon, .mercury, .jupiter, .venus]
    private static let naturalMalefics: Set<GrahaId> = [.sun, .mars, .saturn]
    private static let houseOwners = [2, 5, 3, 1, 0, 3, 5, 2, 4, 6, 6, 4]
    private static let ownerStrength = 5
    private static let friendStrength = 3
    private static let enemyStrength = 1
    private static let sapthavargajaFactors = [1, 2, 3, 7, 9, 12, 30]
    private static let moolaTrikonaSigns = [4, 1, 0, 5, 8, 6, 10]
    private static let harshaBalaHouses = [8, 2, 5, 0, 10, 11, 11]
    private static let femininePlanets: Set<Int> = [1, 3, 5, 6]
    private static let masculinePlanets: Set<Int> = [0, 2, 4]
    private static let harshaBalaFeminineHouses: Set<Int> = [0, 1, 2, 6, 7, 8]
    private static let harshaBalaMasculineHouses: Set<Int> = [3, 4, 5, 9, 10, 11]
    private static let friendlyPlanets: [[Int]] = [[1, 2, 4], [0, 3], [0, 1, 4], [0, 5], [0, 1, 2], [3, 6], [3, 5]]
    private static let enemyPlanets: [[Int]] = [[5, 6], [], [3], [1], [3, 5], [0, 1], [0, 1, 2]]
    private static let requiredRupas: [GrahaId: Double] = [
        .sun: 5, .moon: 6, .mars: 5, .mercury: 7, .jupiter: 6.5, .venus: 5.5, .saturn: 5
    ]
    private static let minimumBhavaBalaRupa = 6.0
    private static let haddaLords: [[(planet: Int, limit: Double)]] = [
        [(4, 6), (5, 12), (3, 20), (2, 25), (6, 30)],
        [(5, 8), (3, 14), (5, 22), (6, 27), (2, 30)],
        [(3, 6), (5, 12), (4, 17), (2, 24), (6, 30)],
        [(2, 7), (5, 13), (3, 19), (4, 26), (6, 30)],
        [(4, 6), (5, 11), (6, 18), (3, 24), (2, 30)],
        [(3, 7), (5, 17), (4, 21), (2, 28), (6, 30)],
        [(6, 6), (3, 14), (4, 21), (5, 28), (2, 30)],
        [(2, 7), (5, 11), (3, 19), (4, 24), (6, 30)],
        [(4, 12), (5, 17), (3, 21), (2, 26), (6, 30)],
        [(3, 7), (4, 14), (5, 22), (6, 26), (2, 30)],
        [(3, 7), (5, 13), (4, 20), (2, 25), (6, 50)],
        [(5, 12), (4, 16), (3, 19), (2, 28), (6, 30)],
    ]
}
