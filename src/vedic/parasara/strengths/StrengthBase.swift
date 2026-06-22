
/// Thrown when a strength predicate cannot distinguish two candidates.
public struct EqualStrength: Error {}

public protocol StrengthRasi {
    func stronger(_ za: ZodiacSign.Name, _ zb: ZodiacSign.Name) throws -> Bool
}

public protocol StrengthGraha {
    func stronger(_ m: GrahaId, _ n: GrahaId) throws -> Bool
}

public protocol StrengthNakshatra {
    func stronger(_ m: Nakshatra27, _ n: Nakshatra27) throws -> Bool
}

/// Shared horoscope helpers for strength predicates.
struct BaseStrength {
    let horoscope: Horoscope
    let useSimpleLords: Bool

    init(_ horoscope: Horoscope, useSimpleLords: Bool) {
        self.horoscope = horoscope
        self.useSimpleLords = useSimpleLords
    }

    func strengthLord(of sign: ZodiacSign.Name) -> GrahaId {
        if useSimpleLords {
            return VedicLookup.SimpleLordOfZodiacHouse(sign)
        }
        return PlanetLords.lordOfZodiacHouse(sign, in: horoscope)
    }

    func numGrahas(in sign: ZodiacSign.Name) -> Int {
        horoscope.grahas.filter { VedicPlanetAttributes.sign(of: $0) == sign }.count
    }

    func grahas(in sign: ZodiacSign.Name) -> [GrahaId] {
        horoscope.grahas
            .filter { VedicPlanetAttributes.sign(of: $0) == sign }
            .map(\.code)
    }

    func karakaLongitude(_ graha: GrahaId) -> Double {
        guard let body = horoscope.graha(graha) else { return 0 }
        return VedicPlanetAttributes.karakaLongitude(body)
    }

    func sign(of graha: GrahaId) -> ZodiacSign.Name? {
        Self.sign(of: graha, in: horoscope)
    }

    func signs(of first: GrahaId, _ second: GrahaId) throws -> (ZodiacSign.Name, ZodiacSign.Name) {
        guard let firstSign = sign(of: first), let secondSign = sign(of: second) else {
            throw EqualStrength()
        }
        return (firstSign, secondSign)
    }

    func findAtmaKaraka() -> GrahaId {
        let karakaBodies: [GrahaId] = [.sun, .moon, .mars, .mercury, .jupiter, .venus, .saturn, .rahu]
        var lon = 0.0
        var ret = GrahaId.sun
        for graha in karakaBodies {
            let offset = karakaLongitude(graha)
            if offset > lon {
                lon = offset
                ret = graha
            }
        }
        return ret
    }

    static func sign(of graha: GrahaId, in horoscope: Horoscope) -> ZodiacSign.Name? {
        horoscope.graha(graha).map { VedicPlanetAttributes.sign(of: $0) }
    }

    static func compare(_ first: Int, _ second: Int) throws -> Bool {
        if first > second { return true }
        if second > first { return false }
        throw EqualStrength()
    }

    static func compare(_ first: Double, _ second: Double) throws -> Bool {
        if first > second { return true }
        if second > first { return false }
        throw EqualStrength()
    }
}
