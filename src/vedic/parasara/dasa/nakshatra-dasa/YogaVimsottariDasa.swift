
public struct YogaVimsottariDasa: NakshatraDasa, NakshatraSeedDasa {
    public let h: Horoscope
    public let dasaLords: NakshatraDasaLordCycle
 /// Reference exposes this flag but never reads it.
    public var useYogaRemainder: Bool = false


    public var definition: NakshatraDasaDefinition {
        .init(
            id: .yogaVimsottari,
            entrypoint: .getDhasaBhukthi,
            seeding: .element(source: .yoga, span: 360.0 / 27.0, lordByElement: DasaElementMaps.yoga),
            childDivision: .proportional
        )
    }

    public init(_ h: Horoscope) {
        self.h = h
        self.dasaLords = VimsottariDasaSystem.lordCycle()
    }

    public func Description() -> String { "Yoga Vimsottari Dasa" }

    public func getStartBody() -> (any Graha)? { h.graha(.moon) }

    public func lordOfNakshatra(_ star: Nakshatra27) -> GrahaId {
        VimsottariDasaSystem.LordOfNakshatra(star)
    }

    public func MahaDasa(cycle: Int = 0) -> [DasaEntry] {
        guard let sun = h.graha(.sun), let moon = h.graha(.moon) else { return [] }
        let sum = sun.longi.add(moon.longi)
        return VimsottariDasaSystem.yogaDasa(sum: sum, dasa: self, cycle: cycle)
    }
}

extension YogaVimsottariDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [NakshatraDasaDefinition(id: .yogaVimsottari, entrypoint: .getDhasaBhukthi, seeding: .element(source: .yoga, span: 13.333333333333334, lordByElement: DasaElementMaps.yoga), childDivision: .proportional)] } }
