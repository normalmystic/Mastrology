/// Builds bhava arudhas (AL, A2...UL) inside a divisional chart.
///
/// Each house sign is derived from divisional Lagna, then projected through the
/// stronger lord of that sign. Aquarius and Scorpio can produce secondary
/// arudhas because they have co-lords.
enum DivisionalBhavaArudhaCalculator {
    private typealias P = DivisionalSignPlacement

    static func bodies(placements: [GrahaId: Int], horoscope: Horoscope) -> [VedicSignBody] {
        guard let lagnaSign = P.sign(.lagna, placements) else { return [] }
        let codes: [VedicSignBody.Code] = [
            .bhavaArudhaAL, .bhavaArudhaA2, .bhavaArudhaA3, .bhavaArudhaA4,
            .bhavaArudhaA5, .bhavaArudhaA6, .bhavaArudhaA7, .bhavaArudhaA8,
            .bhavaArudhaA9, .bhavaArudhaA10, .bhavaArudhaA11, .bhavaArudhaUL,
        ]

        var result: [VedicSignBody] = []
        for house in 1...12 {
 // House signs are whole-sign from divisional Lagna: house 1 is
 // Lagna's varga sign, house 2 is the next sign, and so on.
            let houseSign = P.add(lagnaSign, house)
            let lords = SignBodyStrength.coLords(for: houseSign, placements: placements, horoscope: horoscope)
            if let first = bhavaArudha(houseSign: houseSign, lord: lords.stronger, code: codes[house - 1], isSecondary: false, placements: placements) {
                result.append(first)
            }
            if let weaker = lords.weaker,
               let secondary = bhavaArudha(houseSign: houseSign, lord: weaker, code: codes[house - 1], isSecondary: true, placements: placements),
               secondary.sign != result.last?.sign {
 // Co-lord signs can collapse to the same arudha after the
 // correction rule. Keep the secondary only when it is distinct.
                result.append(secondary)
            }
        }
        return result
    }

    private static func bhavaArudha(
        houseSign: ZodiacSign.Name,
        lord: GrahaId,
        code: VedicSignBody.Code,
        isSecondary: Bool,
        placements: [GrahaId: Int]
    ) -> VedicSignBody? {
        guard let lordSign = P.sign(lord, placements) else { return nil }
 // Project the house sign through its lord: if the lord is N signs from
 // the house, the arudha is N signs from the lord.
        let rel = P.housesBetween(houseSign, lordSign)
        var arudha = P.add(lordSign, rel)
        let rel2 = P.housesBetween(houseSign, arudha)
 // Arudha cannot fall in the same sign or 7th from the source house; the
 // classical correction moves it ten signs forward.
        if rel2 == 1 || rel2 == 7 {
            arudha = P.add(arudha, 10)
        }
        return VedicSignBody(code, sign: arudha, isSecondary: isSecondary)
    }
}
