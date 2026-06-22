
public final class NaisargikaRasiDasa: RasiDasaBase {
    public enum ParamAyusType: Int, Sendable {
        case short
        case middle
        case long
    }

    public var paramAyus: ParamAyusType = .middle

    public override init(_ horoscope: Horoscope) {
        super.init(horoscope)
    }

    public override func dasaLengthInYears() -> Double {
        switch paramAyus {
        case .long: return 120
        case .middle: return 108
        default: return 96
        }
    }

    public override func mahaDasa() -> [DasaEntry] {
        let sequence = [4, 2, 8, 10, 12, 6, 5, 11, 1, 7, 9, 3]
        let shortLengths = [9, 7, 8]
        guard let lagnaSign = sign(of: .lagna) else { return [] }

        var entries: [DasaEntry] = []
        let cycleStart = dasaLengthInYears() * Double(cycle)
        var current = 0.0

        for step in sequence {
            let dasaSign = JaiminiSignMath.add(lagnaSign, step)
            let length: Double
            switch paramAyus {
            case .long:
                length = 10
            case .middle:
                length = 9
            default:
                length = Double(shortLengths[dasaSign.rawValue % 3])
            }
            entries.append(makeEntry(
                sign: dasaSign,
                start: cycleStart + current,
                length: length,
                level: 1,
                description: signDescription(dasaSign),
                dasa: self
            ))
            current += length
        }
        return entries
    }

    public override func antarDasa(_ parent: DasaEntry) -> [DasaEntry] {
 // TODO — unimplemented in Reference source
        []
    }

    public override func descriptionText() -> String {
        "Naisargika Rasi Dasa seeded from \(signDescription(seedRasi))"
    }
}

extension NaisargikaRasiDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [RasiDasaDefinition(id: .naisargikaRasi, entrypoint: .mahaDasa)] } }

extension NaisargikaRasiDasa: DasaTimelineSourceContext {}
