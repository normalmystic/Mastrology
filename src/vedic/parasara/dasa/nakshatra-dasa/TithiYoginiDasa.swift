//
// Tithi-seeded Yogini dasa: the Yogini lord ring with a tithi (Moon−Sun
// elongation) seed instead of a nakshatra seed. Only `.jhora` mode; the shared
// `NakshatraSeedDasa` helper drives the timeline.

public struct TithiYoginiDasa: NakshatraSeedDasa {
    public let h: Horoscope
    public let dasaLords: NakshatraDasaLordCycle

    public init(_ h: Horoscope) {
        self.h = h
        self.dasaLords = YoginiDasa(h).dasaLords
    }

    public var definition: NakshatraDasaDefinition {
        .init(
            id: .tithiYogini,
            entrypoint: .getDhasaBhukthi,
            seeding: .element(source: .tithi, span: 12.0, lordByElement: DasaElementMaps.tithi),
            childDivision: .equal,
            baseCycleCount: 3,
            tribhagiDurationFactor: 1.0
        )
    }
}

extension TithiYoginiDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [NakshatraDasaDefinition(id: .tithiYogini, entrypoint: .getDhasaBhukthi, seeding: .element(source: .tithi, span: 12.0, lordByElement: DasaElementMaps.tithi), childDivision: .equal, baseCycleCount: 3, tribhagiDurationFactor: 1.0)] } }
