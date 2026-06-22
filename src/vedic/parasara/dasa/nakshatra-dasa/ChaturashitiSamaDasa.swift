
public struct ChaturashitiSamaDasa: NakshatraDasa, NakshatraSeedDasa {
    private static let nakshatraLords: [GrahaId] = [.sun, .moon, .mars, .mercury, .jupiter, .venus, .saturn]

    public let h: Horoscope
    public let dasaLords: NakshatraDasaLordCycle


    public var definition: NakshatraDasaDefinition {
        .init(
            id: .chaturaaseetiSama,
            entrypoint: .getDhasaBhukthi,
            seeding: .nakshatraCyclic(seedLord: .sun, direction: 1),
            defaultSeedStar: 15,
            childDivision: .equal
        )
    }

    public init(_ h: Horoscope) {
        self.h = h
        self.dasaLords = Self.makeLordCycle()
    }

    public func Description() -> String {
        "Chaturashiti Sama Dasa Seeded from \(getStartBody()?.name ?? "Moon")"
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
        NakshatraDasaLordLookup.lord(of: star, anchoredAt: .Swati, in: nakshatraLords)
    }

    private static func makeLordCycle() -> NakshatraDasaLordCycle {
        var cycle = NakshatraDasaLordCycle()
        cycle.add(.sun, length: 12)
        cycle.add(.moon, length: 12)
        cycle.add(.mars, length: 12)
        cycle.add(.mercury, length: 12)
        cycle.add(.jupiter, length: 12)
        cycle.add(.venus, length: 12)
        cycle.add(.saturn, length: 12)
        return cycle
    }
}

extension ChaturashitiSamaDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [NakshatraDasaDefinition(id: .chaturaaseetiSama, entrypoint: .getDhasaBhukthi, seeding: .nakshatraCyclic(seedLord: .sun, direction: 1), defaultSeedStar: 15, childDivision: .equal)] } }
