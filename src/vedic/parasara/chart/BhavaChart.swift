//
// The BhavaChart clones a horoscope and rewrites each body's sign to the sign
// of the house cusp it occupies. The natal `Horoscope` stays immutable
// from this facade; callers receive the projected sign placements directly.

/// A bhava chart projection: each graha is placed in the sign of its occupied
/// house cusp.
public struct BhavaChart: Equatable, Sendable {
    public let placements: [GrahaId: ZodiacSign.Name]

    public init(_ horoscope: Horoscope) {
        self.placements = VedicChart(horoscope).bhavaChart()
    }

    public func sign(of id: GrahaId) -> ZodiacSign.Name? {
        placements[id]
    }
}

public extension VedicChart {
 /// Sign of a house cusp in the natal chart, 1 = Aries ... 12 = Pisces.
    func bhavaSign(forHouse houseNo: Int) -> Int? {
        if let sign = horoscope.houses
            .first(where: { $0.houseNo == houseNo })?
            .lowerBound
            .toZodiacSignNumber() {
            return sign
        }

        if let lagnaSign = horoscope.graha(.lagna)?.sidereal.sign?.code.rawValue {
            return Varga.add(lagnaSign, houseNo - 1)
        }

        return (1...12).contains(houseNo) ? houseNo : nil
    }

 /// Bhava-chart sign of a graha, projected from the graha's occupied house.
    func bhavaSign(of id: GrahaId) -> Int? {
        guard let houseNo = horoscope.graha(id)?.sidereal.house?.houseNo else { return nil }
        return bhavaSign(forHouse: houseNo)
    }

 /// Full bhava chart for the present standard bodies.
    func bhavaChart() -> [GrahaId: ZodiacSign.Name] {
        var result: [GrahaId: ZodiacSign.Name] = [:]
        for id in Self.standardBodies {
            if let sign = bhavaSign(of: id),
               let signName = ZodiacSign.Name(rawValue: sign) {
                result[id] = signName
            }
        }
        return result
    }
}
