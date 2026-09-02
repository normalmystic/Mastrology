
extension DetailedShadBala {
    struct JHoraDayTiming {
        let sunrise: Double
        let sunset: Double
        let dayLength: Double
        let nightLength: Double
    }

 // MARK: - Planet and House Tables

    static let sunToSaturn = Array(0...6)
    static let aspectGrahas = Array(0...8)
    static let ownerStrength = 5
    static let friendStrength = 3
    static let enemyStrength = 1
    static let minimumBhavaBalaRupa = 7.0

    static let houseOwners = [2, 5, 3, 1, 0, 3, 5, 2, 4, 6, 6, 4]
    static let deepExaltationLongitudes = [10.0, 33.0, 298.0, 165.0, 95.0, 357.0, 200.0]
    static let deepDebilitationLongitudes = deepExaltationLongitudes.map { normalized($0 + 180.0) }
    static let moolaTrikonaSigns = [4, 1, 0, 5, 8, 6, 10]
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
    static let dreshkonBalaList: [Set<Int>] = [[0, 2, 4], [3, 6], [1, 5]]
    static let digBalaPowerlessHouses = [3, 9, 3, 6, 6, 9, 0]
    static let abdahipathiWeekdays = [2, 3, 4, 5, 6, 0, 1]
    static let horaBalaHoraOrder = [6, 4, 2, 0, 5, 3, 1]
    static let shadBalaFactors = [5.0, 6.0, 5.0, 7.0, 6.5, 5.5, 5.0]
    static let naisargikaBala = [60.0, 51.43, 17.14, 25.71, 34.29, 42.86, 8.57]
    static let planetsDiscDiameters = [-1.0, -1.0, 9.4, 6.6, 190.4, 16.6, 158.0]
    static let harshaBalaHouses = [8, 2, 5, 0, 10, 11, 11]
    static let femininePlanets: Set<Int> = [1, 3, 5, 6]
    static let masculinePlanets: Set<Int> = [0, 2, 4]
    static let harshaBalaFeminineHouses: Set<Int> = [0, 1, 2, 6, 7, 8]
    static let harshaBalaMasculineHouses: Set<Int> = [3, 4, 5, 9, 10, 11]
    static let evenSigns: Set<Int> = [1, 3, 5, 7, 9, 11]
    static let oddSignsZeroBased: Set<Int> = [0, 2, 4, 6, 8, 10]
    static let evenSignsZeroBased: Set<Int> = [1, 3, 5, 7, 9, 11]
    static let bhavaNaturalBenefics: Set<Int> = [1, 3, 4, 5]
    static let bhavaNaturalMalefics: Set<Int> = [0, 2, 6]
    static let temporaryFriendRasiPositions = [1, 2, 3, 9, 10, 11]
    static let temporaryEnemyRasiPositions = [0, 4, 5, 6, 7, 8]
    static let grahaDrishti = [
        [7], [7], [4, 7, 8], [7], [5, 7, 9], [7], [3, 7, 10], [7], [7],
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

    static let friendlyPlanets: [Set<Int>] = [
        [1, 2, 4], [0, 3], [0, 1, 4], [0, 5], [0, 1, 2],
        [3, 6], [3, 5], [3, 5, 6], [2, 4, 5],
    ]
    static let neutralPlanets: [Set<Int>] = [
        [3], [2, 4, 5, 6], [5, 6], [2, 4, 6], [6],
        [2, 4], [4], [0, 1, 2, 4], [0, 1, 3, 6],
    ]
    static let enemyPlanets: [Set<Int>] = [
        [5, 6], [], [3], [1], [3, 5], [0, 1],
        [0, 1, 2], [8], [7],
    ]
    static let haddaLords: [[(planet: Int, limit: Double)]] = [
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

    static func kshetraBala(planet: Int, sign: Int) -> Double {
        relationshipBala(planet: planet, sign: sign, own: 30, friend: 15, enemy: 7.5)
    }

    static func vargaRelationshipBala(planet: Int, sign: Int, own: Double, friend: Double, enemy: Double) -> Double {
        relationshipBala(planet: planet, sign: sign, own: own, friend: friend, enemy: enemy)
    }

    private static func relationshipBala(planet: Int, sign: Int, own: Double, friend: Double, enemy: Double) -> Double {
        let strength = FindStronger_JHora.houseStrength(planet: planet, sign: sign)
        if strength > friendStrength { return own }
        if strength == friendStrength { return friend }
        if strength == enemyStrength { return enemy }
        return 0
    }

    static func haddaBala(planet: Int, sign: Int, longitudeInSign: Double) -> Double {
        guard let lord = haddaLords[sign].first(where: { longitudeInSign <= $0.limit })?.planet else { return 0 }
        if lord == planet { return 15 }
        if friendlyPlanets[planet].contains(lord) { return 7.5 }
        if enemyPlanets[planet].contains(lord) { return 3.75 }
        return 0
    }

 // MARK: - Aspect Helpers

    static func pvrDrikAspectValue(angle: Double, aspectingPlanet: Int) -> Double {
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
        if aspectingPlanet == 6 {
            if (30..<60).contains(angle) { value = 2 * (angle - 30) }
            else if (60..<90).contains(angle) { value = 45 + 0.5 * (90 - angle) }
            else if (270..<300).contains(angle) { value = 2 * (300 - angle) }
        } else if aspectingPlanet == 2 {
            if (90..<120).contains(angle) { value = 45 + 0.5 * (angle - 90) }
            else if (120..<150).contains(angle) { value = 2 * (150 - angle) }
            else if (210..<240).contains(angle) { value = 270 - angle }
        } else if aspectingPlanet == 4 {
            if (90..<120).contains(angle) { value = 45 + 0.5 * (angle - 90) }
            else if (120..<150).contains(angle) { value = 2 * (150 - angle) }
            else if (210..<240).contains(angle) { value = 45 + 0.5 * (angle - 210) }
        }
        return clampedAspect(value)
    }

    static func legacyDrikAspectValue(angle: Double, aspectingPlanet: Int) -> Double {
        var value: Double
        switch angle {
        case 0..<30: value = 0
        case 30..<60: value = 0.5 * (angle - 30)
        case 60..<90:
            value = (angle - 60) + 15
            if aspectingPlanet == 6 { value += 45 }
        case 90..<120:
            value = 0.5 * (120 - angle) + 30
            if aspectingPlanet == 2 { value += 15 }
        case 120..<150:
            value = 150 - angle
            if aspectingPlanet == 4 { value += 30 }
        case 150..<180: value = 2 * (angle - 150)
        case 180..<300:
            value = 0.5 * (300 - angle)
            if aspectingPlanet == 2, angle >= 210, angle < 240 { value += 15 }
            if aspectingPlanet == 4, angle >= 240, angle < 270 { value += 30 }
            if aspectingPlanet == 6, angle >= 270, angle < 300 { value += 45 }
        default: value = 0
        }
        return value
    }

    static func bhavaDrikAspectValue(angle: Double, aspectingPlanet: Int) -> Double {
        var value: Double
        switch angle {
        case let a where a > 0 && a <= 30: value = 0
        case 30.01...60: value = 0.5 * (angle - 30)
        case 60.01...90:
            value = (angle - 60) + 15
            if aspectingPlanet == 6 { value += 45 }
        case 90.01...120:
            value = 0.5 * (120 - angle) + 30
            if aspectingPlanet == 2 { value += 15 }
        case 120.01...150:
            value = 150 - angle
            if aspectingPlanet == 4 { value += 30 }
        case 150.01...180: value = 2 * (angle - 150)
        case 180.01...300:
            value = 0.5 * (300 - angle)
            if aspectingPlanet == 2, angle > 210.01, angle < 240.01 { value += 15 }
            if aspectingPlanet == 4, angle > 240.01, angle < 270.01 { value += 30 }
            if aspectingPlanet == 6, angle > 270.01, angle < 300.01 { value += 45 }
        default: value = 0
        }
        if ![3, 4].contains(aspectingPlanet) {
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
