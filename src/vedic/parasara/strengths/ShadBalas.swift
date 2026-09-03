//
// Subset: uccha, oja-yugma, kendra, drekkana, dig, nathonnatha, paksha, tribhaaga,
// abda, masa, vara, hora, naisargika

import Foundation

public struct ShadBalas {
    private let horoscope: Horoscope
    private let suntime: SunTime

    public init(_ horoscope: Horoscope) {
        self.horoscope = horoscope
        self.suntime = SunTime(moment: horoscope.moment, context: horoscope.ctx)
    }

    private func verifyGraha(_ graha: GrahaId) {
        assert(GrahaId.classicalSeven.contains(graha))
    }

    public func ucchaBala(_ graha: GrahaId) -> Double {
        verifyGraha(graha)
        guard let body = horoscope.graha(graha) else { return 0 }
        let debLon = Self.debilitationDegree(graha)
        let posLon = body.sidereal.longitude
        var diff = posLon.sub(debLon).value
        if diff > 180 { diff = 360 - diff }
        return (diff / 180.0) * 60.0
    }

    public func getsOjaBala(_ graha: GrahaId) -> Bool {
        switch graha {
        case .moon, .venus: return false
        default: return true
        }
    }

    public func ojaYugmaHelper(_ graha: GrahaId, sign: ZodiacSign.Name) -> Double {
        if getsOjaBala(graha) {
            return DivisionalSignPlacement.odd(sign) ? 15.0 : 0.0
        }
        return DivisionalSignPlacement.odd(sign) ? 0.0 : 15.0
    }

    public func ojaYugmaRasyAmsaBala(_ graha: GrahaId) -> Double {
        verifyGraha(graha)
        guard let body = horoscope.graha(graha) else { return 0 }
        let rasiSign = VedicPlanetAttributes.sign(of: body)
        let navamsaSign = ZodiacSign.Name(
            rawValue: DivisionalChartPosition(longitude: body.sidereal.longitude, chart: .navamsa).sign
        ) ?? .Unknown
        return ojaYugmaHelper(graha, sign: rasiSign) + ojaYugmaHelper(graha, sign: navamsaSign)
    }

    public func kendraBala(_ graha: GrahaId) -> Double {
        verifyGraha(graha)
        guard let body = horoscope.graha(graha),
              let lagna = horoscope.graha(.lagna) else { return 0 }
        let diff = Varga.numHousesBetween(
            VedicPlanetAttributes.sign(of: lagna).rawValue,
            VedicPlanetAttributes.sign(of: body).rawValue
        )
        switch diff % 3 {
        case 1: return 60
        case 2: return 30
        default: return 15
        }
    }

    public func drekkanaBala(_ graha: GrahaId) -> Double {
        verifyGraha(graha)
        guard let body = horoscope.graha(graha) else { return 0 }
        let part = Self.partOfZodiacHouse(body)
        if part == 1, [.sun, .jupiter, .mars].contains(graha) { return 15 }
        if part == 2, [.saturn, .mercury].contains(graha) { return 15 }
        if part == 3, [.moon, .venus].contains(graha) { return 15 }
        return 0
    }

    public func digBala(_ graha: GrahaId) -> Double {
        verifyGraha(graha)
        guard let body = horoscope.graha(graha),
              let lagna = horoscope.graha(.lagna) else { return 0 }

        guard let house = DetailedShadBala.digBalaPowerlessHouses[graha] else { return 0 }

        let lagBase = lagna.sidereal.longitude.toZodiacSignBase()
        var debLon = Degree(lagBase)
        debLon = debLon.add(Double(house) * 30.0 + 15.0)
        let posLon = body.sidereal.longitude
        var diff = posLon.sub(debLon).value
        if diff > 180 { diff = 360 - diff }
        return (diff / 180.0) * 60.0
    }

    public func nathonnathaBala(_ graha: GrahaId) -> Double {
        verifyGraha(graha)
        if graha == .mercury { return 60 }

        let lmtMidnight = suntime.lmtOffset * 24.0
        let lmtNoon = 12.0 + suntime.lmtOffset * 24.0
        var diff: Double
        if horoscope.moment.doubleValue > lmtNoon {
            diff = lmtMidnight - horoscope.moment.doubleValue
        } else {
            diff = horoscope.moment.doubleValue - lmtMidnight
        }

        while diff < 0 { diff += 12.0 }
        diff = diff / 12.0 * 60.0

        if [.moon, .mars, .saturn].contains(graha) {
            diff = 60 - diff
        }
        return diff
    }

    public func pakshaBala(_ graha: GrahaId) -> Double {
        verifyGraha(graha)
        guard let moon = horoscope.graha(.moon),
              let sun = horoscope.graha(.sun) else { return 0 }

        var diff = moon.sidereal.longitude.sub(sun.sidereal.longitude).value
        if diff > 180 { diff = 360 - diff }
        let shubha = diff / 3.0
        let paapa = 60.0 - shubha

        switch graha {
        case .sun, .mars, .saturn: return paapa
        case .moon: return shubha * 2.0
        default: return shubha
        }
    }

    public func tribhaagaBala(_ graha: GrahaId) -> Double {
        verifyGraha(graha)
        var ruler = GrahaId.jupiter

        if suntime.isDayTime() {
            let length = (suntime.sunset - suntime.sunrise) / 3
            let offset = horoscope.moment.doubleValue - suntime.sunrise
            let part = Int(floor(offset / length))
            switch part {
            case 0: ruler = .mercury
            case 1: ruler = .sun
            default: ruler = .saturn
            }
        } else {
            let length = (suntime.nextSunrise + 24.0 - suntime.sunset) / 3
            var offset = horoscope.moment.doubleValue - suntime.sunset
            if offset < 0 { offset += 24 }
            let part = Int(floor(offset / length))
            switch part {
            case 0: ruler = .moon
            case 1: ruler = .venus
            default: ruler = .mars
            }
        }

        if graha == .jupiter || graha == ruler { return 60 }
        return 0
    }

    public func naisargikaBala(_ graha: GrahaId) -> Double {
        verifyGraha(graha)
        return DetailedShadBala.naisargikaBala[graha] ?? 0
    }

    public func kalaHelper() -> (yearLord: GrahaId, monthLord: GrahaId) {
        let ephemeris = horoscope.ctx.siderealEphemeris
        let m = horoscope.moment
        let utArghana = ephemeris.julianDayUT(Moment(1827, 5, 2, 12, 0, 0, m.place))
        let utNoon = ephemeris.julianDayUT(m.getNoonMoment())

        var diff = utNoon - utArghana
        if diff >= 0 {
            let quo = floor(diff / 360.0)
            diff -= quo * 360.0
        } else {
            let pdiff = -diff
            let quo = ceil(pdiff / 360.0)
            diff += quo * 360.0
        }

        let diffYear = diff
        while diff > 30.0 { diff -= 30.0 }
        let diffMonth = diff
        while diff > 7 { diff -= 7.0 }

        let yearLord = VedicLookup.weekdayRuler(
            ephemeris.weekday(forJulianDay: utNoon - diffYear)
        )
        let monthLord = VedicLookup.weekdayRuler(
            ephemeris.weekday(forJulianDay: utNoon - diffMonth)
        )
        return (yearLord, monthLord)
    }

    public func abdaBala(_ graha: GrahaId) -> Double {
        verifyGraha(graha)
        let helpers = kalaHelper()
        return helpers.yearLord == graha ? 15.0 : 0.0
    }

    public func masaBala(_ graha: GrahaId) -> Double {
        verifyGraha(graha)
        let helpers = kalaHelper()
        return helpers.monthLord == graha ? 30.0 : 0.0
    }

    public func varaBala(_ graha: GrahaId) -> Double {
        verifyGraha(graha)
        return VedicLookup.weekdayRuler(suntime.wday) == graha ? 45.0 : 0.0
    }

    public func horaBala(_ graha: GrahaId) -> Double {
        verifyGraha(graha)
        let horai = Horai(suntime: suntime, sunTimings: horoscope.ctx.calcOptions.SunTimings)
        return horai.horaiLord == graha ? 60.0 : 0.0
    }

    public func harshaBala() -> HarshaBalaResult {
        guard let lagna = horoscope.graha(.lagna) else { return HarshaBalaResult(perGraha: [:]) }
        let ascendant = signIndex0(of: lagna)
        let dayTime = suntime.isDayTime()
        var result: [GrahaId: Double] = [:]
        for graha in GrahaId.classicalSeven {
            guard let body = horoscope.graha(graha) else { continue }
            let sign = signIndex0(of: body)
            let relativeHouse = (sign - ascendant + 12) % 12
            var score = 0.0
            if DetailedShadBala.harshaBalaHouses[graha] == relativeHouse { score += 5 }
            let strength = FindStronger_JHora.houseStrength(planet: graha, sign: sign)
            if strength > DetailedShadBala.friendStrength || Self.housesOwnedBy(graha).contains(sign) { score += 5 }
            if DetailedShadBala.femininePlanets.contains(graha), DetailedShadBala.harshaBalaFeminineHouses.contains(relativeHouse) {
                score += 5
            } else if DetailedShadBala.masculinePlanets.contains(graha), DetailedShadBala.harshaBalaMasculineHouses.contains(relativeHouse) {
                score += 5
            }
            if dayTime, DetailedShadBala.masculinePlanets.contains(graha) {
                score += 5
            } else if !dayTime, DetailedShadBala.femininePlanets.contains(graha) {
                score += 5
            }
            result[graha] = score
        }
        return HarshaBalaResult(perGraha: result)
    }

    public func sapthavargajaBala() -> SapthavargajaBalaResult {
        var result: [GrahaId: Double] = [:]
        for graha in GrahaId.classicalSeven {
            guard let body = horoscope.graha(graha) else { continue }
            var score = 0.0
            for factor in Self.sapthavargajaFactors {
                let sign = divisionalSignIndex0(of: body, factor: factor)
                if sign == DetailedShadBala.moolaTrikonaSigns[graha], factor == 1 {
                    score += 45
                } else if FindStronger_JHora.houseStrength(planet: graha, sign: sign) == DetailedShadBala.ownerStrength {
                    score += 30
                } else {
                    score += Self.relationBala(planet: graha, sign: sign)
                }
            }
            result[graha] = round2(score)
        }
        return SapthavargajaBalaResult(perGraha: result)
    }

    public func panchaVargeeyaBala() -> PanchaVargeeyaBalaResult {
        var perGraha: [GrahaId: PanchaVargeeyaComponents] = [:]
        for graha in GrahaId.classicalSeven {
            guard let body = horoscope.graha(graha) else { continue }
            let rasiSign = signIndex0(of: body)
            let kshetra = DetailedShadBala.kshetraBala(planet: graha, sign: rasiSign)
            let uchcha = ucchaBala(graha)
            let hadda = DetailedShadBala.haddaBala(planet: graha, sign: rasiSign, longitudeInSign: longitudeInSign(of: body))
            let drekkana = DetailedShadBala.vargaRelationshipBala(planet: graha, sign: divisionalSignIndex0(of: body, factor: 3), own: 10, friend: 5, enemy: 2.5)
            let navamsa = DetailedShadBala.vargaRelationshipBala(planet: graha, sign: divisionalSignIndex0(of: body, factor: 9), own: 5, friend: 2.5, enemy: 1.25)
 // JHora divides by four here even though five sub-scores are summed.
            let total = round2((kshetra + uchcha + hadda + drekkana + navamsa) / 4.0)
            perGraha[graha] = PanchaVargeeyaComponents(
                kshetra: kshetra, uccha: uchcha, hadda: hadda,
                drekkana: drekkana, navamsa: navamsa, total: total
            )
        }
        return PanchaVargeeyaBalaResult(perGraha: perGraha)
    }

    public func dwadhasaVargeeyaBala() -> DwadhasaVargeeyaBalaResult {
        var result: [GrahaId: Int] = [:]
        for graha in GrahaId.classicalSeven { result[graha] = 0 }
        for factor in 1...12 {
            for graha in GrahaId.classicalSeven {
                guard let body = horoscope.graha(graha) else { continue }
                let sign = divisionalSignIndex0(of: body, factor: factor)
                if FindStronger_JHora.houseStrength(planet: graha, sign: sign) >= DetailedShadBala.friendStrength {
                    result[graha, default: 0] += 1
                }
            }
        }
        return DwadhasaVargeeyaBalaResult(perGraha: result)
    }

    public func sthanaBalaTotals() -> [GrahaId: Double] {
        let sapthavargaja = sapthavargajaBala()
        return Self.scoreMap { graha in
            round2(
                ucchaBala(graha)
                    + (sapthavargaja[graha] ?? 0)
                    + ojaYugmaRasyAmsaBala(graha)
                    + kendraBala(graha)
                    + drekkanaBala(graha)
            )
        }
    }

    public func kaalaBalaTotals() -> [GrahaId: Double] {
        Self.scoreMap { graha in
            round2(
                nathonnathaBala(graha)
                    + pakshaBala(graha)
                    + tribhaagaBala(graha)
                    + abdaBala(graha)
                    + masaBala(graha)
                    + varaBala(graha)
                    + horaBala(graha)
            )
        }
    }

    public func cheshtaBala() -> [GrahaId: Double] {
        Self.scoreMap { graha in
            guard ![GrahaId.sun, .moon].contains(graha),
                  let body = horoscope.graha(graha)
            else { return 0 }
            return min(60, round2(abs(body.sidereal.NumericSpeed) * 30.0))
        }
    }

    public func aspectRelationshipTable(includeNodes: Bool = true) -> AspectRelationshipTable {
        let grahas = includeNodes ? GrahaId.classicalNine : GrahaId.classicalSeven
        var values: [GrahaId: [GrahaId: Double]] = [:]
        for aspecting in grahas {
            var row: [GrahaId: Double] = [:]
            for aspected in grahas {
                guard let source = horoscope.graha(aspecting), let target = horoscope.graha(aspected)
                else { continue }
                let angle = FixNumber.withinRange_ExcludeUpper(
                    target.sidereal.longitude.value - source.sidereal.longitude.value,
                    lower: 0,
                    upper: 360
                )
                row[aspected] = round2(DetailedShadBala.pvrDrikAspectValue(angle: angle, aspectingPlanet: aspecting))
            }
            values[aspecting] = row
        }
        return AspectRelationshipTable(values: values, pvr: false, grahaOrder: grahas)
    }

    public func drikBala() -> [GrahaId: Double] {
        let table = aspectRelationshipTable(includeNodes: false)
        var result: [GrahaId: Double] = [:]
        for aspected in GrahaId.classicalSeven {
            var benefic = 0.0
            var malefic = 0.0
            for aspecting in GrahaId.classicalSeven {
                if Self.naturalBenefics.contains(aspecting) {
                    benefic += table[aspecting, aspected]
                }
                if Self.naturalMalefics.contains(aspecting) {
                    malefic += table[aspecting, aspected]
                }
            }
            result[aspected] = round2((benefic - malefic) / 4.0)
        }
        return result
    }

    public func totals() -> ShadBalaResult {
        let sthana = sthanaBalaTotals()
        let kaala = kaalaBalaTotals()
        let dig = Self.scoreMap { digBala($0) }
        let cheshta = cheshtaBala()
        let naisargika = Self.scoreMap { naisargikaBala($0) }
        let drik = drikBala()
        var entries: [GrahaShadBala] = []
        for graha in GrahaId.classicalSeven {
            let sthanaValue = sthana[graha] ?? 0
            let kaalaValue = kaala[graha] ?? 0
            let digValue = dig[graha] ?? 0
            let cheshtaValue = cheshta[graha] ?? 0
            let naisargikaValue = naisargika[graha] ?? 0
            let drikValue = drik[graha] ?? 0
            let total = round2(sthanaValue + kaalaValue + digValue + cheshtaValue + naisargikaValue + drikValue)
            let rupa = round2(total / 60.0)
            let required = DetailedShadBala.shadBalaFactors[graha] ?? 1
            let ratio = round2(rupa / required)
            entries.append(GrahaShadBala(
                graha: graha,
                sthana: SthanaBalaComponents(
                    uccha: 0, sapthavargaja: 0, ojaYugma: 0, kendra: 0, drekkana: 0,
                    total: sthanaValue
                ),
                kaala: KaalaBalaComponents(
                    nathonnatha: 0, paksha: 0, tribhaga: 0, abda: 0, masa: 0,
                    vara: 0, hora: 0, ayana: nil, yuddha: nil, total: kaalaValue
                ),
                dig: digValue,
                cheshta: cheshtaValue,
                naisargika: naisargikaValue,
                drik: drikValue,
                totalVirupas: total,
                rupas: rupa,
                requiredRupas: required,
                requiredRatio: ratio
            ))
        }
        return ShadBalaResult(entries: entries)
    }

    public func bhavaBala() -> BhavaBalaResult {
        guard let lagna = horoscope.graha(.lagna) else {
            return BhavaBalaResult(houses: [])
        }
        let ascendant = signIndex0(of: lagna)
        var totalsByGraha: [GrahaId: Double] = [:]
        for entry in totals().entries { totalsByGraha[entry.graha] = entry.totalVirupas }
        var houses: [HouseBhavaBala] = []
        for house in 1...12 {
            let sign = (ascendant + house - 1) % 12
            let owner = DetailedShadBala.houseOwner(sign)
            let value = round2(totalsByGraha[owner] ?? 0)
            let rupa = round2(value / 60.0)
            let ratio = round2(rupa / Self.minimumBhavaBalaRupa)
            houses.append(HouseBhavaBala(
                house: ZodiacHouse(rawValue: house),
                adhipathi: value,
                dig: 0,
                drik: 0,
                totalVirupas: value,
                rupas: rupa,
                requiredRatio: ratio
            ))
        }
        return BhavaBalaResult(houses: houses)
    }

    private static func exaltationDegree(_ graha: GrahaId) -> Degree {
        DetailedShadBala.deepExaltationLongitudes[graha].map(Degree.init) ?? Degree(0)
    }

    private static func debilitationDegree(_ graha: GrahaId) -> Degree {
        exaltationDegree(graha).add(180)
    }

    private static func partOfZodiacHouse(_ graha: any Graha, divisions: Int = 3) -> Int {
        let offset = graha.sidereal.longitude.value - graha.sidereal.longitude.toZodiacSignBase()
        return Int(floor(offset / (30.0 / Double(divisions)))) + 1
    }

    private func signIndex0(of graha: any Graha) -> Int {
        graha.sidereal.longitude.toZodiacSignNumber() - 1
    }

    private func longitudeInSign(of graha: any Graha) -> Double {
        graha.sidereal.longitude.value - Double(signIndex0(of: graha)) * 30.0
    }

    private func divisionalSignIndex0(of graha: any Graha, factor: Int) -> Int {
        switch factor {
        case 1:
            return signIndex0(of: graha)
        default:
            return DivisionalChart(kind: Self.divisionalKind(for: factor)).sign(of: graha.sidereal.longitude) - 1
        }
    }

    private func round2(_ value: Double) -> Double { Self.round2(value) }

    private static func scoreMap(_ score: (GrahaId) -> Double) -> [GrahaId: Double] {
        var result: [GrahaId: Double] = [:]
        for graha in GrahaId.classicalSeven { result[graha] = score(graha) }
        return result
    }

    private static func housesOwnedBy(_ graha: GrahaId) -> [Int] {
        (0..<12).compactMap { sign in DetailedShadBala.houseOwner(sign) == graha ? sign : nil }
    }

    private static func relationBala(planet: GrahaId, sign: Int) -> Double {
        switch FindStronger_JHora.houseStrength(planet: planet, sign: sign) {
        case 4, 5: return 22.5
        case 3: return 15
        case 2: return 7.5
        case 1: return 3.75
        default: return 1.875
        }
    }

    private static func divisionalKind(for factor: Int) -> DivisionalChartKind {
        switch factor {
        case 2: return .hora
        case 3: return .drekkana
        case 4: return .chaturthamsa
        case 5: return .panchamsa
        case 6: return .shashthamsa
        case 7: return .saptamsa
        case 8: return .ashtamsa
        case 9: return .navamsa
        case 10: return .dasamsa
        case 11: return .rudramsa
        case 12: return .dwadasamsa
        case 30: return .trimsamsa
        default: return .rasi
        }
    }

    private static func round2(_ value: Double) -> Double {
        (value * 100).rounded() / 100
    }

    private static let naturalBenefics: Set<GrahaId> = [.moon, .mercury, .jupiter, .venus]
    private static let naturalMalefics: Set<GrahaId> = [.sun, .mars, .saturn]
    private static let minimumBhavaBalaRupa = 6.0
    private static let sapthavargajaFactors = [1, 2, 3, 7, 9, 12, 30]
    private static let requiredRupas: [GrahaId: Double] = DetailedShadBala.shadBalaFactors
}
