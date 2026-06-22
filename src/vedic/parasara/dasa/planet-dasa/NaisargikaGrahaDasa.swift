
public class NaisargikaGrahaDasa: PlanetDasa {
    public var lordAqu: GrahaId = .saturn
    public var lordSco: GrahaId = .mars
    public var grahaStrengths: [OrderedGrahas] = []
    public var rasiStrengths: [OrderedZodiacHouses] = []

    public var excludeNodes: Bool = true
    public var excludeDasaLord: Bool = true
    public var exclude3_10: Bool = false
    public var exclude2_6_11_12: Bool = false

    public override init(_ horoscope: Horoscope) {
        super.init(horoscope)
        recalculate()
    }

    public func recalculate() {
        let coLordFinder = FindStronger(h, grahaRules: FindStronger.rulesStrongerCoLord(in: h))
        lordSco = coLordFinder.strongerGraha(.mars, .kethu, simpleLord: true)
        lordAqu = coLordFinder.strongerGraha(.saturn, .rahu, simpleLord: true)
        calculateRasiStrengths()
        calculateGrahaStrengths()
    }

    public func calculateRasiStrengths() {
        guard let lagnaSign = grahaSign(.lagna) else {
            rasiStrengths = []
            return
        }
        let finder = FindStronger(h, rasiRules: FindStronger.rulesNaisargikaDasaRasi(in: h))
        rasiStrengths = finder.resultsZodiacKendras(lagnaSign)
    }

    public func calculateGrahaStrengths() {
        let finder = FindStronger(h, grahaRules: FindStronger.rulesNaisargikaDasaGraha(in: h))
        let base = BaseStrength(h, useSimpleLords: true)
        grahaStrengths = rasiStrengths.map { orderedSigns in
            let ordered = OrderedGrahas()
            for sign in orderedSigns.houses {
                for graha in finder.getOrderedGrahas(base.grahas(in: sign)) {
                    ordered.grahas.append(graha)
                }
            }
            return ordered
        }
    }

    public override func dasaLengthInYears() -> Double { 120 }

    public override func mahaDasa() -> [DasaEntry] {
        let order: [GrahaId] = [.moon, .mars, .mercury, .venus, .jupiter, .sun, .saturn, .lagna]
        let cycleStart = dasaLengthInYears() * Double(cycle)
        var current = 0.0
        var entries: [DasaEntry] = []

        for graha in order {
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
        return entries
    }

    public override func antarDasa(_ parent: DasaEntry) -> [DasaEntry] {
        guard let dasaSign = grahaSign(parent.graha) else { return [] }

        let orderedAntar = OrderedGrahas()
        let kendraStart = FixNumber.withinRange_ExcludeUpper(dasaSign.rawValue % 3, lower: 0, upper: 3)

        for index in kendraStart...2 {
            orderedAntar.grahas.append(contentsOf: grahaStrengths[index].grahas)
        }
        for index in 0..<kendraStart {
            orderedAntar.grahas.append(contentsOf: grahaStrengths[index].grahas)
        }

        let size = orderedAntar.grahas.count
        var antarLengths = [Double](repeating: 0, count: size)
        var totalAntarLengths = 0.0

        for index in 0..<size {
            let graha = orderedAntar.grahas[index]
            if excludeGraha(parent, graha) { continue }

            guard let antarSign = grahaSign(graha) else { continue }
            let diff = numHousesBetween(dasaSign, antarSign)

            switch diff {
            case 7:
                antarLengths[index] = 12
            case 1:
                antarLengths[index] = 42
            case 4, 8:
                antarLengths[index] = 21
            case 5, 9:
                antarLengths[index] = 28
            case 2, 3, 6, 10, 11, 12:
                antarLengths[index] = 84
            default:
                assertionFailure("Naisargika Dasa Antardasa lengths Internal Error 1")
                continue
            }
            totalAntarLengths += antarLengths[index]
        }

        var current = parent.startOffset
        var entries: [DasaEntry] = []
        for index in 0..<size {
            let graha = orderedAntar.grahas[index]
            if excludeGraha(parent, graha) { continue }

            let length = (antarLengths[index] / totalAntarLengths) * parent.length
            let description = parent.description + " " + shortName(graha)
            entries.append(makeEntry(
                graha: graha,
                start: current,
                length: length,
                level: parent.level + 1,
                description: description
            ))
            current += length
        }
        return entries
    }

    public func lengthOfDasa(_ graha: GrahaId) -> Double {
        switch graha {
        case .sun: return 20
        case .moon: return 1
        case .mars: return 2
        case .mercury: return 9
        case .jupiter: return 18
        case .venus: return 20
        case .saturn: return 50
        case .lagna: return 0
        default: return 0
        }
    }

    public override func descriptionText() -> String {
        "Naisargika Graha Dasa (SR)"
    }

    private func excludeGraha(_ parent: DasaEntry, _ graha: GrahaId) -> Bool {
        if excludeDasaLord, graha == parent.graha { return true }
        if excludeNodes, graha == .rahu || graha == .kethu { return true }

        if exclude3_10 || exclude2_6_11_12 {
            guard let dasaSign = grahaSign(parent.graha),
                  let antarSign = grahaSign(graha) else { return false }
            let diff = numHousesBetween(dasaSign, antarSign)
            if exclude3_10, diff == 3 || diff == 10 { return true }
            if exclude2_6_11_12, [2, 6, 11, 12].contains(diff) { return true }
        }
        return false
    }
}

// `NaisargikaGrahaDasa` is the base of `NaisargikaGrahaDasaSP` (which already
// conforms with id `naisargika_graha_sp`), so conforming the base directly would
// be a redundant conformance. The traditional Sanjay-Rath planet dasa is instead
// routed through this thin subclass — identical math, distinct routable id.
// Reachable via `VedicChart.dasa(.naisargikaGrahaNew)` alongside the JHora
// `naisargika` engine. Matches the traditional reference (no JHora golden), so its id is
// in `DasaId.addedNewly`, not `DasaId.native`.
public final class NaisargikaGrahaDasaNew: NaisargikaGrahaDasa {}

extension NaisargikaGrahaDasaNew: DasaDefinitionProvider {
    public static var definitions: [any DasaDefinition] {
        [GrahaDasaDefinition(id: .naisargikaGrahaNew, entrypoint: .mahaDasa)]
    }
}
extension NaisargikaGrahaDasaNew: DasaTimelineSourceContext {}
