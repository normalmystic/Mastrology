
public final class MoolaDasa: PlanetDasa {
    private let vimsottari = VimsottariDasaSystem.self

    public var seedBody: GrahaId = .sun
    public var grahaStrengths = OrderedGrahas()
    public var rasiStrengths: [OrderedZodiacHouses] = []

    public override init(_ horoscope: Horoscope) {
        super.init(horoscope)
        recalculate()
    }

    public func recalculate() {
        calculateRasiStrengths()
        calculateGrahaStrengths()
    }

    public func calculateRasiStrengths() {
        guard let seedSign = grahaSign(seedBody) else {
            rasiStrengths = []
            return
        }

        let kendra = [1, 4, 7, 10].map { JaiminiSignMath.add(seedSign, $0) }
        let panaphara = [2, 5, 8, 11].map { JaiminiSignMath.add(seedSign, $0) }
        let apoklima = [3, 6, 9, 12].map { JaiminiSignMath.add(seedSign, $0) }

        let finder = FindStronger(h, rasiRules: FindStronger.rulesMoolaDasaRasi(in: h))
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
        let finder = FindStronger(h, grahaRules: FindStronger.rulesNaisargikaDasaGraha(in: h))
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
                description: displayName(graha)
            ))
            current += length
        }

        let firstPass = entries
        for entry in firstPass {
            let shadowLength = entry.length - vimsottari.lengthOfDasa(entry.graha)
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

        var current = parent.startOffset
        var entries: [DasaEntry] = []
        for graha in order {
            let length = vimsottari.lengthOfDasa(graha) / vimsottari.lordCycle().totalLength * parent.length
            entries.append(makeEntry(
                graha: graha,
                start: current,
                length: length,
                level: parent.level + 1,
                description: parent.description + " " + shortName(graha)
            ))
            current += length
        }
        return entries
    }

    public func lengthOfDasa(_ graha: GrahaId) -> Double {
        guard let body = h.graha(graha) else { return 0 }

        let grahaSign = VedicPlanetAttributes.sign(of: body)
        var moolaTrikona = VedicPlanetAttributes.moolaTrikonaSign(of: graha)
        if graha == .rahu { moolaTrikona = .aquarius }
        if graha == .kethu { moolaTrikona = .scorpio }

        var length = Double(numHousesBetween(grahaSign, moolaTrikona) - 1)

        if VedicPlanetAttributes.isExalted(body) {
            length += 1
        } else if VedicPlanetAttributes.isDebilitated(body) {
            length -= 1
        }

        length = vimsottari.lengthOfDasa(graha) - length
        if length == 0 {
            length = vimsottari.lengthOfDasa(graha)
        } else if length < 0 {
            length *= -1
        }
        return length
    }

    public override func descriptionText() -> String {
        "Moola Dasa seeded from \(displayName(seedBody))"
    }
}

extension MoolaDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [GrahaDasaDefinition(id: .moola, entrypoint: .mahaDasa)] } }

extension MoolaDasa: DasaTimelineSourceContext {}
