
public struct YoginiDasa: NakshatraDasa, NakshatraSeedDasa {
    private static let nakshatraLords: [GrahaId] = [.moon, .sun, .jupiter, .mars, .mercury, .saturn, .venus, .rahu]

    public let h: Horoscope
    public let dasaLords: NakshatraDasaLordCycle


    public var definition: NakshatraDasaDefinition {
        .init(
            id: .yogini,
            entrypoint: .getDhasaBhukthi,
            seeding: .nakshatraCyclic(seedLord: .sun, direction: 1),
            defaultSeedStar: 7,
            childDivision: .equal,
            baseCycleCount: 3,
            tribhagiDurationFactor: 1.0
        )
    }

    public init(_ h: Horoscope) {
        self.h = h
        self.dasaLords = Self.makeLordCycle()
    }

    public func Description() -> String {
        "Yogini Dasa Seeded from \(getStartBody()?.name ?? "Moon")"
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
        var index = (star.rawValue + 3) % 8
        if index == 0 { index = 8 }
        return nakshatraLords[index - 1]
    }

    private static func makeLordCycle() -> NakshatraDasaLordCycle {
        var cycle = NakshatraDasaLordCycle()
        cycle.add(.moon, length: 1)
        cycle.add(.sun, length: 2)
        cycle.add(.jupiter, length: 3)
        cycle.add(.mars, length: 4)
        cycle.add(.mercury, length: 5)
        cycle.add(.saturn, length: 6)
        cycle.add(.venus, length: 7)
        cycle.add(.rahu, length: 8)
        return cycle
    }
}

extension YoginiDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [NakshatraDasaDefinition(id: .yogini, entrypoint: .getDhasaBhukthi, seeding: .nakshatraCyclic(seedLord: .sun, direction: 1), defaultSeedStar: 7, childDivision: .equal, baseCycleCount: 3, tribhagiDurationFactor: 1.0)] } }
