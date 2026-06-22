
/// Karaka Kendradi Graha dasa length helper for strength predicates only.
public enum KarakaKendradiGrahaDasaLength {
    public static func lengthOfDasa(_ graha: GrahaId, in horoscope: Horoscope) -> Double {
        guard let body = horoscope.graha(graha) else { return 0 }
        return lengthOfDasa(graha, body: body, in: horoscope)
    }

    public static func lengthOfDasa(_ graha: GrahaId, body: any Graha, in horoscope: Horoscope) -> Double {
        let grahaSign = VedicPlanetAttributes.sign(of: body)
        var moolaTrikona = VedicPlanetAttributes.moolaTrikonaSign(of: graha)
        if graha == .rahu { moolaTrikona = .aquarius }
        if graha == .kethu { moolaTrikona = .scorpio }

        var length = Double(Varga.numHousesBetween(grahaSign.rawValue, moolaTrikona.rawValue) - 1)

        if VedicPlanetAttributes.isExalted(body) {
            length += 1
        } else if VedicPlanetAttributes.isDebilitated(body) {
            length -= 1
        }

        if graha == PlanetLords.lordOfZodiacHouse(grahaSign, in: horoscope) {
            length = 12
        }

        length = VimsottariDasa.LengthOfDasa(graha) - length

        if length == 0 {
            length = VimsottariDasa.LengthOfDasa(graha)
        } else if length < 0 {
            length *= -1
        }

        return length
    }
}
