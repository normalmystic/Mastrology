
public struct StrengthByAspectsRasi: StrengthRasi, StrengthGraha {
    private let base: BaseStrength

    public init(_ horoscope: Horoscope, useSimpleLords: Bool) {
        self.base = BaseStrength(horoscope, useSimpleLords: useSimpleLords)
    }

    private func score(jupiterSign: ZodiacSign.Name, mercurySign: ZodiacSign.Name, target: ZodiacSign.Name) -> Int {
        var ret = 0
        let lord = base.strengthLord(of: target)
        guard let lordSign = base.sign(of: lord) else { return 0 }

        if DivisionalSignPlacement.rasiDristi(from: jupiterSign, to: target) || jupiterSign == target { ret += 1 }
        if DivisionalSignPlacement.rasiDristi(from: mercurySign, to: target) || mercurySign == target { ret += 1 }
        if DivisionalSignPlacement.rasiDristi(from: lordSign, to: target) || lordSign == target { ret += 1 }
        return ret
    }

    public func stronger(_ za: ZodiacSign.Name, _ zb: ZodiacSign.Name) throws -> Bool {
        guard let jupiterSign = base.sign(of: .jupiter),
              let mercurySign = base.sign(of: .mercury) else {
            throw EqualStrength()
        }
        return try BaseStrength.compare(
            score(jupiterSign: jupiterSign, mercurySign: mercurySign, target: za),
            score(jupiterSign: jupiterSign, mercurySign: mercurySign, target: zb)
        )
    }

    public func stronger(_ m: GrahaId, _ n: GrahaId) throws -> Bool {
        let (zm, zn) = try base.signs(of: m, n)
        return try stronger(zm, zn)
    }
}

public struct StrengthByAspectsGraha: StrengthRasi, StrengthGraha {
    private let base: BaseStrength

    public init(_ horoscope: Horoscope, useSimpleLords: Bool) {
        self.base = BaseStrength(horoscope, useSimpleLords: useSimpleLords)
    }

    private func score(for sign: ZodiacSign.Name) -> Int {
        var val = 0
        let lord = base.strengthLord(of: sign)
        let aspectors: [GrahaId] = [lord, .jupiter, .mercury]
        for graha in aspectors {
            guard let body = base.horoscope.graha(graha) else { continue }
            let grahaSign = VedicPlanetAttributes.sign(of: body)
            if GrahaDristi.hasDristi(body, to: sign) || grahaSign == sign { val += 1 }
        }
        return val
    }

    public func stronger(_ za: ZodiacSign.Name, _ zb: ZodiacSign.Name) throws -> Bool {
        try BaseStrength.compare(score(for: za), score(for: zb))
    }

    public func stronger(_ m: GrahaId, _ n: GrahaId) throws -> Bool {
        try BaseStrength.compare(score(for: m), score(for: n))
    }

    private func score(for graha: GrahaId) -> Int {
        guard let sign = base.sign(of: graha) else { return 0 }
        return score(for: sign)
    }
}
