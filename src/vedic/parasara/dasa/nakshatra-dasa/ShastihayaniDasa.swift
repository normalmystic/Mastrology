//
// Shashtihayani (60-year) dasa: a grouped star→lord assignment (3/4 stars per
// lord) over an 8-lord ring. Only `.jhora` mode is implemented; the shared
// `NakshatraSeedDasa` helper drives the timeline from `dasaLords`.

public struct ShastihayaniDasa: NakshatraSeedDasa {
    public let h: Horoscope
    public let dasaLords: NakshatraDasaLordCycle

    public init(_ h: Horoscope) {
        self.h = h
        self.dasaLords = Self.makeLordCycle()
    }

    public var definition: NakshatraDasaDefinition {
        .init(
            id: .shashtisama,
            entrypoint: .getDhasaBhukthi,
            seeding: .nakshatraGrouped([
                .init(lord: .jupiter, starCount: 3), .init(lord: .sun, starCount: 4),
                .init(lord: .mars, starCount: 3), .init(lord: .moon, starCount: 4),
                .init(lord: .mercury, starCount: 3), .init(lord: .venus, starCount: 4),
                .init(lord: .saturn, starCount: 3), .init(lord: .rahu, starCount: 4),
            ]),
            defaultSeedStar: 1,
            childDivision: .equal,
            baseCycleCount: 2
        )
    }

    private static func makeLordCycle() -> NakshatraDasaLordCycle {
        var cycle = NakshatraDasaLordCycle()
        cycle.add(.jupiter, length: 10)
        cycle.add(.sun, length: 10)
        cycle.add(.mars, length: 10)
        cycle.add(.moon, length: 6)
        cycle.add(.mercury, length: 6)
        cycle.add(.venus, length: 6)
        cycle.add(.saturn, length: 6)
        cycle.add(.rahu, length: 6)
        return cycle
    }
}

extension ShastihayaniDasa: DasaDefinitionProvider { public static var definitions: [any DasaDefinition] { [NakshatraDasaDefinition(id: .shashtisama, entrypoint: .getDhasaBhukthi, seeding: .nakshatraGrouped([.init(lord: .jupiter, starCount: 3), .init(lord: .sun, starCount: 4), .init(lord: .mars, starCount: 3), .init(lord: .moon, starCount: 4), .init(lord: .mercury, starCount: 3), .init(lord: .venus, starCount: 4), .init(lord: .saturn, starCount: 3), .init(lord: .rahu, starCount: 4)]), defaultSeedStar: 1, childDivision: .equal, baseCycleCount: 2)] } }
