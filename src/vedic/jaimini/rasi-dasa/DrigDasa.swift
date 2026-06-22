
public final class DrigDasa: RasiDasaBase {
    public override init(_ horoscope: Horoscope) {
        super.init(horoscope, rasiRules: FindStronger.rulesNarayanaDasaRasi(in: horoscope))
    }

    public override func dasaLengthInYears() -> Double { 144 }

    private func dasaHelper(_ sign: ZodiacSign.Name) -> [ZodiacSign.Name] {
        let orderMoveable = [5, 8, 11]
        let orderFixed = [3, 6, 9]
        let orderDual = [4, 7, 10]
        var backward = !JaiminiSignMath.isOddFooted(sign)

        let order: [Int]
        switch sign.rawValue % 3 {
        case 1: order = orderMoveable
        case 2: order = orderFixed
        default: order = orderDual
        }

        var result = [JaiminiSignMath.add(sign, 1)]
        if !backward {
            for step in order {
                result.append(JaiminiSignMath.add(sign, step))
            }
        } else {
            for step in order.reversed() {
                result.append(JaiminiSignMath.add(sign, step))
            }
        }
        return result
    }

    public override func mahaDasa() -> [DasaEntry] {
        var order: [ZodiacSign.Name] = []
        let seed = JaiminiSignMath.add(seedSign(), 9)
        for index in 1...4 {
            order.append(contentsOf: dasaHelper(JaiminiSignMath.add(seed, index)))
        }

        var entries: [DasaEntry] = []
        var sum = 0.0
        for dasaSign in order.prefix(12) {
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
        return entries
    }

    public override func antarDasa(_ parent: DasaEntry) -> [DasaEntry] {
        let narayana = NarayanaDasa(h)
        narayana.copyOptions(from: self)
        return narayana.antarDasa(parent)
    }

    public override func descriptionText() -> String {
        "Drig Dasa seeded from \(signDescription(seedRasi))"
    }
}

// Routable through `VedicChart.dasa(.drigNew)` alongside the JHora `drig` wave.
// Matches the traditional reference (no JHora golden), so its id is in `DasaId.addedNewly`,
// not `DasaId.native`.
extension DrigDasa: DasaDefinitionProvider {
    public static var definitions: [any DasaDefinition] {
        [RasiDasaDefinition(id: .drigNew, entrypoint: .mahaDasa)]
    }
}
extension DrigDasa: DasaTimelineSourceContext {}
