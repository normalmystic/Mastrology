
public struct StrengthByNarayanaDasaLength: StrengthRasi, StrengthGraha {
    private let base: BaseStrength

    public init(_ horoscope: Horoscope, useSimpleLords: Bool) {
        self.base = BaseStrength(horoscope, useSimpleLords: useSimpleLords)
    }

    private func score(for sign: ZodiacSign.Name) -> Int {
        let lord = base.strengthLord(of: sign)
        guard let lordBody = base.horoscope.graha(lord) else { return 0 }
        return NarayanaDasaLength.length(sign: sign, lord: lordBody)
    }

    public func stronger(_ za: ZodiacSign.Name, _ zb: ZodiacSign.Name) throws -> Bool {
        try BaseStrength.compare(score(for: za), score(for: zb))
    }

    public func stronger(_ m: GrahaId, _ n: GrahaId) throws -> Bool {
        let (zm, zn) = try base.signs(of: m, n)
        return try BaseStrength.compare(score(for: zm), score(for: zn))
    }
}

public struct StrengthByVimsottariDasaLength: StrengthRasi, StrengthGraha {
    private let base: BaseStrength

    public init(_ horoscope: Horoscope) {
        self.base = BaseStrength(horoscope, useSimpleLords: false)
    }

 /// Aligned with the reference: ignores the sign argument and takes the max over all grahas.
    private func score(for sign: ZodiacSign.Name) -> Double {
        var length = 0.0
        for graha in base.horoscope.grahas {
            length = max(length, VimsottariDasa.LengthOfDasa(graha.code))
        }
        return length
    }

    public func stronger(_ za: ZodiacSign.Name, _ zb: ZodiacSign.Name) throws -> Bool {
        try BaseStrength.compare(score(for: za), score(for: zb))
    }

    public func stronger(_ m: GrahaId, _ n: GrahaId) throws -> Bool {
        try BaseStrength.compare(VimsottariDasa.LengthOfDasa(m), VimsottariDasa.LengthOfDasa(n))
    }
}

public struct StrengthByKarakaKendradiGrahaDasaLength: StrengthRasi, StrengthGraha {
    private let base: BaseStrength

    public init(_ horoscope: Horoscope) {
        self.base = BaseStrength(horoscope, useSimpleLords: false)
    }

 /// Aligned with the reference: ignores the sign argument and takes the max over all grahas.
    private func score(for sign: ZodiacSign.Name) -> Double {
        var length = 0.0
        for graha in base.horoscope.grahas {
            length = max(length, KarakaKendradiGrahaDasaLength.lengthOfDasa(graha.code, in: base.horoscope))
        }
        return length
    }

    public func stronger(_ za: ZodiacSign.Name, _ zb: ZodiacSign.Name) throws -> Bool {
        try BaseStrength.compare(score(for: za), score(for: zb))
    }

    public func stronger(_ m: GrahaId, _ n: GrahaId) throws -> Bool {
        try BaseStrength.compare(
            KarakaKendradiGrahaDasaLength.lengthOfDasa(m, in: base.horoscope),
            KarakaKendradiGrahaDasaLength.lengthOfDasa(n, in: base.horoscope)
        )
    }
}
