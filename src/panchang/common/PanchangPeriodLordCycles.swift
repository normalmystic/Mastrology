
public struct JustPeriodLord: PlanetCycleItem {
    public let lord: GrahaId

    public init(lord: GrahaId) {
        self.lord = lord
    }
}

public enum PanchangPeriodLordCycles {
    public static let horaLordOrder: [GrahaId] = [
        .sun, .venus, .mercury, .moon, .saturn, .jupiter, .mars
    ]

    public static func horai(startingLord: GrahaId) -> [JustPeriodLord] {
        rotation(of: horaLordOrder, startingLord: startingLord, count: 12)
    }

    public static func kaala(startingLord: GrahaId) -> [JustPeriodLord] {
        let lords: [GrahaId] = [
            .sun, .mars, .jupiter, .mercury, .venus, .saturn, .moon, .rahu
        ]
        return rotation(of: lords, startingLord: startingLord, count: lords.count)
    }

    private static func rotation(of lords: [GrahaId], startingLord: GrahaId, count: Int) -> [JustPeriodLord] {
        guard !lords.isEmpty, count > 0 else { return [] }
        let startIndex = lords.firstIndex(of: startingLord) ?? 0

        return (0..<count).map { offset in
            let index = (startIndex + offset) % lords.count
            return JustPeriodLord(lord: lords[index])
        }
    }
}
