

public enum NarayanaDasaLength {
    private typealias P = DivisionalSignPlacement

    public static func length(sign: ZodiacSign.Name, lord: any Graha) -> Int {
        let lordSign = lord.sidereal.sign?.code ?? lord.sidereal.longitude.toZodiacSignCode()
        var houses = P.isOddFooted(sign)
            ? P.housesBetween(sign, lordSign)
            : P.housesBetweenReverse(sign, lordSign)

        if VedicPlanetAttributes.isExalted(lord) {
            houses += 1
        } else if VedicPlanetAttributes.isDebilitated(lord) {
            houses -= 1
        }
        return FixNumber.withinRange(houses - 1, lower: 1, upper: 12)
    }
}
