
public struct ShatabdikaDasa: NakshatraDasa, NakshatraSeedDasa {
    private static let nakshatraLords: [GrahaId] = [.sun, .moon, .venus, .mercury, .jupiter, .mars, .saturn]

    public let h: Horoscope
    public let dasaLords: NakshatraDasaLordCycle


    public var definition: NakshatraDasaDefinition {
        .init(
            id: .satabdika,
            entrypoint: .getDhasaBhukthi,
            seeding: .nakshatraCyclic(seedLord: .sun, direction: 1),
            defaultSeedStar: 27,
            childDivision: .equal
        )
    }

    public init(_ h: Horoscope) {
        self.h = h
        self.dasaLords = Self.makeLordCycle()
    }

    public func Description() -> String {
        "Shatabdika Dasa Seeded from \(getStartBody()?.name ?? "Moon")"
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
        NakshatraDasaLordLookup.lord(of: star, anchoredAt: .Revati, in: nakshatraLords)
    }

    private static func makeLordCycle() -> NakshatraDasaLordCycle {
        var cycle = NakshatraDasaLordCycle()
        cycle.add(.sun, length: 5)
        cycle.add(.moon, length: 5)
        cycle.add(.venus, length: 10)
        cycle.add(.mercury, length: 10)
        cycle.add(.jupiter, length: 20)
        cycle.add(.mars, length: 20)
        cycle.add(.saturn, length: 30)
        return cycle
    }
}

extension ShatabdikaDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [NakshatraDasaDefinition(id: .satabdika, entrypoint: .getDhasaBhukthi, seeding: .nakshatraCyclic(seedLord: .sun, direction: 1), defaultSeedStar: 27, childDivision: .equal)] } }
