
public struct TithiAshtottariDasa: NakshatraDasa, NakshatraSeedDasa {
    public let h: Horoscope
    public let dasaLords: NakshatraDasaLordCycle
    public var tithiOffset: Int = 1 {
        didSet {
            if !(1...30).contains(tithiOffset) {
                tithiOffset = oldValue
            }
        }
    }


    public var definition: NakshatraDasaDefinition {
        .init(
            id: .tithiAshtottari,
            entrypoint: .getDhasaBhukthi,
            seeding: .element(source: .tithi, span: 12.0, lordByElement: DasaElementMaps.tithi),
            childDivision: .proportional,
            defaultAntardhasaOption: .nextForward
        )
    }

    public init(_ h: Horoscope) {
        self.h = h
        self.dasaLords = AshtottariDasa(h).dasaLords
    }

    public func Description() -> String { "Tithi Astottari Dasa" }

    public func getStartBody() -> (any Graha)? { h.graha(.moon) }

    public func lordOfNakshatra(_ star: Nakshatra27) -> GrahaId {
        AshtottariDasa.LordOfNakshatra(star)
    }

    public func MahaDasa(cycle: Int = 0) -> [DasaEntry] {
        guard let moon = h.graha(.moon), let sun = h.graha(.sun) else { return [] }
        var tithi = moon.longi.sub(sun.longi)
        if calculationBehavior != .jhora {
            var offset = tithi.value
            while offset >= 12.0 { offset -= 12.0 }
            tithi = tithi.sub(Degree(offset))
        }
        return NakshatraDasaTimeline(lords: dasaLords).mahaDasaFromElement(
            longitude: tithi,
            dasa: self,
            span: 12.0,
            offset: tithiOffset,
            cycle: cycle,
            lordOfElement: VimsottariDasaSystem.lordOfTithi(at:)
        )
    }

    private var calculationBehavior: VedicCalculationOptions.CalculationBehavior {
        (h.ctx.calcOptions as? VedicCalculationOptions)?.calcBehavior ?? .traditional
    }
}

extension TithiAshtottariDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [NakshatraDasaDefinition(id: .tithiAshtottari, entrypoint: .getDhasaBhukthi, seeding: .element(source: .tithi, span: 12.0, lordByElement: DasaElementMaps.tithi), childDivision: .proportional, defaultAntardhasaOption: .nextForward)] } }
