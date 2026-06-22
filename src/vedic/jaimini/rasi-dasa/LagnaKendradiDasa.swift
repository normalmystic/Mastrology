
public final class LagnaKendradiDasa: RasiDasaBase {
    public override init(_ horoscope: Horoscope) {
        super.init(horoscope, rasiRules: FindStronger.rulesNarayanaDasaRasi(in: horoscope))
    }

    public override func dasaLengthInYears() -> Double { 144 }

    private func isZodiacal() -> Bool {
        var start = seedSign()
        start = findStrongerRasi(seventhStrengths, start, JaiminiSignMath.add(start, 7))

        var forward = JaiminiSignMath.isOdd(start)
        if saturnExceptionApplies(start) {
            return forward
        }
        if ketuExceptionApplies(start) {
            forward = !forward
        }
        return forward
    }

    public override func mahaDasa() -> [DasaEntry] {
        let sequence = [1, 4, 7, 10, 2, 5, 8, 11, 3, 6, 9, 12]
        var entries: [DasaEntry] = []
        var sum = 0.0

        var start = seedSign()
        start = findStrongerRasi(seventhStrengths, start, JaiminiSignMath.add(start, 7))
        let isZodiacal = isZodiacal()

        for step in sequence {
            var dasaSign = JaiminiSignMath.add(start, 1)
            dasaSign = isZodiacal
                ? JaiminiSignMath.add(dasaSign, step)
                : JaiminiSignMath.addReverse(dasaSign, step)

            let lord = planetLord(of: dasaSign)
            guard let lordBody = h.graha(lord) else { return [] }
            let length = Double(NarayanaDasa.narayanaDasaLength(sign: dasaSign, lord: lordBody))
            entries.append(makeEntry(
                sign: dasaSign,
                start: sum,
                length: length,
                level: 1,
                description: signDescription(dasaSign),
                dasa: self
            ))
            sum += length
        }

        for index in 0..<12 {
            let first = entries[index]
            let shadowLength = 12.0 - first.length
            entries.append(makeEntry(
                sign: first.sign,
                start: sum,
                length: shadowLength,
                level: 1,
                description: first.description,
                dasa: self
            ))
            sum += shadowLength
        }
        return entries
    }

    public override func antarDasa(_ parent: DasaEntry) -> [DasaEntry] {
        let narayana = NarayanaDasa(h)
        narayana.copyOptions(from: self)
        return narayana.antarDasa(parent)
    }

    public override func descriptionText() -> String {
        "Lagna Kendradi Rasi Dasa seeded from \(signDescription(seedRasi))"
    }
}

// Routable through `VedicChart.dasa(.lagnaKendradiNew)` alongside the JHora
// `lagna_kendraadhi` engine. Matches the traditional reference (no JHora golden), so its
// id is in `DasaId.addedNewly`, not `DasaId.native`.
extension LagnaKendradiDasa: DasaDefinitionProvider {
    public static var definitions: [any DasaDefinition] {
        [RasiDasaDefinition(id: .lagnaKendradiNew, entrypoint: .mahaDasa)]
    }
}
extension LagnaKendradiDasa: DasaTimelineSourceContext {}
