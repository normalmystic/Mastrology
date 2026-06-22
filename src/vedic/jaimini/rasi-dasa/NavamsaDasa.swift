
public final class NavamsaDasa: RasiDasaBase {
    public override init(_ horoscope: Horoscope) {
        super.init(horoscope, rasiRules: FindStronger.rulesNavamsaDasaRasi(in: horoscope))
    }

    public override func dasaLengthInYears() -> Double { 108 }

    public override func mahaDasa() -> [DasaEntry] {
        var seed = sign(of: .lagna) ?? .Unknown
        if !JaiminiSignMath.isOdd(seed) {
            seed = JaiminiSignMath.adarsaSign(seed)
        }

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
        "Navamsa Dasa seeded from \(signDescription(seedRasi))"
    }
}

// Routable through `VedicChart.dasa(.navamsaNew)` alongside the JHora `navamsa`
// wave. Matches the traditional reference (no JHora golden), so its id is in
// `DasaId.addedNewly`, not `DasaId.native`.
extension NavamsaDasa: DasaDefinitionProvider {
    public static var definitions: [any DasaDefinition] {
        [RasiDasaDefinition(id: .navamsaNew, entrypoint: .mahaDasa)]
    }
}
extension NavamsaDasa: DasaTimelineSourceContext {}
