
public struct DwisaptatiSamaDasa: NakshatraDasa, NakshatraSeedDasa {
    private static let nakshatraLords: [GrahaId] = [.sun, .moon, .mars, .mercury, .jupiter, .venus, .saturn, .rahu]

    public let h: Horoscope
    public let dasaLords: NakshatraDasaLordCycle


    public var definition: NakshatraDasaDefinition {
        .init(
            id: .dwisatpathi,
            entrypoint: .getDhasaBhukthi,
            seeding: .nakshatraCyclic(seedLord: .sun, direction: 1),
            defaultSeedStar: 19,
            childDivision: .equal,
            baseCycleCount: 2
        )
    }

    public init(_ h: Horoscope) {
        self.h = h
        self.dasaLords = Self.makeLordCycle()
    }

    public func Description() -> String {
        "Dwisaptati Sama Dasa Seeded from \(getStartBody()?.name ?? "Moon")"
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
        NakshatraDasaLordLookup.lord(of: star, anchoredAt: .Moola, in: nakshatraLords)
    }

    private static func makeLordCycle() -> NakshatraDasaLordCycle {
        var cycle = NakshatraDasaLordCycle()
        cycle.add(.sun, length: 9)
        cycle.add(.moon, length: 9)
        cycle.add(.mars, length: 9)
        cycle.add(.mercury, length: 9)
        cycle.add(.jupiter, length: 9)
        cycle.add(.venus, length: 9)
        cycle.add(.saturn, length: 9)
        cycle.add(.rahu, length: 9)
        return cycle
    }
}

extension DwisaptatiSamaDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [NakshatraDasaDefinition(id: .dwisatpathi, entrypoint: .getDhasaBhukthi, seeding: .nakshatraCyclic(seedLord: .sun, direction: 1), defaultSeedStar: 19, childDivision: .equal, baseCycleCount: 2)] } }
