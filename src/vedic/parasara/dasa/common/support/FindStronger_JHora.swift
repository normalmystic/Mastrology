//
// The JHora counterpart of the reference `FindStronger`. It is a DISTINCT algorithm
// (different rules, with JHora quirks deliberately preserved) and must not be
// merged into `FindStronger` — merging would corrupt one of the two. The name
// mirrors `FindStronger` to make the JHora sibling obvious. Normal sign owners
// reuse `VedicLookup.SimpleLordOfZodiacHouse`; planet ids use `DasaLordValue`.

import Foundation

public enum FindStronger_JHora {
    public static func charaKarakas(from rows: [RasiChartRow]) -> [GrahaId] {
        grahaRows(from: rows).sorted { left, right in
            let leftLongitude = left.graha == .kethu ? 30.0 - left.longitudeInSign : left.longitudeInSign
            let rightLongitude = right.graha == .kethu ? 30.0 - right.longitudeInSign : right.longitudeInSign
            return leftLongitude > rightLongitude
        }.map(\.graha)
    }

    public static func houseOwner(
        from rows: [RasiChartRow],
        sign: Int,
        checkDuringDasa: Bool = false
    ) -> GrahaId {
        switch sign {
        case 8:
            return strongerPlanet(from: rows, .mars, .kethu, checkDuringDasa: checkDuringDasa)
        case 11:
            return strongerPlanet(from: rows, .saturn, .rahu, checkDuringDasa: checkDuringDasa)
        default:
            return VedicLookup.SimpleLordOfZodiacHouse(signName(sign))
        }
    }

    public static func strongerRasi(from rows: [RasiChartRow], _ first: Int, _ second: Int) -> Int {
        let rules: [(Int, Int) -> Int?] = [
            { strongerByOccupants(rows: rows, $0, $1) },
            { strongerByBeneficAndDristi(rows: rows, $0, $1) },
            { strongerByExaltedOccupant(rows: rows, $0, $1) },
            { strongerByOwnerParity(rows: rows, $0, $1) },
            { strongerByRasiNature($0, $1) },
            { strongerByLordLongitude(rows: rows, $0, $1) },
        ]
        for rule in rules {
            if let result = rule(first, second) { return result }
        }
        return first
    }

    public static func brahmaGraha(from rows: [RasiChartRow]) -> GrahaId? {
        guard let ascendant = rows.first(where: { $0.graha == .lagna })?.signNumber else { return nil }
        let seventh = addSign(ascendant, 6)
        let strongerBase = strongerRasi(from: rows, ascendant, seventh)
        let lordSigns = [5, 7, 11].map { addSign(strongerBase, $0) }
        let lords = lordSigns
            .map { houseOwner(from: rows, sign: $0) }
            .filter { $0 != .rahu && $0 != .kethu }
        let uniqueLords = Array(Set(lords))
        guard !uniqueLords.isEmpty else { return nil }

        let baseZero = strongerBase - 1
        let candidates = uniqueLords.map { lord -> (graha: GrahaId, score: Int) in
            guard let index = DasaLordValue.grahaIndex(lord),
                  let house = planetHouse(rows: rows, index)
            else { return (lord, 0) }
            var score = 0
            if houseStrength(planet: index, sign: house) >= friendStrength { score += 1 }
            if RasiDasaSupport.oddSigns.contains(house) { score += 1 }
            if (0...6).map({ (baseZero + $0) % 12 }).contains(house) { score += 1 }
            return (lord, score)
        }
        let sorted = candidates.sorted { left, right in left.score > right.score }
        let top = sorted.prefix(2).map(\.graha)
        guard let first = top.first else { return nil }
        return top.dropFirst().reduce(first) { strongest, graha in
            strongerPlanet(from: rows, strongest, graha)
        }
    }

 /// Implements JHora `house.stronger_planet_from_planet_positions`
 /// (`_stronger_planet_new` rules 1–4 plus the rule 5(b) longitude tie-break).
 /// Known JHora quirks are preserved (rule-2 mixes a dispositor planet id with
 /// a house number; rule-3's second branch is dead code that can never fire).
    public static func strongerPlanet(
        from rows: [RasiChartRow],
        _ first: GrahaId,
        _ second: GrahaId,
        checkDuringDasa: Bool = false
    ) -> GrahaId {
        guard let p1 = DasaLordValue.grahaIndex(first), let p2 = DasaLordValue.grahaIndex(second) else { return first }
        if p1 == p2 { return first }

        if let winner = strongerPlanetNew(rows: rows, p1, p2) {
            return DasaLordValue.graha(fromIndex: winner) ?? first
        }

 // Rule 5(b): the planet more advanced in its rasi wins; ties go to planet2.
        let long1 = row(for: first, in: rows)?.longitudeInSign ?? 0
        let long2 = row(for: second, in: rows)?.longitudeInSign ?? 0
        return long1 > long2 ? first : second
    }

 /// const.house_strengths_of_planets — [planet 0…8][sign 0…11]. Single home for
 /// this table (Buddhi Gathi also reads it through `houseStrength`).
    static func houseStrength(planet: Int, sign: Int) -> Int {
        guard houseStrengthsOfPlanets.indices.contains(planet),
              houseStrengthsOfPlanets[planet].indices.contains(sign)
        else { return 0 }
        return houseStrengthsOfPlanets[planet][sign]
    }

    /// Typed overload: graha identity → 0-based sign index → strength score.
    static func houseStrength(planet: GrahaId, sign: Int) -> Int {
        guard let idx = planet.grahaIndex else { return 0 }
        return houseStrength(planet: idx, sign: sign)
    }

    static let exaltedUccham = 4
    static let debilitatedNeecham = 0
    private static let friendStrength = 3

 // MARK: - strongerPlanet rules

    private static func strongerPlanetNew(rows: [RasiChartRow], _ p1: Int, _ p2: Int) -> Int? {
        if p1 == p2 { return p1 }
        guard let p1h = planetHouse(rows: rows, p1), let p2h = planetHouse(rows: rows, p2) else { return nil }

 // Basic rule: Rahu/Ketu vs co-lord of Aquarius/Scorpio.
        let rahuKetu: Set<Int> = [7, 8]
        var lordHouse: Int?
        if rahuKetu.contains(p1) { lordHouse = housesOfRahuKethu[p1] }
        else if rahuKetu.contains(p2) { lordHouse = housesOfRahuKethu[p2] }
        if let lordHouse, rahuKetu.contains(p1) || rahuKetu.contains(p2) {
            if p1h == lordHouse && p2h != lordHouse { return p2 }
            if p2h == lordHouse && p1h != lordHouse { return p1 }
        }

 // Rule-1: more co-occupants (including Lagna), excluding the planet itself.
        let c1 = occupantsIncludingLagna(rows: rows, house: p1h) - 1
        let c2 = occupantsIncludingLagna(rows: rows, house: p2h) - 1
        if c1 > c2 { return p1 }
        if c2 > c1 { return p2 }

 // Rule-2: Mercury / Jupiter / dispositor conjunction + raasi-drishti aspect count.
        let r2p1 = ruleTwoCount(rows: rows, planetHouse: p1h)
        let r2p2 = ruleTwoCount(rows: rows, planetHouse: p2h)
        if r2p1 > r2p2 { return p1 }
        if r2p2 > r2p1 { return p2 }

 // Rule-3: exaltation (JHora's second branch is dead code, preserved).
        let s1 = houseStrength(planet: p1, sign: p1h)
        let s2 = houseStrength(planet: p2, sign: p2h)
        if s1 == exaltedUccham && s1 > s2 { return p1 }

 // Rule-4: rasi modality, dual > fixed > movable.
        let m1 = modalityRank(p1h)
        let m2 = modalityRank(p2h)
        if m1 > m2 { return p1 }
        if m2 > m1 { return p2 }

        return nil
    }

    private static func ruleTwoCount(rows: [RasiChartRow], planetHouse house: Int) -> Int {
        let mercuryHouse = planetHouse(rows: rows, 3)
        let jupiterHouse = planetHouse(rows: rows, 4)
        let dispositor = RasiDasaSupport.standardHouseOwner(house)

 // Conjunction part: JHora compares [mercuryHouse, jupiterHouse,
 // dispositorPlanetId] against the planet's house (the dispositor entry is a
 // planet id — preserved quirk).
        var count = 0
        if mercuryHouse == house { count += 1 }
        if jupiterHouse == house { count += 1 }
        if dispositor == house { count += 1 }

        let aspectingPlanets = raasiDrishtiPlanets(rows: rows, ontoHouse: house)
        for candidate in [3, 4, dispositor] where aspectingPlanets.contains(candidate) {
            count += 1
        }
        return count
    }

    private static func raasiDrishtiPlanets(rows: [RasiChartRow], ontoHouse house: Int) -> Set<Int> {
        var result: Set<Int> = []
        for planet in 0...8 {
            guard let ph = planetHouse(rows: rows, planet) else { continue }
            if raasiDrishtiTargets(of: ph).contains(house) { result.insert(planet) }
        }
        return result
    }

    private static func raasiDrishtiTargets(of sign: Int) -> Set<Int> {
        if RasiDasaSupport.movableSigns.contains(sign) {
            return Set(RasiDasaSupport.fixedSigns.filter { $0 != sign + 1 && $0 != sign - 1 })
        }
        if RasiDasaSupport.fixedSigns.contains(sign) {
            return Set(RasiDasaSupport.movableSigns.filter { $0 != sign + 1 && $0 != sign - 1 })
        }
        return Set(RasiDasaSupport.dualSigns.filter { $0 != sign })
    }

    private static func modalityRank(_ sign: Int) -> Int {
        if RasiDasaSupport.dualSigns.contains(sign) { return 3 }
        if RasiDasaSupport.fixedSigns.contains(sign) { return 2 }
        return 1
    }

    private static func occupantsIncludingLagna(rows: [RasiChartRow], house: Int) -> Int {
        rows.filter { $0.isLagnaOrGrahaUpToKetu && ($0.signNumber - 1) == house }.count
    }

    private static func planetHouse(rows: [RasiChartRow], _ planet: Int) -> Int? {
        guard let graha = DasaLordValue.graha(fromIndex: planet) else { return nil }
        return rows.first { $0.graha == graha }.map { $0.signNumber - 1 }
    }

 // MARK: - strongerRasi rules

    private static func strongerByOccupants(rows: [RasiChartRow], _ first: Int, _ second: Int) -> Int? {
        compare(occupantCount(rows: rows, sign: first), occupantCount(rows: rows, sign: second))
            .map { $0 ? first : second }
    }

    private static func strongerByBeneficAndDristi(rows: [RasiChartRow], _ first: Int, _ second: Int) -> Int? {
        compare(beneficDristiScore(rows: rows, sign: first), beneficDristiScore(rows: rows, sign: second))
            .map { $0 ? first : second }
    }

    private static func strongerByExaltedOccupant(rows: [RasiChartRow], _ first: Int, _ second: Int) -> Int? {
        compare(hasExaltedOccupant(rows: rows, sign: first) ? 1 : 0, hasExaltedOccupant(rows: rows, sign: second) ? 1 : 0)
            .map { $0 ? first : second }
    }

    private static func strongerByOwnerParity(rows: [RasiChartRow], _ first: Int, _ second: Int) -> Int? {
        let firstOwnerSign = row(for: houseOwner(from: rows, sign: first), in: rows)?.signNumber
        let secondOwnerSign = row(for: houseOwner(from: rows, sign: second), in: rows)?.signNumber
        let firstScore = firstOwnerSign.map { parity($0) != parity(first) ? 1 : 0 } ?? 0
        let secondScore = secondOwnerSign.map { parity($0) != parity(second) ? 1 : 0 } ?? 0
        return compare(firstScore, secondScore).map { $0 ? first : second }
    }

    private static func strongerByRasiNature(_ first: Int, _ second: Int) -> Int? {
        compare(rasiNatureScore(first), rasiNatureScore(second)).map { $0 ? first : second }
    }

    private static func strongerByLordLongitude(rows: [RasiChartRow], _ first: Int, _ second: Int) -> Int? {
        let firstLongitude = row(for: houseOwner(from: rows, sign: first), in: rows)?.longitudeInSign ?? 0
        let secondLongitude = row(for: houseOwner(from: rows, sign: second), in: rows)?.longitudeInSign ?? 0
        return compare(firstLongitude, secondLongitude).map { $0 ? first : second }
    }

    private static func occupantCount(rows: [RasiChartRow], sign: Int) -> Int {
        grahaRows(from: rows).filter { $0.signNumber == sign }.count
    }

    private static func beneficDristiScore(rows: [RasiChartRow], sign: Int) -> Int {
        var score = 0
        for graha in [GrahaId.jupiter, .mercury] {
            if let row = row(for: graha, in: rows), row.signNumber == sign || rasiDristi(from: row.signNumber, to: sign) {
                score += 1
            }
        }
        let lord = VedicLookup.SimpleLordOfZodiacHouse(signName(sign))
        if let row = row(for: lord, in: rows), row.signNumber == sign || rasiDristi(from: row.signNumber, to: sign) {
            score += 1
        }
        return score
    }

    private static func hasExaltedOccupant(rows: [RasiChartRow], sign: Int) -> Bool {
        grahaRows(from: rows).contains { row in
            exaltationSign(of: row.graha) == sign
        }
    }

    private static func rasiDristi(from source: Int, to target: Int) -> Bool {
        let sourceMod = source % 3
        let targetMod = target % 3
        switch sourceMod {
        case 1: return targetMod == 2 && Varga.add(source, 2) != target
        case 2: return targetMod == 1 && Varga.addReverse(source, 2) != target
        default: return targetMod == 0
        }
    }

    private static func rasiNatureScore(_ sign: Int) -> Int {
        switch sign % 3 {
        case 1: return 1
        case 2: return 2
        default: return 3
        }
    }

 // MARK: - Helpers

    private static func parity(_ sign: Int) -> Int { sign % 2 }

    private static func addSign(_ sign: Int, _ offset: Int) -> Int {
        Varga.add(sign, offset + 1)
    }

    private static func grahaRows(from rows: [RasiChartRow]) -> [RasiChartRow] {
        rows.filter(\.isGrahaUpToKetu)
    }

    private static func row(for graha: GrahaId, in rows: [RasiChartRow]) -> RasiChartRow? {
        rows.first { $0.graha == graha }
    }

    private static func signName(_ sign: Int) -> ZodiacSign.Name {
        ZodiacSign.Name(rawValue: sign) ?? .Unknown
    }

    private static func exaltationSign(of graha: GrahaId) -> Int? {
        switch graha {
        case .sun: return 1
        case .moon: return 2
        case .mars: return 10
        case .mercury: return 6
        case .jupiter: return 4
        case .venus: return 12
        case .saturn: return 7
        case .rahu: return 3
        case .kethu: return 9
        default: return nil
        }
    }

    private static func compare<T: Comparable>(_ first: T, _ second: T) -> Bool? {
        if first > second { return true }
        if second > first { return false }
        return nil
    }

    private static let housesOfRahuKethu: [Int: Int] = [7: 10, 8: 7]
 // const.house_strengths_of_planets — [planet 0…8][sign 0…11].
    private static let houseStrengthsOfPlanets: [[Int]] = [
        [4, 1, 2, 2, 5, 2, 0, 3, 3, 1, 1, 3],
        [2, 4, 3, 5, 3, 3, 2, 0, 2, 2, 2, 2],
        [5, 2, 1, 0, 3, 1, 2, 5, 3, 4, 2, 3],
        [2, 3, 5, 1, 3, 5, 3, 2, 2, 2, 2, 0],
        [3, 1, 1, 4, 3, 3, 1, 3, 5, 0, 2, 5],
        [2, 5, 3, 1, 1, 0, 5, 2, 3, 3, 3, 4],
        [0, 3, 3, 1, 1, 3, 4, 1, 2, 5, 5, 2],
        [1, 4, 4, 1, 1, 3, 3, 0, 0, 3, 1, 3],
        [1, 0, 0, 1, 1, 3, 3, 4, 4, 3, 1, 3],
    ]
}
