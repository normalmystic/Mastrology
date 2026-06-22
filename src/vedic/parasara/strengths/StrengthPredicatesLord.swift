
/// Reference names this "LordInOwnHouse" but counts graha drishti of lord, Jupiter, and Mercury.
public struct StrengthByLordInOwnHouse: StrengthRasi, StrengthGraha {
    private let base: BaseStrength

    public init(_ horoscope: Horoscope, useSimpleLords: Bool) {
        self.base = BaseStrength(horoscope, useSimpleLords: useSimpleLords)
    }

    private func score(for sign: ZodiacSign.Name) -> Int {
        var ret = 0
        let lord = base.strengthLord(of: sign)
        let aspectors: [GrahaId] = [lord, .jupiter, .mercury]
        for graha in aspectors {
            guard let body = base.horoscope.graha(graha) else { continue }
            if GrahaDristi.hasDristi(body, to: sign) { ret += 1 }
        }
        return ret
    }

    public func stronger(_ za: ZodiacSign.Name, _ zb: ZodiacSign.Name) throws -> Bool {
        try BaseStrength.compare(score(for: za), score(for: zb))
    }

    public func stronger(_ m: GrahaId, _ n: GrahaId) throws -> Bool {
        let (zm, zn) = try base.signs(of: m, n)
        return try stronger(zm, zn)
    }
}

public struct StrengthByLordIsAtmaKaraka: StrengthRasi {
    private let base: BaseStrength

    public init(_ horoscope: Horoscope, useSimpleLords: Bool) {
        self.base = BaseStrength(horoscope, useSimpleLords: useSimpleLords)
    }

    public func stronger(_ za: ZodiacSign.Name, _ zb: ZodiacSign.Name) throws -> Bool {
        let ak = base.findAtmaKaraka()
        let lora = base.strengthLord(of: za)
        let lorb = base.strengthLord(of: zb)
        if lora == ak { return true }
        if lorb == ak { return false }
        throw EqualStrength()
    }
}

public struct StrengthByLordsNature: StrengthRasi, StrengthGraha {
    private let base: BaseStrength

    public init(_ horoscope: Horoscope) {
        self.base = BaseStrength(horoscope, useSimpleLords: true)
    }

    private func naturalId(for sign: ZodiacSign.Name) -> Int {
        let lord = PlanetLords.lordOfZodiacHouse(sign, in: base.horoscope)
        guard let body = base.horoscope.graha(lord) else { return 0 }
        return DivisionalSignPlacement.rasiNatureScore(VedicPlanetAttributes.sign(of: body))
    }

    public func stronger(_ za: ZodiacSign.Name, _ zb: ZodiacSign.Name) throws -> Bool {
        try BaseStrength.compare(naturalId(for: za), naturalId(for: zb))
    }

    public func stronger(_ m: GrahaId, _ n: GrahaId) throws -> Bool {
        let (zm, zn) = try base.signs(of: m, n)
        return try stronger(zm, zn)
    }
}

public struct StrengthByLordInDifferentOddity: StrengthRasi, StrengthGraha {
    private let base: BaseStrength

    public init(_ horoscope: Horoscope, useSimpleLords: Bool) {
        self.base = BaseStrength(horoscope, useSimpleLords: useSimpleLords)
    }

    private func oddityId(for sign: ZodiacSign.Name) -> Int {
        let lord = base.strengthLord(of: sign)
        guard let body = base.horoscope.graha(lord) else { return 0 }
        let lordSign = VedicPlanetAttributes.sign(of: body)
        if sign.rawValue % 2 == lordSign.rawValue % 2 { return 0 }
        return 1
    }

    public func stronger(_ za: ZodiacSign.Name, _ zb: ZodiacSign.Name) throws -> Bool {
        try BaseStrength.compare(oddityId(for: za), oddityId(for: zb))
    }

    public func stronger(_ m: GrahaId, _ n: GrahaId) throws -> Bool {
        let (zm, zn) = try base.signs(of: m, n)
        return try stronger(zm, zn)
    }
}

public struct StrengthByLordsLongitude: StrengthRasi {
    private let base: BaseStrength

    public init(_ horoscope: Horoscope, useSimpleLords: Bool) {
        self.base = BaseStrength(horoscope, useSimpleLords: useSimpleLords)
    }

    public func stronger(_ za: ZodiacSign.Name, _ zb: ZodiacSign.Name) throws -> Bool {
        let lora = base.strengthLord(of: za)
        let lorb = base.strengthLord(of: zb)
        return try BaseStrength.compare(base.karakaLongitude(lora), base.karakaLongitude(lorb))
    }
}
