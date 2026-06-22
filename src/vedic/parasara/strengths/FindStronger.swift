
public struct FindStronger {
    private let horoscope: Horoscope
    private let grahaRules: GrahaStrengthList?
    private let rasiRules: RasiStrengthList?
    private let useSimpleLords: Bool

    public init(_ horoscope: Horoscope, grahaRules: GrahaStrengthList, simpleLord: Bool = false) {
        self.horoscope = horoscope
        self.grahaRules = grahaRules
        self.rasiRules = nil
        self.useSimpleLords = simpleLord
    }

    public init(_ horoscope: Horoscope, rasiRules: RasiStrengthList, simpleLord: Bool = false) {
        self.horoscope = horoscope
        self.grahaRules = nil
        self.rasiRules = rasiRules
        self.useSimpleLords = simpleLord
    }

 // MARK: - Preset rule lists

    public static func strengthOptions(from horoscope: Horoscope) -> RasiGrahaStrengthOptions {
        if let vedic = horoscope.ctx as? VedicContext {
            return vedic.options.StrengthCalculationOptions
        }
        return RasiGrahaStrengthOptions()
    }

    public static func rulesNaisargikaDasaRasi(in horoscope: Horoscope) -> RasiStrengthList {
        strengthOptions(from: horoscope).naisargikaDasaRasi
    }

    public static func rulesNarayanaDasaRasi(in horoscope: Horoscope) -> RasiStrengthList {
        strengthOptions(from: horoscope).narayanaDasaRasi
    }

    public static func rulesKarakaKendradiGrahaDasaRasi(in horoscope: Horoscope) -> RasiStrengthList {
        strengthOptions(from: horoscope).karakaKendradiGrahaDasaRasi
    }

    public static func rulesKarakaKendradiGrahaDasaGraha(in horoscope: Horoscope) -> GrahaStrengthList {
        strengthOptions(from: horoscope).karakaKendradiGrahaDasaGraha
    }

    public static func rulesKarakaKendradiGrahaDasaColord(in horoscope: Horoscope) -> GrahaStrengthList {
        strengthOptions(from: horoscope).karakaKendradiGrahaDasaColord
    }

    public static func rulesMoolaDasaRasi(in horoscope: Horoscope) -> RasiStrengthList {
        strengthOptions(from: horoscope).moolaDasaRasi
    }

    public static func rulesNavamsaDasaRasi(in horoscope: Horoscope) -> RasiStrengthList {
        strengthOptions(from: horoscope).navamsaDasaRasi
    }

    public static func rulesNaisargikaDasaGraha(in horoscope: Horoscope) -> GrahaStrengthList {
        strengthOptions(from: horoscope).naisargikaDasaGraha
    }

    public static func rulesStrongerCoLord(in horoscope: Horoscope) -> GrahaStrengthList {
        strengthOptions(from: horoscope).colord
    }

    public static func rulesJaiminiFirstRasi(in horoscope: Horoscope) -> RasiStrengthList {
        _ = horoscope
        return [
            .atmaKaraka, .conjunction, .exaltation, .moolaTrikona, .ownHouse, .rasisNature,
            .lordIsAtmaKaraka, .lordsLongitude, .lordInDifferentOddity
        ]
    }

    public static func rulesJaiminiSecondRasi(in horoscope: Horoscope) -> RasiStrengthList {
        _ = horoscope
        return [.aspectsRasi]
    }

    public static func rulesVimsottariGraha(in horoscope: Horoscope) -> GrahaStrengthList {
        _ = horoscope
        return [.kendraConjunction, .first]
    }

 // MARK: - Ordering helpers

    public func resultsZodiacKendras(_ sign: ZodiacSign.Name) -> [OrderedZodiacHouses] {
        let kendra1 = [1, 4, 7, 10].map { DivisionalSignPlacement.add(sign, $0) }
        let kendra2 = [2, 5, 8, 11].map { DivisionalSignPlacement.add(sign, $0) }
        let kendra3 = [3, 6, 9, 12].map { DivisionalSignPlacement.add(sign, $0) }
        return [getOrderedHouses(kendra1), getOrderedHouses(kendra2), getOrderedHouses(kendra3)]
    }

    public func resultsKendraRasis(_ sign: ZodiacSign.Name) -> [ZodiacSign.Name] {
        resultsZodiacKendras(sign).flatMap(\.houses)
    }

    public func resultsFirstSeventhRasis() -> [ZodiacSign.Name] {
        let pairs: [[ZodiacSign.Name]] = [
            [.aries, .libra], [.taurus, .scorpio], [.gemini, .sagittarius],
            [.cancer, .capricorn], [.leo, .aquarius], [.virgo, .pisces]
        ]
        return pairs.flatMap { getOrderedRasis($0) }
    }

    public func getOrderedGrahas() -> [GrahaId] {
        getOrderedGrahas([.sun, .moon, .mars, .mercury, .jupiter, .venus, .saturn, .rahu, .kethu])
    }

    public func getOrderedGrahas(_ grahas: [GrahaId]) -> [GrahaId] {
        guard grahas.count > 1 else { return grahas }
        return Self.bubbleOrdered(grahas, passes: grahas.count - 1) {
            cmpGraha($0, $1, simpleLord: false)
        }
    }

    public func getOrderedRasis() -> [ZodiacSign.Name] {
        getOrderedRasis([
            .aries, .taurus, .gemini, .cancer, .leo, .virgo,
            .libra, .scorpio, .sagittarius, .capricorn, .aquarius, .pisces
        ])
    }

    public func getOrderedHouses(_ rasis: [ZodiacSign.Name]) -> OrderedZodiacHouses {
        OrderedZodiacHouses(houses: getOrderedRasis(rasis))
    }

    public func getOrderedRasis(_ rasis: [ZodiacSign.Name]) -> [ZodiacSign.Name] {
        guard rasis.count >= 2 else { return rasis }
        return Self.bubbleOrdered(rasis, passes: rasis.count) {
            cmpRasi($0, $1, simpleLord: false)
        }
    }

    private static func bubbleOrdered<T>(_ values: [T], passes: Int, isStronger: (T, T) -> Bool) -> [T] {
        var ordered = values
        for _ in 0..<passes {
            for index in 0..<(ordered.count - 1) {
                if !isStronger(ordered[index], ordered[index + 1]) {
                    ordered.swapAt(index, index + 1)
                }
            }
        }
        return ordered
    }

 // MARK: - Stronger / weaker

    public func strongerRasi(_ za: ZodiacSign.Name, _ zb: ZodiacSign.Name, simpleLord: Bool = false) -> ZodiacSign.Name {
        var winner = 0
        return cmpRasi(za, zb, simpleLord: simpleLord, winner: &winner) ? za : zb
    }

    public func strongerGraha(_ m: GrahaId, _ n: GrahaId, simpleLord: Bool = false) -> GrahaId {
        var winner = 0
        return cmpGraha(m, n, simpleLord: simpleLord, winner: &winner) ? m : n
    }

    public func weakerRasi(_ za: ZodiacSign.Name, _ zb: ZodiacSign.Name, simpleLord: Bool = false) -> ZodiacSign.Name {
        cmpRasi(za, zb, simpleLord: simpleLord) ? zb : za
    }

    public func weakerGraha(_ m: GrahaId, _ n: GrahaId, simpleLord: Bool = false) -> GrahaId {
        cmpGraha(m, n, simpleLord: simpleLord) ? n : m
    }

    public func cmpRasi(_ za: ZodiacSign.Name, _ zb: ZodiacSign.Name) -> Bool {
        cmpRasi(za, zb, simpleLord: false)
    }

    public func cmpRasi(_ za: ZodiacSign.Name, _ zb: ZodiacSign.Name, simpleLord: Bool) -> Bool {
        var winner = 0
        return cmpRasi(za, zb, simpleLord: simpleLord, winner: &winner)
    }

    public func cmpGraha(_ m: GrahaId, _ n: GrahaId, simpleLord: Bool = false) -> Bool {
        var winner = 0
        return cmpGraha(m, n, simpleLord: simpleLord, winner: &winner)
    }

    public func cmpRasi(
        _ za: ZodiacSign.Name,
        _ zb: ZodiacSign.Name,
        simpleLord: Bool,
        winner: inout Int
    ) -> Bool {
        guard let rasiRules else { return true }
        winner = 0

        for rule in rasiRules {
            do {
                return try evaluateRasi(rule, za, zb, simpleLord: simpleLord)
            } catch is EqualStrength {
                winner += 1
            } catch {
                winner += 1
                continue
            }
        }
        return true
    }

    public func cmpGraha(
        _ m: GrahaId,
        _ n: GrahaId,
        simpleLord: Bool,
        winner: inout Int
    ) -> Bool {
        guard let grahaRules else {
            winner += 1
            return true
        }
        winner = 0

        for rule in grahaRules {
            do {
                return try evaluateGraha(rule, m, n, simpleLord: simpleLord)
            } catch is EqualStrength {
                winner += 1
            } catch {
                winner += 1
                continue
            }
        }
        winner += 1
        return true
    }

    private func evaluateRasi(
        _ rule: ERasiStrength,
        _ za: ZodiacSign.Name,
        _ zb: ZodiacSign.Name,
        simpleLord: Bool
    ) throws -> Bool {
        switch rule {
        case .conjunction:
            return try StrengthByConjunction(horoscope).stronger(za, zb)
        case .exaltation:
            return try StrengthByExaltation(horoscope).stronger(za, zb)
        case .longitude:
            return try StrengthByLongitude(horoscope).stronger(za, zb)
        case .atmaKaraka:
            return try StrengthByAtmaKaraka(horoscope).stronger(za, zb)
        case .lordIsAtmaKaraka:
            return try StrengthByLordIsAtmaKaraka(horoscope, useSimpleLords: simpleLord).stronger(za, zb)
        case .rasisNature:
            return try StrengthByRasisNature(horoscope).stronger(za, zb)
        case .lordsNature:
            return try StrengthByLordsNature(horoscope).stronger(za, zb)
        case .aspectsRasi:
            return try StrengthByAspectsRasi(horoscope, useSimpleLords: simpleLord).stronger(za, zb)
        case .aspectsGraha:
            return try StrengthByAspectsGraha(horoscope, useSimpleLords: simpleLord).stronger(za, zb)
        case .lordInDifferentOddity:
            return try StrengthByLordInDifferentOddity(horoscope, useSimpleLords: simpleLord).stronger(za, zb)
        case .lordsLongitude:
            return try StrengthByLordsLongitude(horoscope, useSimpleLords: simpleLord).stronger(za, zb)
        case .narayanaDasaLength:
            return try StrengthByNarayanaDasaLength(horoscope, useSimpleLords: simpleLord).stronger(za, zb)
        case .vimsottariDasaLength:
            return try StrengthByVimsottariDasaLength(horoscope).stronger(za, zb)
        case .moolaTrikona:
            return try StrengthByMoolaTrikona(horoscope).stronger(za, zb)
        case .ownHouse:
            return try StrengthByOwnHouse(horoscope).stronger(za, zb)
        case .kendraConjunction:
            return try StrengthByKendraConjunction(horoscope).stronger(za, zb)
        case .karakaKendradiGrahaDasaLength:
            return try StrengthByKarakaKendradiGrahaDasaLength(horoscope).stronger(za, zb)
        case .first:
            return try StrengthByFirst(horoscope).stronger(za, zb)
        }
    }

    private func evaluateGraha(
        _ rule: EGrahaStrength,
        _ m: GrahaId,
        _ n: GrahaId,
        simpleLord: Bool
    ) throws -> Bool {
        switch rule {
        case .conjunction:
            return try StrengthByConjunction(horoscope).stronger(m, n)
        case .exaltation:
            return try StrengthByExaltation(horoscope).stronger(m, n)
        case .longitude:
            return try StrengthByLongitude(horoscope).stronger(m, n)
        case .atmaKaraka:
            return try StrengthByAtmaKaraka(horoscope).stronger(m, n)
        case .rasisNature:
            return try StrengthByRasisNature(horoscope).stronger(m, n)
        case .lordsNature:
            return try StrengthByLordsNature(horoscope).stronger(m, n)
        case .aspectsRasi:
            return try StrengthByAspectsRasi(horoscope, useSimpleLords: simpleLord).stronger(m, n)
        case .aspectsGraha:
            return try StrengthByAspectsGraha(horoscope, useSimpleLords: simpleLord).stronger(m, n)
        case .narayanaDasaLength:
            return try StrengthByNarayanaDasaLength(horoscope, useSimpleLords: simpleLord).stronger(m, n)
        case .vimsottariDasaLength:
            return try StrengthByVimsottariDasaLength(horoscope).stronger(m, n)
        case .moolaTrikona:
            return try StrengthByMoolaTrikona(horoscope).stronger(m, n)
        case .ownHouse:
            return try StrengthByOwnHouse(horoscope).stronger(m, n)
        case .notInOwnHouse:
            return !(try StrengthByOwnHouse(horoscope).stronger(m, n))
        case .lordInOwnHouse:
            return try StrengthByLordInOwnHouse(horoscope, useSimpleLords: simpleLord).stronger(m, n)
        case .lordInDifferentOddity:
            return try StrengthByLordInDifferentOddity(horoscope, useSimpleLords: simpleLord).stronger(m, n)
        case .kendraConjunction:
            return try StrengthByKendraConjunction(horoscope).stronger(m, n)
        case .karakaKendradiGrahaDasaLength:
            return try StrengthByKarakaKendradiGrahaDasaLength(horoscope).stronger(m, n)
        case .first:
            return try StrengthByFirst(horoscope).stronger(m, n)
        }
    }
}
