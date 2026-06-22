
public final class NaisargikaGrahaDasaSP: NaisargikaGrahaDasa {
    public override init(_ horoscope: Horoscope) {
        super.init(horoscope)
    }

    public override func dasaLengthInYears() -> Double { 108 }

    public override func mahaDasa() -> [DasaEntry] {
        let order: [GrahaId] = [
            .moon, .mercury, .mars, .venus, .jupiter, .sun, .kethu, .rahu, .saturn,
        ]
        let cycleStart = dasaLengthInYears() * Double(cycle)
        var current = 0.0
        var entries: [DasaEntry] = []

        for _ in 0..<3 {
            for graha in order {
                entries.append(makeEntry(
                    graha: graha,
                    start: cycleStart + current,
                    length: 4,
                    level: 1,
                    description: displayName(graha)
                ))
                current += 4
            }
        }
        return entries
    }

    public override func descriptionText() -> String {
        "Naisargika Graha Dasa (SP)"
    }
}

extension NaisargikaGrahaDasaSP: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [GrahaDasaDefinition(id: .naisargikaGrahaSP, entrypoint: .mahaDasa)] } }

extension NaisargikaGrahaDasaSP: DasaTimelineSourceContext {}
