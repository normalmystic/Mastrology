
public struct StrengthByConjunction: StrengthRasi, StrengthGraha {
    private let base: BaseStrength

    public init(_ horoscope: Horoscope) {
        self.base = BaseStrength(horoscope, useSimpleLords: true)
    }

    public func stronger(_ za: ZodiacSign.Name, _ zb: ZodiacSign.Name) throws -> Bool {
        try BaseStrength.compare(base.numGrahas(in: za), base.numGrahas(in: zb))
    }

    public func stronger(_ m: GrahaId, _ n: GrahaId) throws -> Bool {
        let (zm, zn) = try base.signs(of: m, n)
        return try stronger(zm, zn)
    }
}

public struct StrengthByExaltation: StrengthRasi, StrengthGraha {
    private let base: BaseStrength

    public init(_ horoscope: Horoscope) {
        self.base = BaseStrength(horoscope, useSimpleLords: true)
    }

    private func score(for sign: ZodiacSign.Name) -> Int {
        var ret = 0
        for graha in base.horoscope.grahas {
            guard VedicPlanetAttributes.sign(of: graha) == sign else { continue }
            if VedicPlanetAttributes.isExalted(graha) { ret += 1 }
            else if VedicPlanetAttributes.isDebilitated(graha) { ret -= 1 }
        }
        return ret
    }

    private func score(for graha: GrahaId) -> Int {
        guard let body = base.horoscope.graha(graha) else { return 0 }
        if VedicPlanetAttributes.isExalted(body) { return 1 }
        if VedicPlanetAttributes.isDebilitated(body) { return -1 }
        return 0
    }

    public func stronger(_ za: ZodiacSign.Name, _ zb: ZodiacSign.Name) throws -> Bool {
        try BaseStrength.compare(score(for: za), score(for: zb))
    }

    public func stronger(_ m: GrahaId, _ n: GrahaId) throws -> Bool {
        try BaseStrength.compare(score(for: m), score(for: n))
    }
}

public struct StrengthByLongitude: StrengthRasi, StrengthGraha {
    private let base: BaseStrength

    public init(_ horoscope: Horoscope) {
        self.base = BaseStrength(horoscope, useSimpleLords: true)
    }

    public func stronger(_ za: ZodiacSign.Name, _ zb: ZodiacSign.Name) throws -> Bool {
        let karakaBodies: [GrahaId] = [.sun, .moon, .mars, .mercury, .jupiter, .venus, .saturn, .rahu]
        var lona = 0.0
        var lonb = 0.0
        for graha in karakaBodies {
            guard let body = base.horoscope.graha(graha) else { continue }
            let offset = base.karakaLongitude(graha)
            let sign = VedicPlanetAttributes.sign(of: body)
            if sign == za, offset > lona { lona = offset }
            else if sign == zb, offset > lonb { lonb = offset }
        }
        return try BaseStrength.compare(lona, lonb)
    }

    public func stronger(_ m: GrahaId, _ n: GrahaId) throws -> Bool {
        try BaseStrength.compare(base.karakaLongitude(m), base.karakaLongitude(n))
    }
}

public struct StrengthByAtmaKaraka: StrengthRasi, StrengthGraha {
    private let base: BaseStrength

    public init(_ horoscope: Horoscope) {
        self.base = BaseStrength(horoscope, useSimpleLords: true)
    }

    public func stronger(_ za: ZodiacSign.Name, _ zb: ZodiacSign.Name) throws -> Bool {
        let ak = base.findAtmaKaraka()
        if base.grahas(in: za).contains(ak) { return true }
        if base.grahas(in: zb).contains(ak) { return false }
        throw EqualStrength()
    }

    public func stronger(_ m: GrahaId, _ n: GrahaId) throws -> Bool {
        let ak = base.findAtmaKaraka()
        if m == ak { return true }
        if n == ak { return false }
        throw EqualStrength()
    }
}

public struct StrengthByOwnHouse: StrengthRasi, StrengthGraha {
    private let base: BaseStrength

    public init(_ horoscope: Horoscope) {
        self.base = BaseStrength(horoscope, useSimpleLords: true)
    }

    private func score(for sign: ZodiacSign.Name) -> Int {
        base.horoscope.grahas.reduce(into: 0) { partial, graha in
            guard VedicPlanetAttributes.sign(of: graha) == sign else { return }
            partial += score(for: graha.code)
        }
    }

    private func score(for graha: GrahaId) -> Int {
        guard let body = base.horoscope.graha(graha) else { return 0 }
        return VedicPlanetAttributes.isInOwnHouse(body) ? 1 : 0
    }

    public func stronger(_ za: ZodiacSign.Name, _ zb: ZodiacSign.Name) throws -> Bool {
        try BaseStrength.compare(score(for: za), score(for: zb))
    }

    public func stronger(_ m: GrahaId, _ n: GrahaId) throws -> Bool {
        try BaseStrength.compare(score(for: m), score(for: n))
    }
}

public struct StrengthByMoolaTrikona: StrengthRasi, StrengthGraha {
    private let base: BaseStrength

    public init(_ horoscope: Horoscope) {
        self.base = BaseStrength(horoscope, useSimpleLords: true)
    }

    private func score(for sign: ZodiacSign.Name) -> Int {
        base.horoscope.grahas.reduce(into: 0) { partial, graha in
            guard VedicPlanetAttributes.sign(of: graha) == sign else { return }
            partial += score(for: graha.code)
        }
    }

    private func score(for graha: GrahaId) -> Int {
        guard let body = base.horoscope.graha(graha) else { return 0 }
        return VedicPlanetAttributes.isInMoolaTrikona(body) ? 1 : 0
    }

    public func stronger(_ za: ZodiacSign.Name, _ zb: ZodiacSign.Name) throws -> Bool {
        try BaseStrength.compare(score(for: za), score(for: zb))
    }

    public func stronger(_ m: GrahaId, _ n: GrahaId) throws -> Bool {
        try BaseStrength.compare(score(for: m), score(for: n))
    }
}

public struct StrengthByRasisNature: StrengthRasi, StrengthGraha {
    private let base: BaseStrength

    public init(_ horoscope: Horoscope) {
        self.base = BaseStrength(horoscope, useSimpleLords: true)
    }

    private func naturalId(for sign: ZodiacSign.Name) -> Int {
        DivisionalSignPlacement.rasiNatureScore(sign)
    }

    public func stronger(_ za: ZodiacSign.Name, _ zb: ZodiacSign.Name) throws -> Bool {
        try BaseStrength.compare(naturalId(for: za), naturalId(for: zb))
    }

    public func stronger(_ m: GrahaId, _ n: GrahaId) throws -> Bool {
        let (zm, zn) = try base.signs(of: m, n)
        return try stronger(zm, zn)
    }
}

public struct StrengthByKendraConjunction: StrengthRasi, StrengthGraha {
    private let base: BaseStrength

    public init(_ horoscope: Horoscope) {
        self.base = BaseStrength(horoscope, useSimpleLords: true)
    }

    private func score(for sign: ZodiacSign.Name) -> Int {
        let kendras = [1, 4, 7, 10]
        return kendras.reduce(into: 0) { partial, offset in
            partial += base.numGrahas(in: DivisionalSignPlacement.add(sign, offset))
        }
    }

    public func stronger(_ za: ZodiacSign.Name, _ zb: ZodiacSign.Name) throws -> Bool {
        try BaseStrength.compare(score(for: za), score(for: zb))
    }

    public func stronger(_ m: GrahaId, _ n: GrahaId) throws -> Bool {
        let (zm, zn) = try base.signs(of: m, n)
        return try stronger(zm, zn)
    }
}
