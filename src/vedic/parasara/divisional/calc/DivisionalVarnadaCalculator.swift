/// Builds Varnada Lagna and Varnadas 2...12 inside a divisional chart.
///
/// Varnada combines the divisional Lagna house sign with the divisional Hora
/// Lagna house sign. Odd/even signs count from Aries/Pisces in opposite
/// directions, then matching parity adds counts while mixed parity subtracts.
enum DivisionalVarnadaCalculator {
    private typealias P = DivisionalSignPlacement

    static func bodies(placements: [GrahaId: Int], horaLagnaSign: ZodiacSign.Name?) -> [VedicSignBody] {
        guard let lagnaSign = P.sign(.lagna, placements), let horaLagnaSign else { return [] }
        let codes: [VedicSignBody.Code] = [
            .varnadaLagna, .varnada2, .varnada3, .varnada4, .varnada5, .varnada6,
            .varnada7, .varnada8, .varnada9, .varnada10, .varnada11, .varnada12,
        ]

        return (1...12).map { index in
 // For Varnada N, compare the Nth house from divisional Lagna with
 // the Nth house from divisional Hora Lagna. Both are evaluated in
 // the same projected divisional sign space.
            let lagnaHouseSign = P.add(lagnaSign, index)
            let horaHouseSign = P.add(horaLagnaSign, index)

 // Odd signs count forward from Aries; even signs count backward
 // from Pisces. This produces the two directional counts that are
 // combined below.
            let lagnaCount = P.odd(lagnaHouseSign)
                ? P.housesBetween(.aries, lagnaHouseSign)
                : P.housesBetweenReverse(.pisces, lagnaHouseSign)
            let horaCount = P.odd(horaHouseSign)
                ? P.housesBetween(.aries, horaHouseSign)
                : P.housesBetweenReverse(.pisces, horaHouseSign)

 // Same parity reinforces by addition. Mixed parity measures the
 // distance between the two counts by subtraction.
            let sum = P.odd(lagnaHouseSign) == P.odd(horaHouseSign)
                ? lagnaCount + horaCount
                : max(lagnaCount, horaCount) - min(lagnaCount, horaCount)

 // The final sign is again chosen by the Lagna-house parity: odd
 // counts forward from Aries, even counts backward from Pisces.
            let varnada = P.odd(lagnaHouseSign) ? P.add(.aries, sum) : P.addReverse(.pisces, sum)
            return VedicSignBody(codes[index - 1], sign: varnada)
        }
    }
}
