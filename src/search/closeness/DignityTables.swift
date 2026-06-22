// Degree-precise dignity tables for closeness scoring. `VedicPlanetAttributes` only knows
// dignity at sign granularity; these tables give the exact deep-exaltation/debilitation
// degree and the moolatrikona / own-sign spans so closeness peaks at the true sweet spot.

/// The exact deep-exaltation point of a graha (absolute sidereal longitude 0..<360).
public enum ExaltationDegrees {
 /// Exaltation sign + degree-in-sign for the classical seven.
    public static let exaltation: [GrahaId: (sign: ZodiacSign.Name, degree: Double)] = [
        .sun: (.aries, 10),
        .moon: (.taurus, 3),
        .mars: (.capricorn, 28),
        .mercury: (.virgo, 15),
        .jupiter: (.cancer, 5),
        .venus: (.pisces, 27),
        .saturn: (.libra, 20),
    ]

 /// Absolute sidereal longitude of the deep-exaltation point.
    public static func exaltationLongitude(of id: GrahaId) -> Double? {
        guard let e = exaltation[id] else { return nil }
        return Double(e.sign.rawValue - 1) * 30.0 + e.degree
    }

 /// Absolute sidereal longitude of the deep-debilitation point (opposite sign, same degree).
    public static func debilitationLongitude(of id: GrahaId) -> Double? {
        guard let e = exaltation[id] else { return nil }
        let debSign = ((e.sign.rawValue - 1) + 6) % 12     // opposite sign, 0-based
        return Double(debSign) * 30.0 + e.degree
    }
}

/// Moolatrikona and own-sign degree spans, used for depth-based closeness.
public enum MoolaTrikonaRanges {
 /// (sign, startDegreeInSign, endDegreeInSign) of each graha's moolatrikona portion.
    public static let ranges: [GrahaId: (sign: ZodiacSign.Name, start: Double, end: Double)] = [
        .sun: (.leo, 0, 20),
        .moon: (.taurus, 4, 30),
        .mars: (.aries, 0, 12),
        .mercury: (.virgo, 16, 20),
        .jupiter: (.sagittarius, 0, 10),
        .venus: (.libra, 0, 15),
        .saturn: (.aquarius, 0, 20),
    ]

 /// The own signs of each graha (for own-sign depth).
    public static let ownSigns: [GrahaId: [ZodiacSign.Name]] = [
        .sun: [.leo],
        .moon: [.cancer],
        .mars: [.aries, .scorpio],
        .mercury: [.gemini, .virgo],
        .jupiter: [.sagittarius, .pisces],
        .venus: [.taurus, .libra],
        .saturn: [.capricorn, .aquarius],
        .rahu: [.aquarius],
        .kethu: [.scorpio],
    ]
}
