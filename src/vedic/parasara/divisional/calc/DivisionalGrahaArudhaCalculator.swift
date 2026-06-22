/// Builds graha arudhas from divisional placements.
///
/// The parameter table follows the classical sign-lord mapping: each sign
/// contributes its sign lord, with extra Rahu/Ketu entries for
/// Aquarius/Scorpio co-lord treatment.
enum DivisionalGrahaArudhaCalculator {
    private typealias P = DivisionalSignPlacement

    static func bodies(placements: [GrahaId: Int]) -> [VedicSignBody] {
        guard let lagnaSign = P.sign(.lagna, placements) else { return [] }
        let parameters: [(ZodiacSign.Name, GrahaId, VedicSignBody.Code)] = [
            (.aries, .mars, .grahaArudhaMars),
            (.taurus, .venus, .grahaArudhaVenus),
            (.gemini, .mercury, .grahaArudhaMercury),
            (.cancer, .moon, .grahaArudhaMoon),
            (.leo, .sun, .grahaArudhaSun),
            (.virgo, .mercury, .grahaArudhaMercury),
            (.libra, .venus, .grahaArudhaVenus),
            (.scorpio, .mars, .grahaArudhaMars),
            (.sagittarius, .jupiter, .grahaArudhaJupiter),
            (.capricorn, .saturn, .grahaArudhaSaturn),
            (.aquarius, .saturn, .grahaArudhaSaturn),
            (.pisces, .jupiter, .grahaArudhaJupiter),
            (.scorpio, .kethu, .grahaArudhaKethu),
            (.aquarius, .rahu, .grahaArudhaRahu),
        ]

        return parameters.compactMap { sourceSign, graha, code in
            guard let grahaSign = P.sign(graha, placements) else { return nil }

 // Graha arudha reflects the source sign through its graha's
 // divisional placement. If Mars is N signs from Aries, for example,
 // Mars arudha is N signs from Aries, with the same/7th correction
 // applied below.
            let rel = P.housesBetween(grahaSign, sourceSign)
            let housesFromLagna = P.housesBetween(lagnaSign, sourceSign)
            var arudha = P.add(sourceSign, rel)
            let rel2 = P.housesBetween(grahaSign, arudha)
 // Same/7th arudha correction, matching the bhava arudha rule.
            if rel2 == 1 || rel2 == 7 {
                arudha = P.add(arudha, 10)
            }
            return VedicSignBody(code, sign: arudha, relatedGraha: graha, housesBetweenLagna: housesFromLagna)
        }
    }
}
