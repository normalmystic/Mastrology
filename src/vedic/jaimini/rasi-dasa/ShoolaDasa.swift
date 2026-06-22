
public final class ShoolaDasa: RasiDasaBase {
    public override init(_ horoscope: Horoscope) {
        super.init(horoscope, rasiRules: FindStronger.rulesNarayanaDasaRasi(in: horoscope))
    }

    public override func dasaLengthInYears() -> Double { 108 }

    public func lengthOfDasa(_ sign: ZodiacSign.Name) -> Int { 9 }

    public override func mahaDasa() -> [DasaEntry] {
        var seed = seedSign()
        seed = findStrongerRasi(seventhStrengths, seed, JaiminiSignMath.add(seed, 7))

        var entries: [DasaEntry] = []
        var sum = 0.0
        let length = 9.0

        for index in 1...12 {
            let dasaSign = JaiminiSignMath.add(seed, index)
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

        applyCycleOffset(&entries, cycleLengthInYears: dasaLengthInYears())
        return entries
    }

    public override func antarDasa(_ parent: DasaEntry) -> [DasaEntry] {
        let first = parent.sign
        let stronger = findStrongerRasi(seventhStrengths, first, JaiminiSignMath.add(first, 7))

        var entries: [DasaEntry] = []
        var start = parent.startOffset
        let subLength = parent.length / 12.0

        for index in 1...12 {
            let dasaSign = JaiminiSignMath.add(stronger, index)
            entries.append(makeEntry(
                sign: dasaSign,
                start: start,
                length: subLength,
                level: parent.level + 1,
                description: "\(parent.description) \(signDescription(dasaSign))",
                dasa: self
            ))
            start += subLength
        }
        return entries
    }

    public override func descriptionText() -> String {
        "Shoola Dasa seeded from \(signDescription(seedRasi))"
    }
}

// Routable through `VedicChart.dasa(.shoolaNew)` alongside the JHora `shoola`
// wave. Matches the traditional reference (no JHora golden), so its id is in
// `DasaId.addedNewly`, not `DasaId.native`.
extension ShoolaDasa: DasaDefinitionProvider {
    public static var definitions: [any DasaDefinition] {
        [RasiDasaDefinition(id: .shoolaNew, entrypoint: .mahaDasa)]
    }
}
extension ShoolaDasa: DasaTimelineSourceContext {}
