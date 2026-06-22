
public final class MandookaDasa: RasiDasaBase {
    public override init(_ horoscope: Horoscope) {
        super.init(horoscope, rasiRules: FindStronger.rulesNavamsaDasaRasi(in: horoscope))
    }

    public override func dasaLengthInYears() -> Double { 96 }

    public func lengthOfDasa(_ sign: ZodiacSign.Name) -> Double {
        switch sign.rawValue % 3 {
        case 1: return 7
        case 2: return 8
        default: return 9
        }
    }

    public override func mahaDasa() -> [DasaEntry] {
        let sequence = [1, 3, 5, 7, 9, 11, 2, 4, 6, 8, 10, 12]
        var seed = seedSign()

        if JaiminiSignMath.isOdd(seed) {
            seed = JaiminiSignMath.add(seed, 3)
        } else {
            seed = JaiminiSignMath.addReverse(seed, 3)
        }

        var isZodiacal = true
        if !JaiminiSignMath.isOdd(seed) {
            isZodiacal = false
        }

        var entries: [DasaEntry] = []
        var sum = 0.0

        for step in sequence {
            let dasaSign = isZodiacal
                ? JaiminiSignMath.add(seed, step)
                : JaiminiSignMath.addReverse(seed, step)
            let length = lengthOfDasa(dasaSign)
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
        var stronger = JaiminiSignMath.add(parent.sign, 1)
        if !JaiminiSignMath.isOdd(stronger) {
            stronger = JaiminiSignMath.adarsaSign(stronger)
        }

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
        "Mandooka Dasa seeded from \(signDescription(seedRasi))"
    }
}

// Routable through `VedicChart.dasa(.mandookaNew)` alongside the JHora
// `mandooka` wave. Matches the traditional reference (no JHora golden), so its id is in
// `DasaId.addedNewly`, not `DasaId.native`.
extension MandookaDasa: DasaDefinitionProvider {
    public static var definitions: [any DasaDefinition] {
        [RasiDasaDefinition(id: .mandookaNew, entrypoint: .mahaDasa)]
    }
}
extension MandookaDasa: DasaTimelineSourceContext {}
