
public final class SuDasa: RasiDasaBase {
    private let order = [0, 1, 4, 7, 10, 2, 5, 8, 11, 3, 6, 9, 12]

    public override init(_ horoscope: Horoscope) {
        super.init(horoscope, rasiRules: FindStronger.rulesNarayanaDasaRasi(in: horoscope))
    }

    public override func dasaLengthInYears() -> Double { 144 }

    private func shreeLagnaSign() -> ZodiacSign.Name? {
        h.bodies.compactMap { $0 as? VedicSpecialBody }
            .first { $0.code == .specialLagna(.shree) }
            .map { $0.sidereal.sign?.code ?? $0.sidereal.longitude.toZodiacSignCode() }
    }

    public override func mahaDasa() -> [DasaEntry] {
        guard let shreeLagna = shreeLagnaSign(),
              let shreeBody = h.bodies.compactMap({ $0 as? VedicSpecialBody }).first(where: { $0.code == .specialLagna(.shree) })
        else { return [] }

        var seed = shreeLagna
        seed = findStrongerRasi(seventhStrengths, seed, JaiminiSignMath.add(seed, 7))
        let isForward = JaiminiSignMath.isOdd(seed)

        var entries: [DasaEntry] = []
        var sum = 0.0

        for index in 1...12 {
            let dasaSign = isForward
                ? JaiminiSignMath.add(seed, order[index])
                : JaiminiSignMath.addReverse(seed, order[index])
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
                description: signDescription(first.sign),
                dasa: self
            ))
            sum += shadowLength
        }

        var cycleLength = Double(cycle) * dasaLengthInYears()
        let offsetWithinSign = shreeBody.sidereal.longitude.value - shreeBody.sidereal.longitude.toZodiacSignBase()
        let offsetLength = (offsetWithinSign / 30.0) * (entries.first?.length ?? 0)
        cycleLength -= offsetLength
        for index in entries.indices {
            entries[index].startOffset += cycleLength
        }
        return entries
    }

    public override func antarDasa(_ parent: DasaEntry) -> [DasaEntry] {
        let seed = parent.sign
        let subLength = parent.length / 12.0
        var sum = parent.startOffset
        var entries: [DasaEntry] = []

        for index in 1...12 {
            let dasaSign = JaiminiSignMath.addReverse(seed, order[index])
            entries.append(makeEntry(
                sign: dasaSign,
                start: sum,
                length: subLength,
                level: parent.level + 1,
                description: "\(parent.description) \(signDescription(dasaSign))",
                dasa: self
            ))
            sum += subLength
        }
        return entries
    }

    public override func descriptionText() -> String {
        "Su Dasa seeded from \(signDescription(seedRasi))"
    }
}

extension SuDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [RasiDasaDefinition(id: .su, entrypoint: .mahaDasa)] } }

extension SuDasa: DasaTimelineSourceContext {}
