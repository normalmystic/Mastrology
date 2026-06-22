
public struct ShodashottariDasa: NakshatraDasa, NakshatraSeedDasa {
    private static let nakshatraLords: [GrahaId] = [.sun, .mars, .jupiter, .saturn, .kethu, .moon, .mercury, .venus]

    public let h: Horoscope
    public let dasaLords: NakshatraDasaLordCycle


    public var definition: NakshatraDasaDefinition {
        .init(
            id: .shodashottari,
            entrypoint: .getDhasaBhukthi,
            seeding: .nakshatraCyclic(seedLord: .sun, direction: 1),
            defaultSeedStar: 8,
            childDivision: .equal
        )
    }

    public init(_ h: Horoscope) {
        self.h = h
        self.dasaLords = Self.makeLordCycle()
    }

    public func Description() -> String {
        "Shodashottari Dasa Seeded from \(getStartBody()?.name ?? "Moon")"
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
        NakshatraDasaLordLookup.lord(of: star, anchoredAt: .Pushya, in: nakshatraLords)
    }

    private static func makeLordCycle() -> NakshatraDasaLordCycle {
        var cycle = NakshatraDasaLordCycle()
        cycle.add(.sun, length: 11)
        cycle.add(.mars, length: 12)
        cycle.add(.jupiter, length: 13)
        cycle.add(.saturn, length: 14)
        cycle.add(.kethu, length: 15)
        cycle.add(.moon, length: 16)
        cycle.add(.mercury, length: 17)
        cycle.add(.venus, length: 18)
        return cycle
    }
}

extension ShodashottariDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [NakshatraDasaDefinition(id: .shodashottari, entrypoint: .getDhasaBhukthi, seeding: .nakshatraCyclic(seedLord: .sun, direction: 1), defaultSeedStar: 8, childDivision: .equal)] } }
