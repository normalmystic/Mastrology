
public final class NarayanaSamaDasa: NarayanaDasa {
    public override init(_ horoscope: Horoscope) {
        super.init(horoscope)
        isSamaDasa = true
    }

    public override func descriptionText() -> String {
        "Narayana Sama Dasa seeded from \(signDescription(seedRasi))"
    }
}

extension NarayanaSamaDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [RasiDasaDefinition(id: .narayanaSama, entrypoint: .mahaDasa)] } }

extension NarayanaSamaDasa: DasaTimelineSourceContext {}
