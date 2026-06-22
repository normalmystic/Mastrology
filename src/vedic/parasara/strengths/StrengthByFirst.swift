
/// Arbitrarily prefers the first candidate when no other rule applies.
public struct StrengthByFirst: StrengthRasi, StrengthGraha {
    private let base: BaseStrength

    public init(_ horoscope: Horoscope) {
        self.base = BaseStrength(horoscope, useSimpleLords: true)
    }

    public func stronger(_ za: ZodiacSign.Name, _ zb: ZodiacSign.Name) throws -> Bool {
        guard za != zb else { throw EqualStrength() }
        return true
    }

    public func stronger(_ m: GrahaId, _ n: GrahaId) throws -> Bool {
        guard m != n else { throw EqualStrength() }

        let firstExists = base.horoscope.graha(m) != nil
        let secondExists = base.horoscope.graha(n) != nil
        if firstExists { return true }
        if secondExists { return false }

        throw EqualStrength()
    }
}
