
public final class KarakaKendradiGrahaDasa: PlanetDasa {
    private let vimsottari = VimsottariDasaSystem.self

    public private(set) var seedBody: GrahaId = .sun
    public private(set) var grahaStrengths = OrderedGrahas()
    public private(set) var rasiStrengths: [OrderedZodiacHouses] = []

    public override init(_ horoscope: Horoscope) {
        super.init(horoscope)
        recalculate()
    }

    public func recalculate() {
        calculateSeedBody()
        calculateRasiStrengths()
        calculateGrahaStrengths()
    }

    public func calculateSeedBody() {
        let candidates: [GrahaId] = [.sun, .moon, .mars, .mercury, .jupiter, .venus, .saturn, .rahu]
        let sorted = BodyKarakaComparer.sort(candidates.compactMap { h.graha($0) })
        seedBody = sorted.first?.code ?? .sun
    }

    public func calculateRasiStrengths() {
        guard let seedSign = grahaSign(seedBody) else {
            rasiStrengths = []
            return
        }

        let kendra = [1, 4, 7, 10].map { JaiminiSignMath.add(seedSign, $0) }
        let panaphara = [2, 5, 8, 11].map { JaiminiSignMath.add(seedSign, $0) }
        let apoklima = [3, 6, 9, 12].map { JaiminiSignMath.add(seedSign, $0) }

        let finder = FindStronger(h, rasiRules: FindStronger.rulesKarakaKendradiGrahaDasaRasi(in: h))
        let ordered: [OrderedZodiacHouses] = [
            finder.getOrderedHouses(kendra),
            finder.getOrderedHouses(panaphara),
            finder.getOrderedHouses(apoklima),
        ]

        guard let saturnSign = grahaSign(.saturn), let ketuSign = grahaSign(.kethu) else {
            rasiStrengths = ordered
            return
        }

        var isForward = JaiminiSignMath.isOdd(seedSign)
        if saturnSign != ketuSign, saturnSign == seedSign {
            isForward = true
        } else if saturnSign != ketuSign, ketuSign == seedSign {
            isForward = false
        } else if saturnSign == ketuSign, saturnSign == seedSign {
            let tieBreaker = FindStronger(h, grahaRules: [.longitude])
            isForward = tieBreaker.cmpGraha(.saturn, .kethu, simpleLord: false)
        }

        rasiStrengths = [ordered[0]]
        if isForward {
            rasiStrengths.append(ordered[1])
            rasiStrengths.append(ordered[2])
        } else {
            rasiStrengths.append(ordered[2])
            rasiStrengths.append(ordered[1])
        }
    }

    public func calculateGrahaStrengths() {
        let finder = FindStronger(h, grahaRules: FindStronger.rulesKarakaKendradiGrahaDasaGraha(in: h))
        let base = BaseStrength(h, useSimpleLords: true)
        grahaStrengths = OrderedGrahas()
        for orderedSigns in rasiStrengths {
            for sign in orderedSigns.houses {
                for graha in finder.getOrderedGrahas(base.grahas(in: sign)) {
                    grahaStrengths.grahas.append(graha)
                }
            }
        }
    }

    public override func dasaLengthInYears() -> Double { 120 }

    public override func mahaDasa() -> [DasaEntry] {
        let cycleStart = dasaLengthInYears() * Double(cycle)
        var current = 0.0
        var entries: [DasaEntry] = []

        for graha in grahaStrengths.grahas {
            let length = lengthOfDasa(graha)
            entries.append(makeEntry(
                graha: graha,
                start: cycleStart + current,
                length: length,
                level: 1,
                description: shortName(graha)
            ))
            current += length
        }

        let firstPass = entries
        for entry in firstPass {
            var shadowLength = entry.length - vimsottari.lengthOfDasa(entry.graha)
            if shadowLength < 0 { shadowLength *= -1 }
            entries.append(makeEntry(
                graha: entry.graha,
                start: cycleStart + current,
                length: shadowLength,
                level: 1,
                description: shortName(entry.graha)
            ))
            current += shadowLength
        }
        return entries
    }

    public override func antarDasa(_ parent: DasaEntry) -> [DasaEntry] {
        var order: [GrahaId] = []
        var found = false
        for graha in grahaStrengths.grahas {
            if graha != parent.graha, !found { continue }
            found = true
            order.append(graha)
        }
        for graha in grahaStrengths.grahas {
            if graha == parent.graha { break }
            order.append(graha)
        }

        let antarLength = parent.length / 9.0
        var current = parent.startOffset
        var entries: [DasaEntry] = []
        for graha in order {
            entries.append(makeEntry(
                graha: graha,
                start: current,
                length: antarLength,
                level: parent.level + 1,
                description: parent.description + " " + shortName(graha)
            ))
            current += antarLength
        }
        return entries
    }

    public func lengthOfDasa(_ graha: GrahaId) -> Double {
        guard let body = h.graha(graha) else { return 0 }
        return Self.lengthOfDasa(h, graha, body: body)
    }

    public static func lengthOfDasa(_ horoscope: Horoscope, _ graha: GrahaId, body: any Graha) -> Double {
        KarakaKendradiGrahaDasaLength.lengthOfDasa(graha, body: body, in: horoscope)
    }

    public override func descriptionText() -> String {
        "Karaka Kendradi Graha Dasa seeded from \(displayName(seedBody))"
    }
}

extension KarakaKendradiGrahaDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [GrahaDasaDefinition(id: .karakaKendradiGraha, entrypoint: .mahaDasa)] } }

extension KarakaKendradiGrahaDasa: DasaTimelineSourceContext {}
