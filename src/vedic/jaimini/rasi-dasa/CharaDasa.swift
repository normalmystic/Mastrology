
public final class CharaDasa: RasiDasaBase {
    public override init(_ horoscope: Horoscope) {
        super.init(horoscope, rasiRules: FindStronger.rulesNavamsaDasaRasi(in: horoscope))
    }

    public override func dasaLengthInYears() -> Double { 144 }

    public override func mahaDasa() -> [DasaEntry] {
        var seed = seedSign()
        seed = findStrongerRasi(seventhStrengths, seed, JaiminiSignMath.add(seed, 7))

        let isZodiacal = JaiminiSignMath.isOddFooted(JaiminiSignMath.add(seed, 9))
        var entries: [DasaEntry] = []
        var sum = 0.0

        for index in 1...12 {
            let dasaSign = isZodiacal
                ? JaiminiSignMath.add(seed, index)
                : JaiminiSignMath.addReverse(seed, index)
            guard let lordBody = h.graha(lord(of: dasaSign)) else { return [] }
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

        applyCycleOffset(&entries, cycleLengthInYears: dasaLengthInYears())
        return entries
    }

    public override func antarDasa(_ parent: DasaEntry) -> [DasaEntry] {
        let narayana = NarayanaDasa(h)
        narayana.copyOptions(from: self)
        return narayana.antarDasa(parent)
    }

    public override func descriptionText() -> String {
        "Chara Dasa seeded from \(signDescription(seedRasi))"
    }
}

// Routable through `VedicChart.dasa(.charaNew)` alongside the JHora `chara`
// wave. Matches the traditional reference (no JHora golden), so its id is in
// `DasaId.addedNewly`, not `DasaId.native`.
extension CharaDasa: DasaDefinitionProvider {
    public static var definitions: [any DasaDefinition] {
        [RasiDasaDefinition(id: .charaNew, entrypoint: .mahaDasa)]
    }
}
extension CharaDasa: DasaTimelineSourceContext {}
