
public struct KaranaChaturashitiSamaDasa: NakshatraDasa, NakshatraSeedDasa {
    public let h: Horoscope
    public let dasaLords: NakshatraDasaLordCycle
 /// Reference exposes this misnamed flag but never reads it.
    public var useTithiRemainder: Bool = false
    public var karanaOffset: Int = 1


    public var definition: NakshatraDasaDefinition {
        .init(
            id: .karanaChaturaaseethiSama,
            entrypoint: .getDhasaBhukthi,
            seeding: .element(source: .karana, span: 6.0, lordByElement: DasaElementMaps.karana),
            childDivision: .equal
        )
    }

    public init(_ h: Horoscope) {
        self.h = h
        self.dasaLords = ChaturashitiSamaDasa(h).dasaLords
    }

    public func Description() -> String { "Karana Chaturashiti-Sama" }

    public func getStartBody() -> (any Graha)? { h.graha(.moon) }

    public func lordOfNakshatra(_ star: Nakshatra27) -> GrahaId {
        ChaturashitiSamaDasa.LordOfNakshatra(star)
    }

    public func MahaDasa(cycle: Int = 0) -> [DasaEntry] {
        guard let moon = h.graha(.moon), let sun = h.graha(.sun) else { return [] }
        let elongation = moon.longi.sub(sun.longi)
        let offset = FixNumber.withinRange(karanaOffset, lower: 1, upper: 30)
        return NakshatraDasaTimeline(lords: dasaLords).mahaDasaFromElement(
            longitude: elongation,
            dasa: self,
            span: 6.0,
            offset: offset,
            cycle: cycle,
            lordOfElement: VimsottariDasaSystem.lordOfKarana(at:)
        )
    }
}

extension KaranaChaturashitiSamaDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [NakshatraDasaDefinition(id: .karanaChaturaaseethiSama, entrypoint: .getDhasaBhukthi, seeding: .element(source: .karana, span: 6.0, lordByElement: DasaElementMaps.karana), childDivision: .equal)] } }
