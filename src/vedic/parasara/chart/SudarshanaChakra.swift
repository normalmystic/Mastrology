// The Sudarshana Chakra is a *chart* technique: three concentric
// whole-sign wheels read from three reference points — the Lagna, the Moon
// (Chandra), and the Sun (Surya). Each wheel renumbers the same sign placements
// so that the reference body's sign becomes the 1st house, letting an astrologer
// judge a matter simultaneously from lagna, lunar, and solar standpoints.
//
// Like `BhavaChart`, this is a thin read-through projection over a populated
// `Horoscope`: it adds no new astronomy, only the three house-numbering views of
// the existing sidereal sign placements.

/// A Sudarshana Chakra: three whole-sign wheels (Lagna / Moon / Sun) over the
/// same sign placements.
public struct SudarshanaChakra: Sendable, Equatable {

 /// One of the three reference wheels. Conventionally drawn as concentric
 /// rings: Lagna outermost, Moon in the middle, Sun innermost.
    public enum Wheel: Sendable, CaseIterable {
        case lagna   // houses counted from the Lagna's sign
        case chandra // houses counted from the Moon's sign
        case surya   // houses counted from the Sun's sign

 /// The graha whose sign forms the 1st house of this wheel.
        public var reference: GrahaId {
            switch self {
            case .lagna: return .lagna
            case .chandra: return .moon
            case .surya: return .sun
            }
        }
    }

 /// Sign (1 = Aries … 12 = Pisces) forming the 1st house of each wheel.
    public let referenceSigns: [Wheel: Int]

 /// Grahas occupying each sign (1…12), shared by all three wheels.
    public let occupants: [Int: [GrahaId]]

    public init(_ horoscope: Horoscope) {
        self.init(VedicChart(horoscope))
    }

    public init(_ chart: VedicChart) {
        var signs: [Wheel: Int] = [:]
        for wheel in Wheel.allCases {
            if let sign = chart.sign(of: wheel.reference) { signs[wheel] = sign }
        }
        referenceSigns = signs

        var occupied: [Int: [GrahaId]] = [:]
        for id in VedicChart.standardBodies {
            guard let sign = chart.sign(of: id) else { continue }
            occupied[sign, default: []].append(id)
        }
        occupants = occupied
    }

 /// Sign (1…12) forming the 1st house of `wheel`, or `nil` if its reference
 /// body is absent from the chart.
    public func firstHouseSign(of wheel: Wheel) -> Int? {
        referenceSigns[wheel]
    }

 /// Sign (1…12) occupying house `houseNo` (1…12) of `wheel`.
    public func sign(forHouse houseNo: Int, in wheel: Wheel) -> Int? {
        guard (1...12).contains(houseNo), let reference = referenceSigns[wheel] else { return nil }
        return Self.normalize(reference + houseNo - 1)
    }

 /// House (1…12) that `sign` (1…12) occupies in `wheel`.
    public func house(ofSign sign: Int, in wheel: Wheel) -> Int? {
        guard (1...12).contains(sign), let reference = referenceSigns[wheel] else { return nil }
        return ((sign - reference + 12) % 12) + 1
    }

 /// House (1…12) that `id` occupies in `wheel`, or `nil` if it is absent.
    public func house(of id: GrahaId, in wheel: Wheel) -> Int? {
        guard let sign = sign(of: id) else { return nil }
        return house(ofSign: sign, in: wheel)
    }

 /// Grahas occupying `sign` (1…12), in standard display order.
    public func grahas(inSign sign: Int) -> [GrahaId] {
        occupants[sign] ?? []
    }

 /// Grahas occupying house `houseNo` (1…12) of `wheel`, in display order.
    public func grahas(inHouse houseNo: Int, in wheel: Wheel) -> [GrahaId] {
        guard let sign = sign(forHouse: houseNo, in: wheel) else { return [] }
        return grahas(inSign: sign)
    }

 /// Sign (1…12) a graha occupies, or `nil` if it is absent from the chart.
    public func sign(of id: GrahaId) -> Int? {
        occupants.first { $0.value.contains(id) }?.key
    }

    private static func normalize(_ sign: Int) -> Int {
        ((sign - 1) % 12 + 12) % 12 + 1
    }
}

public extension VedicChart {
 /// The Sudarshana Chakra (Lagna / Moon / Sun wheels) for this chart.
    func sudarshanaChakra() -> SudarshanaChakra {
        SudarshanaChakra(self)
    }
}
