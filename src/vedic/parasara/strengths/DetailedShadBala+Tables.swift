
extension DetailedShadBala {
    struct JHoraDayTiming {
        let sunrise: Double
        let sunset: Double
        let dayLength: Double
        let nightLength: Double
    }

 // MARK: - Planet and House Tables

    static let sunToSaturn: [GrahaId] = GrahaId.classicalSeven
    static let aspectGrahas: [GrahaId] = GrahaId.classicalNine
    static let ownerStrength = 5
    static let friendStrength = 3
    static let enemyStrength = 1
    static let minimumBhavaBalaRupa = 7.0

    static func houseOwner(_ signIndex: Int) -> GrahaId {
        VedicLookup.lord(ofSignIndex: signIndex)
    }
    static let deepExaltationLongitudes: [GrahaId: Double] = [
        .sun: 10.0, .moon: 33.0, .mars: 298.0, .mercury: 165.0,
        .jupiter: 95.0, .venus: 357.0, .saturn: 200.0,
    ]
    static let deepDebilitationLongitudes: [GrahaId: Double] = [
        .sun: normalized(10.0 + 180.0), .moon: normalized(33.0 + 180.0),
        .mars: normalized(298.0 + 180.0), .mercury: normalized(165.0 + 180.0),
        .jupiter: normalized(95.0 + 180.0), .venus: normalized(357.0 + 180.0),
        .saturn: normalized(200.0 + 180.0),
    ]
    static let moolaTrikonaSigns: [GrahaId: Int] = [
        .sun: 4, .moon: 1, .mars: 0, .mercury: 5,
        .jupiter: 8, .venus: 6, .saturn: 10,
    ]
    static let sapthavargajaCharts: [DivisionalChart] = [
        .rasi,
        .horaParasara,
        .drekkanaParasara,
        .saptamsa,
        .navamsa,
        .dwadasamsa,
        .trimsamsa,
    ]
    static let dwadhasaVargeeyaCharts: [DivisionalChart] = [
        .rasi,
        .horaParasara,
        .drekkanaParasara,
        .chaturthamsa,
        .panchamsa,
        .shashthamsa,
        .saptamsa,
        .ashtamsa,
        .navamsa,
        .dasamsa,
        .rudramsa,
        .dwadasamsa,
    ]
    static let dreshkonBalaList: [Set<GrahaId>] = [
        [.sun, .mars, .jupiter], [.mercury, .saturn], [.moon, .venus],
    ]
    static let digBalaPowerlessHouses: [GrahaId: Int] = [
        .sun: 3, .moon: 9, .mars: 3, .mercury: 6,
        .jupiter: 6, .venus: 9, .saturn: 0,
    ]
    static let abdahipathiWeekdays: [GrahaId] = [
        .mars, .mercury, .jupiter, .venus, .saturn, .sun, .moon,
    ]
    static let horaBalaHoraOrder: [GrahaId] = [
        .saturn, .jupiter, .mars, .sun, .venus, .mercury, .moon,
    ]
    static let shadBalaFactors: [GrahaId: Double] = [
        .sun: 5.0, .moon: 6.0, .mars: 5.0, .mercury: 7.0,
        .jupiter: 6.5, .venus: 5.5, .saturn: 5.0,
    ]
    static let naisargikaBala: [GrahaId: Double] = [
        .sun: 60.0, .moon: 51.43, .mars: 17.14, .mercury: 25.71,
        .jupiter: 34.29, .venus: 42.86, .saturn: 8.57,
    ]
    static let planetsDiscDiameters: [GrahaId: Double] = [
        .sun: -1.0, .moon: -1.0, .mars: 9.4, .mercury: 6.6,
        .jupiter: 190.4, .venus: 16.6, .saturn: 158.0,
    ]
    static let harshaBalaHouses: [GrahaId: Int] = [
        .sun: 8, .moon: 2, .mars: 5, .mercury: 0,
        .jupiter: 10, .venus: 11, .saturn: 11,
    ]
    static let femininePlanets: Set<GrahaId> = [.moon, .mercury, .venus, .saturn]
    static let masculinePlanets: Set<GrahaId> = [.sun, .mars, .jupiter]
    static let harshaBalaFeminineHouses: Set<Int> = [0, 1, 2, 6, 7, 8]
    static let harshaBalaMasculineHouses: Set<Int> = [3, 4, 5, 9, 10, 11]
    static let evenSigns: Set<Int> = [1, 3, 5, 7, 9, 11]
    static let oddSignsZeroBased: Set<Int> = [0, 2, 4, 6, 8, 10]
    static let evenSignsZeroBased: Set<Int> = [1, 3, 5, 7, 9, 11]
    static let bhavaNaturalBenefics: Set<GrahaId> = [.moon, .mercury, .jupiter, .venus]
    static let bhavaNaturalMalefics: Set<GrahaId> = [.sun, .mars, .saturn]
    /// JHora fixture parity: the original PyJHora code checked
    /// `bhavaNaturalMalefics.contains(row)` where `row` is a house index (0-11),
    /// not a planet index.  This bug causes houses 0, 2, 6 (which happen to
    /// coincide with Sun/Mars/Saturn graha indices) to accumulate malefic
    /// aspects from ALL planets.  We preserve this for golden fixture parity.
    static let bhavaDrishtiMaleficHouses: Set<Int> = [0, 2, 6]
    static let temporaryFriendRasiPositions = [1, 2, 3, 9, 10, 11]
    static let temporaryEnemyRasiPositions = [0, 4, 5, 6, 7, 8]
    static let grahaDrishti: [GrahaId: [Int]] = [
        .sun: [7], .moon: [7], .mars: [4, 7, 8], .mercury: [7],
        .jupiter: [5, 7, 9], .venus: [7], .saturn: [3, 7, 10],
        .rahu: [7], .kethu: [7],
    ]

 // MARK: - Rasi Tables

    static let movableSigns: Set<Int> = [0, 3, 6, 9]
    static let fixedSigns: Set<Int> = [1, 4, 7, 10]
    static let dualSigns: Set<Int> = [2, 5, 8, 11]
    static let naraRasiLongitudes = [
        (60.0, 90.0), (150.0, 180.0), (180.0, 210.0), (240.0, 255.0), (300.0, 330.0),
    ]
    static let jalacharaRasiLongitudes = [(90.0, 120.0), (285.0, 300.0), (330.0, 360.0)]
    static let chatushpadaRasis = [
        (0.0, 30.0), (30.0, 60.0), (120.0, 150.0), (255.0, 270.0), (270.0, 285.0),
    ]
    static let keetaRasis = [(210.0, 240.0)]
    static let sapthavargajaScore = [0: 1.875, 1: 3.75, 2: 7.5, 3: 15.0, 4: 22.5]

 // MARK: - Relationship Tables

    static let friendlyPlanets: [GrahaId: Set<GrahaId>] = [
        .sun: [.moon, .mars, .jupiter], .moon: [.sun, .mercury],
        .mars: [.sun, .moon, .jupiter], .mercury: [.sun, .venus],
        .jupiter: [.sun, .moon, .mars], .venus: [.mercury, .saturn],
        .saturn: [.mercury, .venus], .rahu: [.mercury, .venus, .saturn],
        .kethu: [.mars, .jupiter, .venus],
    ]
    static let neutralPlanets: [GrahaId: Set<GrahaId>] = [
        .sun: [.mercury], .moon: [.mars, .jupiter, .venus, .saturn],
        .mars: [.venus, .saturn], .mercury: [.mars, .jupiter, .saturn],
        .jupiter: [.saturn], .venus: [.mars, .jupiter],
        .saturn: [.jupiter], .rahu: [.sun, .moon, .mars, .jupiter],
        .kethu: [.sun, .moon, .mercury, .saturn],
    ]
    static let enemyPlanets: [GrahaId: Set<GrahaId>] = [
        .sun: [.venus, .saturn], .moon: [], .mars: [.mercury],
        .mercury: [.moon], .jupiter: [.mercury, .venus],
        .venus: [.sun, .moon], .saturn: [.sun, .moon, .mars],
        .rahu: [.kethu], .kethu: [.rahu],
    ]
    static let haddaLords: [[(planet: GrahaId, limit: Double)]] = [
        [(.jupiter, 6), (.venus, 12), (.mercury, 20), (.mars, 25), (.saturn, 30)],
        [(.venus, 8), (.mercury, 14), (.venus, 22), (.saturn, 27), (.mars, 30)],
        [(.mercury, 6), (.venus, 12), (.jupiter, 17), (.mars, 24), (.saturn, 30)],
        [(.mars, 7), (.venus, 13), (.mercury, 19), (.jupiter, 26), (.saturn, 30)],
        [(.jupiter, 6), (.venus, 11), (.saturn, 18), (.mercury, 24), (.mars, 30)],
        [(.mercury, 7), (.venus, 17), (.jupiter, 21), (.mars, 28), (.saturn, 30)],
        [(.saturn, 6), (.mercury, 14), (.jupiter, 21), (.venus, 28), (.mars, 30)],
        [(.mars, 7), (.venus, 11), (.mercury, 19), (.jupiter, 24), (.saturn, 30)],
        [(.jupiter, 12), (.venus, 17), (.mercury, 21), (.mars, 26), (.saturn, 30)],
        [(.mercury, 7), (.jupiter, 14), (.venus, 22), (.saturn, 26), (.mars, 30)],
        [(.mercury, 7), (.venus, 13), (.jupiter, 20), (.mars, 25), (.saturn, 50)],
        [(.venus, 12), (.jupiter, 16), (.mercury, 19), (.mars, 28), (.saturn, 30)],
    ]

 // MARK: - Numeric Helpers

    static func normalized(_ value: Double) -> Double {
        var result = value.truncatingRemainder(dividingBy: 360.0)
        if result < 0 { result += 360.0 }
        return result
    }

    static func round2(_ value: Double) -> Double {
        (value * 100).rounded(.toNearestOrEven) / 100
    }

    static func isLeapYear(_ year: Int) -> Bool {
        (year % 4 == 0 && year % 100 != 0) || year % 400 == 0
    }

    /// Euclidean modulo — always returns a non-negative result, unlike Swift's
    /// default `%` operator which preserves the sign of the dividend. Needed
    /// for ahargana-based weekday calculations on dates before the base year.
    static func positiveMod(_ a: Int, _ n: Int) -> Int {
        let r = a % n
        return r >= 0 ? r : r + n
    }

    static func daysElapsedSinceBase(year: Int, baseYear: Int = 1951, baseDays: Int = 174) -> Int {
        let totalYears = year - baseYear
        // Handle both forward (year > baseYear) and backward (year < baseYear) ranges.
        let leapYears: Int
        if year >= baseYear {
            leapYears = ((baseYear + 1)...year).filter { isLeapYear($0) }.count
        } else {
            leapYears = ((year + 1)...baseYear).filter { isLeapYear($0) }.count
        }
        return baseDays + leapYears * 366 + (totalYears - leapYears) * 365
    }

    static func rawVaara(_ jd: Double) -> Int {
        let r = Int((jd + 1).rounded(.up).truncatingRemainder(dividingBy: 7))
        return r >= 0 ? r : r + 7
    }

    static func closestElements(_ values: [Double]) -> [Int] {
        var best = (indices: [0, 1], diff: Double.greatestFiniteMagnitude)
        for i in values.indices {
            for j in values.indices where j > i {
                var diff = abs(values[i] - values[j])
                if diff > 180 { diff = 360 - diff }
                if diff < best.diff {
                    best = ([i, j], diff)
                }
            }
        }
        return best.indices
    }

 // MARK: - Bala Helpers

    static func kshetraBala(planet: GrahaId, sign: Int) -> Double {
        relationshipBala(planet: planet, sign: sign, own: 30, friend: 15, enemy: 7.5)
    }

    static func vargaRelationshipBala(planet: GrahaId, sign: Int, own: Double, friend: Double, enemy: Double) -> Double {
        relationshipBala(planet: planet, sign: sign, own: own, friend: friend, enemy: enemy)
    }

    private static func relationshipBala(planet: GrahaId, sign: Int, own: Double, friend: Double, enemy: Double) -> Double {
        let strength = FindStronger_JHora.houseStrength(planet: planet, sign: sign)
        if strength > friendStrength { return own }
        if strength == friendStrength { return friend }
        if strength == enemyStrength { return enemy }
        return 0
    }

    static func haddaBala(planet: GrahaId, sign: Int, longitudeInSign: Double) -> Double {
        guard haddaLords.indices.contains(sign),
              let lord = haddaLords[sign].first(where: { longitudeInSign <= $0.limit })?.planet
        else { return 0 }
        if lord == planet { return 15 }
        if friendlyPlanets[planet]?.contains(lord) == true { return 7.5 }
        if enemyPlanets[planet]?.contains(lord) == true { return 3.75 }
        return 0
    }

 // MARK: - Aspect Helpers

    static func pvrDrikAspectValue(angle: Double, aspectingPlanet: GrahaId) -> Double {
        var value: Double
        switch angle {
        case 0..<30: value = 0
        case 30..<60: value = 0.5 * (angle - 30)
        case 60..<90: value = (angle - 60) + 15
        case 90..<120: value = 0.5 * (120 - angle) + 30
        case 120..<150: value = 150 - angle
        case 150..<180: value = 2 * (angle - 150)
        case 180..<300: value = 0.5 * (300 - angle)
        default: value = 0
        }
        if aspectingPlanet == .saturn {
            if (30..<60).contains(angle) { value = 2 * (angle - 30) }
            else if (60..<90).contains(angle) { value = 45 + 0.5 * (90 - angle) }
            else if (270..<300).contains(angle) { value = 2 * (300 - angle) }
        } else if aspectingPlanet == .mars {
            if (90..<120).contains(angle) { value = 45 + 0.5 * (angle - 90) }
            else if (120..<150).contains(angle) { value = 2 * (150 - angle) }
            else if (210..<240).contains(angle) { value = 270 - angle }
        } else if aspectingPlanet == .jupiter {
            if (90..<120).contains(angle) { value = 45 + 0.5 * (angle - 90) }
            else if (120..<150).contains(angle) { value = 2 * (150 - angle) }
            else if (210..<240).contains(angle) { value = 45 + 0.5 * (angle - 210) }
        }
        return clampedAspect(value)
    }

    static func legacyDrikAspectValue(angle: Double, aspectingPlanet: GrahaId) -> Double {
        var value: Double
        switch angle {
        case 0..<30: value = 0
        case 30..<60: value = 0.5 * (angle - 30)
        case 60..<90:
            value = (angle - 60) + 15
            if aspectingPlanet == .saturn { value += 45 }
        case 90..<120:
            value = 0.5 * (120 - angle) + 30
            if aspectingPlanet == .mars { value += 15 }
        case 120..<150:
            value = 150 - angle
            if aspectingPlanet == .jupiter { value += 30 }
        case 150..<180: value = 2 * (angle - 150)
        case 180..<300:
            value = 0.5 * (300 - angle)
            if aspectingPlanet == .mars, angle >= 210, angle < 240 { value += 15 }
            if aspectingPlanet == .jupiter, angle >= 240, angle < 270 { value += 30 }
            if aspectingPlanet == .saturn, angle >= 270, angle < 300 { value += 45 }
        default: value = 0
        }
        return value
    }

    static func bhavaDrikAspectValue(angle: Double, aspectingPlanet: GrahaId) -> Double {
        var value: Double
        switch angle {
        case let a where a > 0 && a <= 30: value = 0
        case 30.01...60: value = 0.5 * (angle - 30)
        case 60.01...90:
            value = (angle - 60) + 15
            if aspectingPlanet == .saturn { value += 45 }
        case 90.01...120:
            value = 0.5 * (120 - angle) + 30
            if aspectingPlanet == .mars { value += 15 }
        case 120.01...150:
            value = 150 - angle
            if aspectingPlanet == .jupiter { value += 30 }
        case 150.01...180: value = 2 * (angle - 150)
        case 180.01...300:
            value = 0.5 * (300 - angle)
            if aspectingPlanet == .mars, angle > 210.01, angle < 240.01 { value += 15 }
            if aspectingPlanet == .jupiter, angle > 240.01, angle < 270.01 { value += 30 }
            if aspectingPlanet == .saturn, angle > 270.01, angle < 300.01 { value += 45 }
        default: value = 0
        }
        if ![.mercury, .jupiter].contains(aspectingPlanet) {
            value = round2(value * 0.25)
        }
        return value
    }

    private static func clampedAspect(_ value: Double) -> Double {
        min(60, max(0, value))
    }

    static func rasiDrishti() -> [Int: [Int]] {
        var result: [Int: [Int]] = [:]
        for sign in movableSigns {
            result[sign] = fixedSigns.filter { $0 != sign + 1 && $0 != sign - 1 }.sorted()
        }
        for sign in fixedSigns {
            result[sign] = movableSigns.filter { $0 != sign + 1 && $0 != sign - 1 }.sorted()
        }
        for sign in dualSigns {
            result[sign] = dualSigns.filter { $0 != sign }.sorted()
        }
        return result
    }
}
