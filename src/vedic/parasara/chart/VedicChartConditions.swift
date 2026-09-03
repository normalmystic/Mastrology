import Foundation

public struct VedicChartConditions: Sendable {
    public let benefics: [GrahaId]
    public let malefics: [GrahaId]
    public let retrograde: [GrahaId]
    public let stationary: [GrahaId]
    public let combust: [GrahaId]
    public let grahaYuddhaPairs: [(GrahaId, GrahaId)]
}

public enum VargaBalaSet: Sendable, Equatable {
    case shadvarga
    case sapthavarga
    case dasavarga
    case shodhasavarga
    case vimsamsavarga
}

public enum VarnadaMethod: Int, CaseIterable, Sendable, Equatable {
    case bvRaman = 1
    case sharmaSanthanam = 2
    case sanjayRath = 3
    case sitaramJha = 4
}

public struct VargaBalaEntry: Sendable, Equatable {
    public let count: Int
    public let charts: [VargaFactor]
    public let score: Double
}

public extension VedicChart {
    func speed(of id: GrahaId, tropical: Bool = false) -> Double? {
        guard let body = horoscope.graha(id) else { return nil }
        return tropical ? body.tropical.NumericSpeed : body.sidereal.NumericSpeed
    }

    func isRetrograde(_ id: GrahaId, includeNodes: Bool = false) -> Bool {
        guard includeNodes || ![GrahaId.rahu, .kethu].contains(id),
              let speed = speed(of: id)
        else { return false }
        return speed < 0
    }

    func retrogradeGrahas(includeNodes: Bool = false) -> [GrahaId] {
        Self.conditionGrahas.filter { isRetrograde($0, includeNodes: includeNodes) }
    }

    func isStationary(_ id: GrahaId, speedThreshold: Double = 0.01) -> Bool {
        guard id != .lagna,
              let speed = speed(of: id)
        else { return false }
        return abs(speed) <= speedThreshold
    }

    func stationaryGrahas(speedThreshold: Double = 0.01) -> [GrahaId] {
        Self.conditionGrahas.filter { id in
            ![GrahaId.rahu, .kethu].contains(id) && isStationary(id, speedThreshold: speedThreshold)
        }
    }

    func conditions(stationarySpeedThreshold: Double = 0.01) -> VedicChartConditions {
        let benefics = beneficGrahas()
        let malefics = maleficGrahas(benefics: Set(benefics))
        let retrograde = retrogradeGrahas()
        let stationary = stationaryGrahas(speedThreshold: stationarySpeedThreshold)
        return VedicChartConditions(
            benefics: benefics,
            malefics: malefics,
            retrograde: retrograde,
            stationary: stationary,
            combust: combustGrahas(retrograde: Set(retrograde)),
            grahaYuddhaPairs: grahaYuddhaPairs()
        )
    }

    func mixedDivisionalChart(first: DivisionalChart, second: DivisionalChart) -> [GrahaId: ZodiacSign.Name] {
        var result: [GrahaId: ZodiacSign.Name] = [:]
        for id in Self.standardBodies {
            guard let longitude = longitude(of: id) else { continue }
            let firstPosition = first.position(of: longitude)
            let projected = Varga.extrapolatedLongitude(from: firstPosition)
            let signNum = second.sign(of: projected)
            if let signName = ZodiacSign.Name(rawValue: signNum) {
                result[id] = signName
            }
        }
        return result
    }

    func customDivisionalChart(
        divisions: Int,
        baseSign: Int? = nil,
        countFromEndOfSign: Bool = false
    ) -> [GrahaId: ZodiacSign.Name] {
        guard divisions > 0 else { return [:] }
        var result: [GrahaId: ZodiacSign.Name] = [:]
        for id in Self.standardBodies {
            guard let longitude = longitude(of: id) else { continue }
            let sourceSign = longitude.toZodiacSignNumber()
            let offset = longitude.value - longitude.toZodiacSignBase()
            let part = min(Int(offset / (30.0 / Double(divisions))), divisions - 1)
            let base = baseSign ?? sourceSign
            let countedPart = countFromEndOfSign ? (divisions - 1 - part) : part
            let signNum = Varga.add(base, countedPart + 1)
            if let signName = ZodiacSign.Name(rawValue: signNum) {
                result[id] = signName
            }
        }
        return result
    }

    func vimsopakaBala(_ set: VargaBalaSet = .shodhasavarga) -> [GrahaId: VargaBalaEntry] {
        vargaBala(set, weighted: true)
    }

    func vaiseshikamsaBala(_ set: VargaBalaSet = .shodhasavarga) -> [GrahaId: VargaBalaEntry] {
        vargaBala(set, weighted: false)
    }

    func varnadaSign(method: VarnadaMethod = .bvRaman, houseIndex: Int = 1) -> ZodiacSign.Name? {
        guard let lagnaLongitude = longitude(of: .lagna),
              let horaBody = horoscope.bodies.compactMap({ $0 as? VedicSpecialBody }).first(where: { $0.code == .specialLagna(.hora) })
        else { return nil }
        let houseOffset = max(1, min(12, houseIndex)) - 1
        let lagnaSign = Varga.add(lagnaLongitude.toZodiacSignNumber(), houseOffset)
        let horaSign = Varga.add(horaBody.sidereal.longitude.toZodiacSignNumber(), houseOffset)
        let lagnaOffset = lagnaLongitude.value - lagnaLongitude.toZodiacSignBase()
        let horaOffset = horaBody.sidereal.longitude.value - horaBody.sidereal.longitude.toZodiacSignBase()

        let signNum: Int
        switch method {
        case .bvRaman:
            signNum = Self.varnadaByRasiCount(lagnaSign: lagnaSign, horaSign: horaSign, finalDirectionByLagna: true)
        case .sharmaSanthanam:
            signNum = Self.varnadaByRasiCount(lagnaSign: lagnaSign, horaSign: horaSign, finalDirectionByLagna: false)
        case .sanjayRath:
            signNum = Self.varnadaByLongitude(
                lagnaSign: lagnaSign,
                lagnaLongitude: Double(lagnaSign - 1) * 30.0 + lagnaOffset,
                horaSign: horaSign,
                horaLongitude: Double(horaSign - 1) * 30.0 + horaOffset,
                finalDirectionByLagna: true
            )
        case .sitaramJha:
            signNum = Self.varnadaByLongitude(
                lagnaSign: lagnaSign,
                lagnaLongitude: Double(lagnaSign - 1) * 30.0 + lagnaOffset,
                horaSign: horaSign,
                horaLongitude: Double(horaSign - 1) * 30.0 + horaOffset,
                finalDirectionByLagna: false
            )
        }
        return ZodiacSign.Name(rawValue: signNum)
    }

    func varnadaSigns(method: VarnadaMethod = .bvRaman) -> [Int: ZodiacSign.Name] {
        Dictionary(uniqueKeysWithValues: (1...12).compactMap { house in
            guard let sign = varnadaSign(method: method, houseIndex: house) else { return nil }
            return (house, sign)
        })
    }

    private func vargaBala(_ set: VargaBalaSet, weighted: Bool) -> [GrahaId: VargaBalaEntry] {
        let weights = Self.vargaWeights(for: set, weighted: weighted)
        var result: [GrahaId: VargaBalaEntry] = [:]
        for graha in Self.conditionGrahas {
            var count = 0
            var charts: [VargaFactor] = []
            var score = 0.0
            for (factor, weight) in weights {
                guard let sign = divisionalSign(factor: factor, of: graha) else { continue }
                if isVargaStrong(graha, sign: sign) {
                    count += 1
                    charts.append(factor)
                }
                score += weight * vargaRelationshipScore(graha, sign: sign) / 20.0
            }
            result[graha] = VargaBalaEntry(count: count, charts: charts, score: Self.round2(score))
        }
        return result
    }

    private func divisionalSign(factor: VargaFactor, of graha: GrahaId) -> Int? {
        divisionalSign(factor.defaultChart, of: graha)
    }

    private func isVargaStrong(_ graha: GrahaId, sign: Int) -> Bool {
        guard let signName = ZodiacSign.Name(rawValue: sign) else { return false }
        return VedicPlanetAttributes.isInOwnHouse(graha, in: signName)
            || VedicPlanetAttributes.isExalted(graha, in: signName)
            || VedicPlanetAttributes.moolaTrikonaSign(of: graha) == signName
    }

    private func vargaRelationshipScore(_ graha: GrahaId, sign: Int) -> Double {
        guard let signName = ZodiacSign.Name(rawValue: sign) else { return 0 }
        if VedicPlanetAttributes.isInOwnHouse(graha, in: signName) { return 20 }
        if VedicPlanetAttributes.isExalted(graha, in: signName) { return 20 }
        switch VedicPlanetAttributes.signRelationship(of: graha, in: signName) {
        case .friend: return 15
        case .neutral: return 10
        case .enemy: return 7
        case nil: return 20
        }
    }

    private func beneficGrahas() -> [GrahaId] {
        var benefics: [GrahaId] = [.jupiter, .venus]
        if let moon = longitude(of: .moon), let sun = longitude(of: .sun) {
            let arc = FixNumber.withinRange_ExcludeUpper(moon.value - sun.value, lower: 0.0, upper: 360.0)
            if arc <= 180 { benefics.append(.moon) }
        }
        let mercurySign = sign(of: .mercury)
        let mercuryAssociates = Self.conditionGrahas.filter { $0 != .mercury && sign(of: $0) == mercurySign }
        let maleficAssociates = mercuryAssociates.filter { [.sun, .mars, .saturn, .rahu, .kethu].contains($0) }.count
        let beneficAssociates = mercuryAssociates.filter { [.jupiter, .venus, .moon].contains($0) }.count
        if maleficAssociates <= beneficAssociates { benefics.append(.mercury) }
        return Self.conditionGrahas.filter { benefics.contains($0) }
    }

    private func maleficGrahas(benefics: Set<GrahaId>) -> [GrahaId] {
        Self.conditionGrahas.filter { !benefics.contains($0) && $0 != .lagna }
    }

    private func combustGrahas(retrograde: Set<GrahaId>) -> [GrahaId] {
        guard let sun = longitude(of: .sun)?.value else { return [] }
        return Self.combustionGrahas.filter { graha in
            guard let longitude = longitude(of: graha)?.value else { return false }
            let limit = retrograde.contains(graha)
                ? (Self.retrogradeCombustionOrbs[graha] ?? Self.combustionOrbs[graha] ?? 0)
                : (Self.combustionOrbs[graha] ?? 0)
            let distance = min(
                FixNumber.withinRange_ExcludeUpper(longitude - sun, lower: 0.0, upper: 360.0),
                FixNumber.withinRange_ExcludeUpper(sun - longitude, lower: 0.0, upper: 360.0)
            )
            return distance <= limit
        }
    }

    func grahaYuddhaPairs() -> [(GrahaId, GrahaId)] {
        let candidates: [GrahaId] = [.mars, .mercury, .jupiter, .venus, .saturn]
        var pairs: [(GrahaId, GrahaId)] = []
        for (index, first) in candidates.enumerated() {
            for second in candidates.dropFirst(index + 1) {
                guard let firstLongitude = longitude(of: first)?.value,
                      let secondLongitude = longitude(of: second)?.value
                else { continue }
                let distance = min(
                    FixNumber.withinRange_ExcludeUpper(firstLongitude - secondLongitude, lower: 0.0, upper: 360.0),
                    FixNumber.withinRange_ExcludeUpper(secondLongitude - firstLongitude, lower: 0.0, upper: 360.0)
                )
                if distance <= 1.0 { pairs.append((first, second)) }
            }
        }
        return pairs
    }

    private static func vargaWeights(for set: VargaBalaSet, weighted: Bool) -> [VargaFactor: Double] {
        if !weighted {
            return Dictionary(uniqueKeysWithValues: factors(for: set).map { ($0, 1.0) })
        }
        switch set {
        case .shadvarga:
            return [.d1: 6, .d2: 2, .d3: 4, .d9: 5, .d12: 2, .d30: 1]
        case .sapthavarga:
            return [.d1: 5, .d2: 2, .d3: 3, .d7: 1, .d9: 2.5, .d12: 4.5, .d30: 2]
        case .dasavarga:
            return [.d1: 3, .d2: 1.5, .d3: 1.5, .d7: 1.5, .d9: 1.5, .d10: 1.5, .d12: 1.5, .d16: 1.5, .d30: 1.5, .d60: 5]
        case .shodhasavarga:
            return [.d1: 3.5, .d2: 1, .d3: 1, .d4: 0.5, .d7: 0.5, .d9: 3, .d10: 0.5, .d12: 0.5, .d16: 2, .d20: 0.5, .d24: 0.5, .d27: 0.5, .d30: 1, .d40: 0.5, .d45: 0.5, .d60: 4]
        case .vimsamsavarga:
            return Dictionary(uniqueKeysWithValues: factors(for: set).map { ($0, 1.0) })
        }
    }

    private static func factors(for set: VargaBalaSet) -> [VargaFactor] {
        switch set {
        case .shadvarga: return [.d1, .d2, .d3, .d9, .d12, .d30]
        case .sapthavarga: return [.d1, .d2, .d3, .d7, .d9, .d12, .d30]
        case .dasavarga: return [.d1, .d2, .d3, .d7, .d9, .d10, .d12, .d16, .d30, .d60]
        case .shodhasavarga: return [.d1, .d2, .d3, .d4, .d7, .d9, .d10, .d12, .d16, .d20, .d24, .d27, .d30, .d40, .d45, .d60]
        case .vimsamsavarga: return [.d1, .d2, .d3, .d4, .d5, .d6, .d7, .d8, .d9, .d10, .d11, .d12, .d16, .d20, .d24, .d27, .d30, .d40, .d45, .d60, .d81, .d108, .d144]
        }
    }

    private static func round2(_ value: Double) -> Double {
        (value * 100).rounded() / 100
    }

    private static func varnadaByRasiCount(lagnaSign: Int, horaSign: Int, finalDirectionByLagna: Bool) -> Int {
        let lagnaOdd = isOddSign(lagnaSign)
        let horaOdd = isOddSign(horaSign)
        let count1 = lagnaOdd ? countRasis(1, lagnaSign, direction: 1) : countRasis(12, lagnaSign, direction: -1)
        let count2 = horaOdd ? countRasis(1, horaSign, direction: 1) : countRasis(12, horaSign, direction: -1)
        let count = (finalDirectionByLagna ? lagnaOdd == horaOdd : count1 % 2 == count2 % 2)
            ? (count1 + count2) % 12
            : abs(count1 - count2) % 12
        let forward = finalDirectionByLagna ? lagnaOdd : count % 2 != 0
        return forward ? countRasis(2, count, direction: 1) : countRasis(1, count, direction: -1)
    }

    private static func varnadaByLongitude(
        lagnaSign: Int,
        lagnaLongitude: Double,
        horaSign: Int,
        horaLongitude: Double,
        finalDirectionByLagna: Bool
    ) -> Int {
        let lagnaOdd = isOddSign(lagnaSign)
        let horaOdd = isOddSign(horaSign)
        var asc = lagnaOdd ? lagnaLongitude : 360.0 - lagnaLongitude
        var hora = horaOdd ? horaLongitude : 360.0 - horaLongitude
        asc = FixNumber.withinRange_ExcludeUpper(asc, lower: 0.0, upper: 360.0)
        hora = FixNumber.withinRange_ExcludeUpper(hora, lower: 0.0, upper: 360.0)

        let count1 = lagnaOdd ? countRasis(1, lagnaSign, direction: 1) : countRasis(12, lagnaSign, direction: -1)
        let count2 = horaOdd ? countRasis(1, horaSign, direction: 1) : countRasis(12, horaSign, direction: -1)
        let count = count1 % 2 == count2 % 2 ? (count1 + count2) % 12 : abs(count1 - count2) % 12
        let addLongitudes = finalDirectionByLagna ? lagnaOdd == horaOdd : count % 2 != 0
        var value = addLongitudes ? asc + hora : abs(asc - hora)
        if finalDirectionByLagna, !lagnaOdd { value = 360.0 - value }
        return Degree(value).toZodiacSignNumber()
    }

    private static func isOddSign(_ sign: Int) -> Bool {
        sign % 2 == 1
    }

    private static func countRasis(_ from: Int, _ to: Int, direction: Int) -> Int {
        ((12 + direction * (to - from)) % 12) + 1
    }

    private static let conditionGrahas: [GrahaId] = GrahaId.classicalNine
    private static let combustionGrahas: [GrahaId] = [.moon, .mars, .mercury, .jupiter, .venus, .saturn]
    private static let combustionOrbs: [GrahaId: Double] = [.moon: 12, .mars: 17, .mercury: 14, .jupiter: 10, .venus: 11, .saturn: 15]
    private static let retrogradeCombustionOrbs: [GrahaId: Double] = [.moon: 12, .mars: 8, .mercury: 12, .jupiter: 11, .venus: 8, .saturn: 16]
}
