
public struct VimsottariDasaAdvanced: NakshatraDasa {
    public enum StartBody: Int, Sendable {
        case lagna
        case moon
        case jupiter
        case utpanna
        case kshema
        case aadhaana
        case maandi
        case gulika
    }

    private enum StartBodyType {
        case planet
        case kalavela
    }

    public let h: Horoscope
    public let dasaLords: NakshatraDasaLordCycle

    public var divChart: DivisionalChart = .rasi
    public private(set) var seedBody: StartBody = .moon
    private var startBodyType: StartBodyType = .planet
    private var startBodyPlanet: GrahaId = .moon
    private var startBodyKalavela: VedicSpecialBody.Code.KalaVela = .maandi
    private var nakshatraOffset: Int = 1

    public init(_ horoscope: Horoscope) {
        self.h = horoscope
        self.dasaLords = VimsottariDasaSystem.lordCycle()

        let bhavaHoroscope = Self.bhavaProjectedHoroscope(horoscope)
        let finder = FindStronger(bhavaHoroscope, grahaRules: FindStronger.rulesVimsottariGraha(in: horoscope))
        let stronger = finder.strongerGraha(.moon, .lagna, simpleLord: false)
        let initialSeed: StartBody = stronger == .lagna ? .lagna : .moon
        self.seedBody = initialSeed
        self.startBodyType = .planet
        self.startBodyPlanet = initialSeed == .lagna ? .lagna : .moon
        self.nakshatraOffset = 1
    }

    public var seedBodyEnum: StartBody {
        get { seedBody }
        set { applySeedBody(newValue) }
    }

    public func Description() -> String {
        "Vimsottari Dasa Seeded from \(seedBody)"
    }

    public func getStartBody() -> (any Graha)? {
        switch startBodyType {
        case .planet:
            return h.graha(startBodyPlanet)
        case .kalavela:
            return nil
        }
    }

    public func lordOfNakshatra(_ star: Nakshatra27) -> GrahaId {
        VimsottariDasaSystem.LordOfNakshatra(star)
    }

    public static func LordOfNakshatra(_ star: Nakshatra27) -> GrahaId {
        VimsottariDasaSystem.LordOfNakshatra(star)
    }

    public func MahaDasa(cycle: Int = 0) -> [DasaEntry] {
        guard let seed = extrapolatedStartLongitude() else { return [] }
        return VimsottariDasaSystem.mahaDasa(
            seed: seed,
            dasa: self,
            nakshatraOffset: nakshatraOffset,
            cycle: cycle
        )
    }

    private mutating func applySeedBody(_ value: StartBody) {
        seedBody = value
        switch value {
        case .lagna:
            startBodyType = .planet
            startBodyPlanet = .lagna
            nakshatraOffset = 1
        case .jupiter:
            startBodyType = .planet
            startBodyPlanet = .jupiter
            nakshatraOffset = 1
        case .moon:
            startBodyType = .planet
            startBodyPlanet = .moon
            nakshatraOffset = 1
        case .utpanna:
            startBodyType = .planet
            startBodyPlanet = .moon
            nakshatraOffset = 5
        case .kshema:
            startBodyType = .planet
            startBodyPlanet = .moon
            nakshatraOffset = 4
        case .aadhaana:
            startBodyType = .planet
            startBodyPlanet = .moon
            nakshatraOffset = 8
        case .maandi:
            startBodyType = .kalavela
            startBodyKalavela = .maandi
            nakshatraOffset = 1
        case .gulika:
            startBodyType = .kalavela
            startBodyKalavela = .gulika
            nakshatraOffset = 1
        }
    }

    private func extrapolatedStartLongitude() -> Degree? {
        switch startBodyType {
        case .kalavela:
            var horoscope = h
            if !horoscope.bodies.contains(where: { body in
                guard let special = body as? VedicSpecialBody else { return false }
                if case .kalaVela(startBodyKalavela) = special.code { return true }
                return false
            }) {
                VedicSpecialBodyGenerator.populateAuxiliaryPositioned(into: &horoscope)
            }
            guard let body = horoscope.bodies.compactMap({ $0 as? VedicSpecialBody }).first(where: {
                if case .kalaVela(startBodyKalavela) = $0.code { return true }
                return false
            }) else { return nil }
            return Self.extrapolateLongitude(body.sidereal.longitude, chart: divChart)
        case .planet:
            guard let longitude = h.graha(startBodyPlanet)?.sidereal.longitude else { return nil }
            return Self.extrapolateLongitude(longitude, chart: divChart)
        }
    }

    private static func extrapolateLongitude(_ longitude: Degree, chart: DivisionalChart) -> Degree {
        if chart.kind == .rasi { return longitude }
        return Varga.extrapolatedLongitude(from: chart.position(of: longitude))
    }

    private static func bhavaProjectedHoroscope(_ horoscope: Horoscope) -> Horoscope {
        let chart = VedicChart(horoscope)
        var projected = Horoscope(moment: horoscope.moment, ctx: horoscope.ctx)
        projected.houses = horoscope.houses

        for graha in horoscope.grahas {
            let offset = graha.sidereal.longitude.value.truncatingRemainder(dividingBy: 30.0)
            let signNumber = chart.bhavaSign(of: graha.code)
                ?? graha.sidereal.longitude.toZodiacSignNumber()
            let longitude = Double(signNumber - 1) * 30.0 + offset
            let position = Position(longitude: longitude)
            projected.add(VedicGraha(graha.code, tropical: position, sidereal: position))
        }

        for body in horoscope.bodies {
            if let special = body as? VedicSpecialBody {
                projected.add(special)
            }
        }

        return projected
    }
}

extension VimsottariDasaAdvanced: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [GrahaDasaDefinition(id: .vimsottariAdvanced, entrypoint: .mahaDasa)] } }

extension VimsottariDasaAdvanced: DasaTimelineSourceContext {
    public func timelineEntries() throws -> [any DasaTimelineEntry] {
        MahaDasa(cycle: 0).map { $0.withParentDasa(definition.id) }
    }
}
