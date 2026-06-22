
public struct AshtottariDasa: NakshatraDasa, NakshatraSeedDasa {
    public let h: Horoscope
    public let dasaLords: NakshatraDasaLordCycle


    public var definition: NakshatraDasaDefinition {
        .init(
            id: .ashtottari,
            entrypoint: .getAshtottariDhasaBhukthi,
            seeding: .nakshatraAshtottari,
            defaultSeedStar: 6,
            childDivision: .proportional,
            tribhagiCycleMultiplier: 1
        )
    }

    public init(_ h: Horoscope) {
        self.h = h
        self.dasaLords = Self.makeLordCycle()
    }

    public func Description() -> String {
        "Ashtottari Dasa Seeded from \(getStartBody()?.name ?? "Moon")"
    }

    public func getStartBody() -> (any Graha)? { h.graha(.moon) }

    public func lordOfNakshatra(_ star: Nakshatra27) -> GrahaId {
        Self.LordOfNakshatra(star.code)
    }

    public static func LengthOfDasa(_ graha: GrahaId) -> Double {
        makeLordCycle().length(of: graha)
    }

    public static func LordOfNakshatra(_ star: Nakshatra27) -> GrahaId {
        LordOfNakshatra(star.code)
    }

    public static func LordOfNakshatra(_ star: Nakshatra27.Name) -> GrahaId {
        switch star {
        case .Aswini, .Bharani, .UttaraBhadra, .Revati: return .rahu
        case .Krittika, .Rohini, .Mrigarirsa: return .venus
        case .Aridra, .Punarvasu, .Pushya, .Aslesha: return .sun
        case .Makha, .PoorvaPhalguni, .UttaraPhalguni: return .moon
        case .Hasta, .Chittra, .Swati, .Vishaka: return .mars
        case .Anuradha, .Jyestha, .Moola: return .mercury
        case .PoorvaShada, .UttaraShada, .Sravana: return .saturn
        case .Dhanishta, .Satabisha, .PoorvaBhadra: return .jupiter
        case .Unknown: return .lagna
        }
    }

    private static func makeLordCycle() -> NakshatraDasaLordCycle {
        var cycle = NakshatraDasaLordCycle()
        cycle.add(.sun, length: 6)
        cycle.add(.moon, length: 15)
        cycle.add(.mars, length: 8)
        cycle.add(.mercury, length: 17)
        cycle.add(.saturn, length: 10)
        cycle.add(.jupiter, length: 19)
        cycle.add(.rahu, length: 12)
        cycle.add(.venus, length: 21)
        return cycle
    }
}

extension AshtottariDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [NakshatraDasaDefinition(id: .ashtottari, entrypoint: .getAshtottariDhasaBhukthi, seeding: .nakshatraAshtottari, defaultSeedStar: 6, childDivision: .proportional, tribhagiCycleMultiplier: 1)] } }
