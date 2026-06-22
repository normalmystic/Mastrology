
public final class NirayaanaShoolaDasa: RasiDasaBase {
    public override init(_ horoscope: Horoscope) {
        super.init(horoscope, rasiRules: FindStronger.rulesNarayanaDasaRasi(in: horoscope))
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
        var seed = JaiminiSignMath.add(seedSign(), 2)
        seed = findStrongerRasi(seventhStrengths, seed, JaiminiSignMath.add(seed, 7))
        let isForward = JaiminiSignMath.isOdd(seed)

        var entries: [DasaEntry] = []
        var sum = 0.0

        for index in 1...12 {
            let dasaSign = isForward
                ? JaiminiSignMath.add(seed, index)
                : JaiminiSignMath.addReverse(seed, index)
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
        let narayana = NarayanaDasa(h)
        narayana.copyOptions(from: self)
        return narayana.antarDasa(parent)
    }

    public override func descriptionText() -> String {
        "Nirayaana Shoola Dasa seeded from \(signDescription(seedRasi))"
    }
}

extension NirayaanaShoolaDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [RasiDasaDefinition(id: .nirayaanaShoola, entrypoint: .mahaDasa)] } }

extension NirayaanaShoolaDasa: DasaTimelineSourceContext {}
