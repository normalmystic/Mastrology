
public class NarayanaDasa: RasiDasaBase {
    var isSamaDasa = false

    public override init(_ horoscope: Horoscope) {
        super.init(horoscope, rasiRules: FindStronger.rulesNarayanaDasaRasi(in: horoscope))
    }

    public static func narayanaDasaLength(sign: ZodiacSign.Name, lord: any Graha) -> Int {
        NarayanaDasaLength.length(sign: sign, lord: lord)
    }

    public func dasaLength(for sign: ZodiacSign.Name) -> Double? {
        if isSamaDasa { return 12 }
        guard let lordBody = h.graha(lord(of: sign)) else { return nil }
        return Double(Self.narayanaDasaLength(sign: sign, lord: lordBody))
    }

    public override func dasaLengthInYears() -> Double { 144 }

    public override func mahaDasa() -> [DasaEntry] {
        let orderMoveable = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]
        let orderFixed = [1, 6, 11, 4, 9, 2, 7, 12, 5, 10, 3, 8]
        let orderDual = [1, 5, 9, 10, 2, 6, 7, 11, 3, 4, 8, 12]

        var entries: [DasaEntry] = []
        var backward = true

        var order: [Int]
        switch seedSign().rawValue % 3 {
        case 1: order = orderMoveable
        case 2: order = orderFixed
        default: order = orderDual
        }

        var seed = seedSign()
        seed = findStrongerRasi(seventhStrengths, seed, JaiminiSignMath.add(seed, 7))

        let ninth = JaiminiSignMath.add(seed, 9)
        if JaiminiSignMath.isOddFooted(ninth) {
            backward = false
        }

        if saturnExceptionApplies(seed) {
            order = orderMoveable
            backward = false
        } else if ketuExceptionApplies(seed) {
            backward = !backward
        }

        var sum = 0.0
        for index in 0..<12 {
            let dasaSign = backward
                ? JaiminiSignMath.addReverse(seed, order[index])
                : JaiminiSignMath.add(seed, order[index])
            guard let length = dasaLength(for: dasaSign) else { return [] }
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

        if !isSamaDasa {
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
        }

        applyCycleOffset(&entries, cycleLengthInYears: dasaLengthInYears())
        return entries
    }

    public override func antarDasa(_ parent: DasaEntry) -> [DasaEntry] {
        var first = parent.sign
        var stronger = JaiminiSignMath.add(first, 1)
        stronger = findStrongerRasi(seventhStrengths, stronger, JaiminiSignMath.add(stronger, 7))

        guard let lordBody = h.graha(lord(of: stronger)) else { return [] }
        let lordSign = lordBody.sidereal.sign?.code ?? lordBody.sidereal.longitude.toZodiacSignCode()
        var backward = lordSign.rawValue % 2 == 0

        var entries: [DasaEntry] = []
        var start = parent.startOffset
        let subLength = parent.length / 12.0

        for index in 1...12 {
            let dasaSign = backward
                ? JaiminiSignMath.addReverse(lordSign, index)
                : JaiminiSignMath.add(lordSign, index)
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
        "Narayana Dasa seeded from \(signDescription(seedRasi))"
    }
}

// `NarayanaDasa` is the base of `NarayanaSamaDasa` (which already conforms with
// id `narayana_sama`), so conforming the base directly would be a redundant
// conformance. The traditional Narayana timeline is instead routed through this
// thin subclass — identical math, distinct routable id. Reachable via
// `VedicChart.dasa(.narayanaNew)` alongside the JHora `narayana` wave. Matches
// the traditional reference (no JHora golden), so its id is in `DasaId.addedNewly`.
public final class NarayanaDasaNew: NarayanaDasa {}

extension NarayanaDasaNew: DasaDefinitionProvider {
    public static var definitions: [any DasaDefinition] {
        [RasiDasaDefinition(id: .narayanaNew, entrypoint: .mahaDasa)]
    }
}
extension NarayanaDasaNew: DasaTimelineSourceContext {}
