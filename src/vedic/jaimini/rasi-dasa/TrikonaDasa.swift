
public final class TrikonaDasa: RasiDasaBase {
    public var trikonaStrengths = OrderedZodiacHouses()

    public override init(_ horoscope: Horoscope) {
        super.init(horoscope, rasiRules: FindStronger.rulesNavamsaDasaRasi(in: horoscope))
    }

    public override func recalculate() {
        calculateTrikonaStrengths()
        calculateSeed()
        calculateExceptions()
        calculateSeventhStrengths()
        calculateCoLords()
    }

    private func calculateTrikonaStrengths() {
        let seed = seedSign()
        let trikona = [
            JaiminiSignMath.add(seed, 1),
            JaiminiSignMath.add(seed, 5),
            JaiminiSignMath.add(seed, 9),
        ]
        let finder = FindStronger(h, rasiRules: FindStronger.rulesNavamsaDasaRasi(in: h))
        trikonaStrengths = finder.getOrderedHouses(trikona)
    }

    public override func dasaLengthInYears() -> Double { 144 }

    public override func mahaDasa() -> [DasaEntry] {
        let sequence = [1, 5, 9, 2, 6, 10, 3, 7, 11, 4, 8, 12]
        var seed = seedSign()
        if let strongest = trikonaStrengths.houses.first {
            seed = strongest
        }
        seed = findStrongerRasi(seventhStrengths, seed, JaiminiSignMath.add(seed, 7))

        let isZodiacal = JaiminiSignMath.isOdd(seed)
        var entries: [DasaEntry] = []
        var sum = 0.0

        for step in sequence {
            let dasaSign = isZodiacal
                ? JaiminiSignMath.add(seed, step)
                : JaiminiSignMath.addReverse(seed, step)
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
        "Trikona Dasa seeded from \(signDescription(seedRasi))"
    }
}

// Routable through `VedicChart.dasa(.trikonaNew)` alongside the JHora `trikona`
// wave. Matches the traditional reference (no JHora golden), so its id is in
// `DasaId.addedNewly`, not `DasaId.native`.
extension TrikonaDasa: DasaDefinitionProvider {
    public static var definitions: [any DasaDefinition] {
        [RasiDasaDefinition(id: .trikonaNew, entrypoint: .mahaDasa)]
    }
}
extension TrikonaDasa: DasaTimelineSourceContext {}
