/// Strength comparison used only for divisional sign-body co-lords.
///
/// Aquarius and Scorpio have two candidate lords. The stronger one is chosen
/// by applying these tie-breakers in order; changing the order changes
/// secondary bhava arudhas, so the ladder is kept explicit.
enum SignBodyStrength {
    private typealias P = DivisionalSignPlacement

    static func coLords(
        for sign: ZodiacSign.Name,
        placements: [GrahaId: Int],
        horoscope: Horoscope
    ) -> (stronger: GrahaId, weaker: GrahaId?) {
 // Only Aquarius and Scorpio have co-lords in this model. Other signs
 // use the ordinary Vedic sign lord and have no secondary arudha.
        switch sign {
        case .aquarius:
            let ranked = strongerCoLord(.rahu, .saturn, placements: placements, horoscope: horoscope)
            return (ranked.stronger, ranked.weaker)
        case .scorpio:
            let ranked = strongerCoLord(.kethu, .mars, placements: placements, horoscope: horoscope)
            return (ranked.stronger, ranked.weaker)
        default:
            return (VedicLookup.SimpleLordOfZodiacHouse(sign), nil)
        }
    }

    private static func strongerCoLord(
        _ first: GrahaId,
        _ second: GrahaId,
        placements: [GrahaId: Int],
        horoscope: Horoscope
    ) -> (stronger: GrahaId, weaker: GrahaId) {
 // Rule order mirrors the port: not in own house, rasi aspects,
 // exaltation/debilitation, rasi nature, Narayana dasa length, then
 // karaka longitude as the final tie-breaker.
        let rules: [(GrahaId, GrahaId) -> Bool?] = [
            { strongerByNotInOwnHouse($0, $1, placements: placements) },
            { strongerByAspectsRasi($0, $1, placements: placements) },
            { strongerByExaltation($0, $1, placements: placements) },
            { strongerByRasiNature($0, $1, placements: placements) },
            { strongerByNarayanaDasaLength($0, $1, placements: placements) },
            { strongerByLongitude($0, $1, horoscope: horoscope) },
        ]
        for rule in rules {
            if let firstIsStronger = rule(first, second) {
                return firstIsStronger ? (first, second) : (second, first)
            }
        }
        return (first, second)
    }

    private static func strongerByNotInOwnHouse(_ first: GrahaId, _ second: GrahaId, placements: [GrahaId: Int]) -> Bool? {
        guard let firstSign = P.sign(first, placements), let secondSign = P.sign(second, placements) else { return nil }
        let firstValue = VedicPlanetAttributes.isInOwnHouse(first, in: firstSign) ? 0 : 1
        let secondValue = VedicPlanetAttributes.isInOwnHouse(second, in: secondSign) ? 0 : 1
        return P.compare(firstValue, secondValue)
    }

    private static func strongerByAspectsRasi(_ first: GrahaId, _ second: GrahaId, placements: [GrahaId: Int]) -> Bool? {
        guard let firstSign = P.sign(first, placements), let secondSign = P.sign(second, placements) else { return nil }
        return P.compare(aspectsRasiScore(firstSign, placements: placements), aspectsRasiScore(secondSign, placements: placements))
    }

    private static func strongerByExaltation(_ first: GrahaId, _ second: GrahaId, placements: [GrahaId: Int]) -> Bool? {
        guard let firstSign = P.sign(first, placements), let secondSign = P.sign(second, placements) else { return nil }
        let firstScore = VedicPlanetAttributes.isExalted(first, in: firstSign) ? 1 : (VedicPlanetAttributes.isDebilitated(first, in: firstSign) ? -1 : 0)
        let secondScore = VedicPlanetAttributes.isExalted(second, in: secondSign) ? 1 : (VedicPlanetAttributes.isDebilitated(second, in: secondSign) ? -1 : 0)
        return P.compare(firstScore, secondScore)
    }

    private static func strongerByRasiNature(_ first: GrahaId, _ second: GrahaId, placements: [GrahaId: Int]) -> Bool? {
        guard let firstSign = P.sign(first, placements), let secondSign = P.sign(second, placements) else { return nil }
        return P.compare(P.rasiNatureScore(firstSign), P.rasiNatureScore(secondSign))
    }

    private static func strongerByNarayanaDasaLength(_ first: GrahaId, _ second: GrahaId, placements: [GrahaId: Int]) -> Bool? {
        guard let firstSign = P.sign(first, placements), let secondSign = P.sign(second, placements) else { return nil }
        return P.compare(narayanaDasaLength(firstSign, placements: placements), narayanaDasaLength(secondSign, placements: placements))
    }

    private static func strongerByLongitude(_ first: GrahaId, _ second: GrahaId, horoscope: Horoscope) -> Bool? {
        guard let firstBody = horoscope.graha(first), let secondBody = horoscope.graha(second) else { return nil }
        return P.compare(VedicPlanetAttributes.karakaLongitude(firstBody), VedicPlanetAttributes.karakaLongitude(secondBody))
    }

    private static func aspectsRasiScore(_ target: ZodiacSign.Name, placements: [GrahaId: Int]) -> Int {
        var score = 0
 // Benefic/support score for the target sign: Jupiter, Mercury, and the
 // sign lord each count if placed in or aspecting the target by rasi
 // dristi.
        if let jupiter = P.sign(.jupiter, placements), P.rasiDristi(from: jupiter, to: target) || jupiter == target {
            score += 1
        }
        if let mercury = P.sign(.mercury, placements), P.rasiDristi(from: mercury, to: target) || mercury == target {
            score += 1
        }
        let lord = VedicLookup.SimpleLordOfZodiacHouse(target)
        if let lordSign = P.sign(lord, placements), P.rasiDristi(from: lordSign, to: target) || lordSign == target {
            score += 1
        }
        return score
    }

    private static func narayanaDasaLength(_ sign: ZodiacSign.Name, placements: [GrahaId: Int]) -> Int {
        let lord = VedicLookup.SimpleLordOfZodiacHouse(sign)
        guard let lordSign = P.sign(lord, placements) else { return 0 }
 // Odd-footed signs count forward to their lord; the others count
 // backward. Exaltation/debilitation adjusts the length before the
 // range normalization.
        var length = P.isOddFooted(sign) ? P.housesBetween(sign, lordSign) : P.housesBetweenReverse(sign, lordSign)
        if VedicPlanetAttributes.isExalted(lord, in: lordSign) {
            length += 1
        } else if VedicPlanetAttributes.isDebilitated(lord, in: lordSign) {
            length -= 1
        }
        return FixNumber.withinRange(length - 1, lower: 1, upper: 12)
    }
}
