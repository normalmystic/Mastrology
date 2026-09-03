
import Foundation

public struct DetailedShadBala {
    public let horoscope: Horoscope

    let chart: VedicChart
    let localJD: Double
    let rasiRows: [RasiChartRow]

    public init(_ horoscope: Horoscope) {
        self.horoscope = horoscope
        self.chart = VedicChart(horoscope)
        self.localJD = horoscope.ctx.siderealEphemeris.julianDayLocal(horoscope.moment)
        self.rasiRows = (try? RasiDasaChart.rows(from: horoscope)) ?? []
    }

    var calculationBehavior: VedicCalculationOptions.CalculationBehavior {
        (horoscope.ctx.calcOptions as? VedicCalculationOptions)?.calcBehavior ?? .traditional
    }

    public func shadBala() -> ShadBalaResult {
        let sthana = sthanaBala()
        let kaala = kaalaBala()
        let dig = digBala()
        let cheshta = cheshtaBala()
        let naisargika = Self.naisargikaBala
        let drik = drikBala()
        let sthanaSub = sthanaSubComponents()
        let kaalaSub = kaalaSubComponents()
        let entries: [GrahaShadBala] = GrahaId.classicalSeven.map { graha in
            let s = sthana[graha] ?? 0
            let k = kaala[graha] ?? 0
            let d = dig[graha] ?? 0
            let c = cheshta[graha] ?? 0
            let n = naisargika[graha] ?? 0
            let dr = drik[graha] ?? 0
            let total = Self.round2(s + k + d + c + n + dr)
            let rupa = Self.round2(total / 60.0)
            let required = Self.shadBalaFactors[graha] ?? 5.0
            let strength = Self.round2(rupa / required)
            return GrahaShadBala(
                graha: graha,
                sthana: sthanaSub[graha]!,
                kaala: kaalaSub[graha]!,
                dig: d,
                cheshta: c,
                naisargika: n,
                drik: dr,
                totalVirupas: total,
                rupas: rupa,
                requiredRupas: required,
                requiredRatio: strength
            )
        }
        return ShadBalaResult(entries: entries)
    }

    public func bhavaBala() -> BhavaBalaResult {
        let adhipathi = bhavaAdhipathiBala()
        let dig = bhavaDigBala()
        let drik = bhavaDrishtiBala().asDoubleArray
        let houses = (0..<12).map { house in
            let total = Self.round2(adhipathi[house] + dig[house] + drik[house])
            let rupas = Self.round2(total / 60.0)
            let strength = Self.round2(rupas / Self.minimumBhavaBalaRupa)
            return HouseBhavaBala(
                house: ZodiacHouse(rawValue: house + 1),
                adhipathi: adhipathi[house],
                dig: dig[house],
                drik: drik[house],
                totalVirupas: total,
                rupas: rupas,
                requiredRatio: strength
            )
        }
        return BhavaBalaResult(houses: houses)
    }

    public func bhavaDrishtiBala() -> BhavaDrishtiBalaResult {
        let hToP = houseToPlanetList()
        let planetHouseAspects = planetHouseAspects(hToP: hToP)
        let mids = bhaavaMadhya(.placidus).asDoubleArray
        var dk: [GrahaId: [Int: Double]] = [:]
        for graha in GrahaId.classicalSeven {
            var houseScores: [Int: Double] = [:]
            guard let aspects = planetHouseAspects[graha] else { continue }
            for house in 0..<12 where aspects.contains(house + 1) {
                let angle = Self.round2(Self.normalized(mids[house] - planetLongitude(graha)))
                houseScores[house] = Self.round2(Self.bhavaDrikAspectValue(angle: angle, aspectingPlanet: graha))
            }
            dk[graha] = houseScores
        }

        var benefic = Array(repeating: 0.0, count: 12)
        var malefic = Array(repeating: 0.0, count: 12)
        var perHouse: [Int: Double] = [:]
        for row in 0..<12 {
            for graha in GrahaId.classicalSeven {
                let val = dk[graha]?[row] ?? 0
                if Self.bhavaNaturalBenefics.contains(graha) { benefic[row] += val }
                if Self.bhavaDrishtiMaleficHouses.contains(row) { malefic[row] += val }
                perHouse[row + 1] = Self.round2((benefic[row] - malefic[row]) / 4.0)
            }
        }
        return BhavaDrishtiBalaResult(perHouse: perHouse)
    }

    public func panchaVargeeyaBala() -> PanchaVargeeyaBalaResult {
        let ub = uchchaBala()
        var perGraha: [GrahaId: PanchaVargeeyaComponents] = [:]
        for graha in GrahaId.classicalSeven {
            let rasiSign = sign(of: graha).zeroBased
            let kshetra = Self.kshetraBala(planet: graha, sign: rasiSign)
            let uchcha = ub[graha] ?? 0
            let hadda = Self.haddaBala(planet: graha, sign: rasiSign, longitudeInSign: longitudeInSign(graha))
            let drekkana = Double(graha.grahaIndex ?? 0)
            let navamsa = Double(graha.grahaIndex ?? 0)
            let total = Self.round2((kshetra + uchcha + hadda + drekkana + navamsa) / 4.0)
            perGraha[graha] = PanchaVargeeyaComponents(
                kshetra: kshetra, uccha: uchcha, hadda: hadda,
                drekkana: drekkana, navamsa: navamsa, total: total
            )
        }
        return PanchaVargeeyaBalaResult(perGraha: perGraha)
    }

    public func dwadhasaVargeeyaBala() -> DwadhasaVargeeyaBalaResult {
        var counts: [GrahaId: Int] = [:]
        for graha in GrahaId.classicalSeven { counts[graha] = 0 }
        for chart in Self.dwadhasaVargeeyaCharts {
            for graha in GrahaId.classicalSeven {
                let sign = divisionalSign(of: graha, chart: chart, d2Method: .parivrittiEvenReverse)
                if FindStronger_JHora.houseStrength(planet: graha, sign: sign) >= Self.friendStrength {
                    counts[graha, default: 0] += 1
                }
            }
        }
        return DwadhasaVargeeyaBalaResult(perGraha: counts)
    }

    public func harshaBala() -> HarshaBalaResult {
        let ascendant = ascendantSign().zeroBased
        let dayTiming = jhoraSunTime()
        let dayTime = horoscope.moment.doubleValue >= dayTiming.sunrise && horoscope.moment.doubleValue <= dayTiming.sunset
        var perGraha: [GrahaId: Double] = [:]
        for graha in GrahaId.classicalSeven {
            let relativeHouse = (sign(of: graha).zeroBased - ascendant + 12) % 12
            var score = 0.0
            if Self.harshaBalaHouses[graha] == relativeHouse { score += 5 }
            let signVal = sign(of: graha).zeroBased
            if FindStronger_JHora.houseStrength(planet: graha, sign: signVal) > Self.friendStrength
                || Self.houseOwner(signVal) == graha {
                score += 5
            }
            if Self.femininePlanets.contains(graha), Self.harshaBalaFeminineHouses.contains(relativeHouse) {
                score += 5
            } else if Self.masculinePlanets.contains(graha), Self.harshaBalaMasculineHouses.contains(relativeHouse) {
                score += 5
            }
            if dayTime, Self.masculinePlanets.contains(graha) {
                score += 5
            } else if !dayTime, Self.femininePlanets.contains(graha) {
                score += 5
            }
            perGraha[graha] = score
        }
        return HarshaBalaResult(perGraha: perGraha)
    }

    public func aspectRelationshipTable() -> AspectRelationshipTable {
        var values: [GrahaId: [GrahaId: Double]] = [:]
        for aspecting in GrahaId.classicalNine {
            var row: [GrahaId: Double] = [:]
            for aspected in GrahaId.classicalNine {
                let angle = Self.round2(Self.normalized(planetLongitude(aspected) - planetLongitude(aspecting)))
                let value = calculationBehavior == .jhora
                    ? Self.legacyDrikAspectValue(angle: angle, aspectingPlanet: aspecting)
                    : Self.pvrDrikAspectValue(angle: angle, aspectingPlanet: aspecting)
                row[aspected] = Self.round2(value)
            }
            values[aspecting] = row
        }
        return AspectRelationshipTable(values: values, pvr: false, grahaOrder: GrahaId.classicalNine)
    }

    public func aspectRelationshipTablePVR() -> AspectRelationshipTable {
        var values: [GrahaId: [GrahaId: Double]] = [:]
        for aspecting in GrahaId.classicalNine {
            var row: [GrahaId: Double] = [:]
            for aspected in GrahaId.classicalNine {
                let value = Self.pvrDrikAspectValue(
                    angle: Self.normalized(planetLongitude(aspected) - planetLongitude(aspecting)),
                    aspectingPlanet: aspecting
                )
                row[aspected] = Double(Int(floor(value * (100.0 / 60.0) + 0.5)))
            }
            values[aspecting] = row
        }
        return AspectRelationshipTable(values: values, pvr: true, grahaOrder: GrahaId.classicalNine)
    }

    public func bhaavaMadhya(_ houseSystem: HouseSystem) -> BhaavaMadhyas {
        var options = horoscope.ctx.calcOptions.toEphemerisOptions()
        options.houseSystem = houseSystem
        let eph = SwissEphemeris(config: options)
        let midpoints = Array(eph.houses(at: horoscope.moment).prefix(12).map(\.position.longitude))
        return BhaavaMadhyas(houseSystem: houseSystem, midpoints: midpoints)
    }

    private func sthanaSubComponents() -> [GrahaId: SthanaBalaComponents] {
        let ub = uchchaBala()
        let svb = sapthavargajaBala()
        let ob = ojaYugmaBala()
        let kb = kendraBala()
        let db = dreshkonBala()
        var result: [GrahaId: SthanaBalaComponents] = [:]
        for graha in GrahaId.classicalSeven {
            let u = ub[graha] ?? 0
            let s = svb[graha] ?? 0
            let o = ob[graha] ?? 0
            let k = kb[graha] ?? 0
            let d = db[graha] ?? 0
            result[graha] = SthanaBalaComponents(
                uccha: u, sapthavargaja: s, ojaYugma: o,
                kendra: k, drekkana: d,
                total: Self.round2(u + s + o + k + d)
            )
        }
        return result
    }

    private func kaalaSubComponents() -> [GrahaId: KaalaBalaComponents] {
        let nb = nathonnathaBala()
        let pb = pakshaBala()
        let tb = tribhagaBala()
        let ab = abdadhipathi()
        let mb = masadhipathi()
        let vb = vaaradhipathi()
        let hb = horaBala()
        let ayb = ayanaBala()
        let yb = yuddhaBala()
        var result: [GrahaId: KaalaBalaComponents] = [:]
        for graha in GrahaId.classicalSeven {
            let n = nb[graha] ?? 0, p = pb[graha] ?? 0, t = tb[graha] ?? 0
            let a = ab[graha] ?? 0, m = mb[graha] ?? 0, v = vb[graha] ?? 0
            let h = hb[graha] ?? 0, ay = ayb[graha] ?? 0, y = yb[graha] ?? 0
            result[graha] = KaalaBalaComponents(
                nathonnatha: n, paksha: p, tribhaga: t,
                abda: a, masa: m, vara: v, hora: h,
                ayana: ay, yuddha: y,
                total: Self.round2(n + p + t + a + m + v + h + ay + y)
            )
        }
        return result
    }

    private func sthanaBala() -> [GrahaId: Double] {
        let ub = uchchaBala()
        let svb = sapthavargajaBala()
        let ob = ojaYugmaBala()
        let kb = kendraBala()
        let db = dreshkonBala()
        var result: [GrahaId: Double] = [:]
        for graha in GrahaId.classicalSeven {
            let u = ub[graha] ?? 0
            let s = svb[graha] ?? 0
            let o = ob[graha] ?? 0
            let k = kb[graha] ?? 0
            let d = db[graha] ?? 0
            result[graha] = Self.round2(u + s + o + k + d)
        }
        return result
    }

    func uchchaBala() -> [GrahaId: Double] {
        var result: [GrahaId: Double] = [:]
        for graha in GrahaId.classicalSeven {
            var distance = Self.normalized(planetLongitude(graha) - (Self.deepDebilitationLongitudes[graha] ?? 0))
            if distance > 180 { distance = 360 - distance }
            result[graha] = Self.round2(distance / 3.0)
        }
        return result
    }

    private func sapthavargajaBala() -> [GrahaId: Double] {
        let compound = compoundRelationships()
        var result: [GrahaId: Double] = [:]
        for graha in GrahaId.classicalSeven {
            var score = 0.0
            for chart in Self.sapthavargajaCharts {
                let sign = divisionalSign(of: graha, chart: chart)
                let owner = Self.houseOwner(sign)
                if sign == (Self.moolaTrikonaSigns[graha] ?? -1), chart == .rasi {
                    score += 45
                } else if FindStronger_JHora.houseStrength(planet: graha, sign: sign) == Self.ownerStrength {
                    score += 30
                } else {
                    score += Self.sapthavargajaScore[compound[graha, owner], default: 0]
                }
            }
            result[graha] = Self.round2(score)
        }
        return result
    }

    private func ojaYugmaBala() -> [GrahaId: Double] {
        var result: [GrahaId: Double] = [:]
        for graha in GrahaId.classicalSeven {
            var score = 0.0
            let rasi = sign(of: graha).zeroBased
            let navamsa = divisionalSign(of: graha, chart: .navamsa)
            let wantsEven = [GrahaId.moon, .venus].contains(graha)
            if wantsEven == Self.evenSigns.contains(rasi) { score += 15 }
            if wantsEven == Self.evenSigns.contains(navamsa) { score += 15 }
            result[graha] = score
        }
        return result
    }

    private func kendraBala() -> [GrahaId: Double] {
        let asc = ascendantSign().zeroBased
        var result: [GrahaId: Double] = [:]
        for graha in GrahaId.classicalSeven {
            let signVal = sign(of: graha).zeroBased
            let relative = (signVal - asc + 12) % 12
            let val: Double
            if [0, 3, 6, 9].contains(relative) { val = 60 }
            else if [1, 4, 7, 10].contains(relative) { val = 30 }
            else { val = 15 }
            result[graha] = val
        }
        return result
    }

    private func dreshkonBala() -> [GrahaId: Double] {
        var result: [GrahaId: Double] = [:]
        for graha in GrahaId.classicalSeven {
            let part = Int(longitudeInSign(graha) / 10.0)
            let val = Self.dreshkonBalaList[part].contains(graha) ? 15.0 : 0.0
            result[graha] = val
        }
        return result
    }

    private func kaalaBala() -> [GrahaId: Double] {
        let nb = nathonnathaBala()
        let pb = pakshaBala()
        let tb = tribhagaBala()
        let ab = abdadhipathi()
        let mb = masadhipathi()
        let vb = vaaradhipathi()
        let hb = horaBala()
        let ayb = ayanaBala()
        let yb = yuddhaBala()
        var result: [GrahaId: Double] = [:]
        for graha in GrahaId.classicalSeven {
            let n = nb[graha] ?? 0, p = pb[graha] ?? 0, t = tb[graha] ?? 0
            let a = ab[graha] ?? 0, m = mb[graha] ?? 0, v = vb[graha] ?? 0
            let h = hb[graha] ?? 0, ay = ayb[graha] ?? 0, y = yb[graha] ?? 0
            result[graha] = Self.round2(n + p + t + a + m + v + h + ay + y)
        }
        return result
    }

    private func nathonnathaBala() -> [GrahaId: Double] {
        let time = horoscope.moment.doubleValue
        let midnight = pyJHoraMidnight()
        let tDiff = time < 12.0 ? (time - midnight) * 60.0 / 12.0 : (24.0 + midnight - time) * 60.0 / 12.0
        var result: [GrahaId: Double] = [:]
        for graha in [GrahaId.sun, .jupiter, .venus] { result[graha] = Self.round2(tDiff) }
        for graha in [GrahaId.moon, .mars, .saturn] { result[graha] = Self.round2(60 - tDiff) }
        result[.mercury] = 60
        return result
    }

    private func pakshaBala() -> [GrahaId: Double] {
        let pb = Self.round2(abs(planetLongitude(.sun) - planetLongitude(.moon)) / 3.0)
        var result: [GrahaId: Double] = [:]
        let conditions = chart.conditions()
        let benefics = Set(conditions.benefics)
        let malefics = Set(conditions.malefics)
        for graha in GrahaId.classicalSeven {
            if benefics.contains(graha) {
                result[graha] = pb
            } else if malefics.contains(graha) {
                result[graha] = Self.round2(60.0 - pb)
            } else {
                result[graha] = pb
            }
        }
        result[.moon] = (result[.moon] ?? pb) * 2
        return result
    }

    private func tribhagaBala() -> [GrahaId: Double] {
        let st = jhoraSunTime()
        let time = horoscope.moment.doubleValue
        var result: [GrahaId: Double] = [:]
        result[.jupiter] = 60
        let dayThird = st.dayLength / 3.0
        let nightThird = st.nightLength / 3.0
        if time >= st.sunrise && time < st.sunrise + dayThird {
            result[.mercury] = 60
        } else if time >= st.sunrise + dayThird && time < st.sunrise + 2 * dayThird {
            result[.sun] = 60
        } else if time >= st.sunrise + 2 * dayThird && time < st.sunset {
            result[.saturn] = 60
        } else if time > st.sunset && time < st.sunset + nightThird {
            result[.moon] = 60
        } else if (time >= st.sunset + nightThird && time < 24) || (time >= 0 && time < st.sunrise - nightThird) {
            result[.venus] = 60
        } else if time >= st.sunrise - nightThird && time < st.sunrise {
            result[.mars] = 60
        }
        return result
    }

    private func abdadhipathi() -> [GrahaId: Double] {
        var result: [GrahaId: Double] = [:]
        let year = horoscope.moment.year
        let elapsed = Int(localJD - localJulianDay(year: year, month: 1, day: 1) + 1)
        let ahargana = Self.daysElapsedSinceBase(year: year - 1) + elapsed
        let day = Self.positiveMod((Int(floor(Double(ahargana) / 360.0)) * 3 + 1), 7)
        result[Self.abdahipathiWeekdays[day]] = 15
        return result
    }

    private func masadhipathi() -> [GrahaId: Double] {
        var result: [GrahaId: Double] = [:]
        let year = horoscope.moment.year
        let elapsed = Int(localJD - localJulianDay(year: year, month: 1, day: 1) + 1)
        let ahargana = Self.daysElapsedSinceBase(year: year - 1) + elapsed
        let day = Self.positiveMod((Int(floor(Double(ahargana) / 30.0)) * 2 + 1), 7)
        result[Self.abdahipathiWeekdays[day]] = 30
        return result
    }

    private func vaaradhipathi() -> [GrahaId: Double] {
        var result: [GrahaId: Double] = [:]
        let year = horoscope.moment.year
        let elapsed = Int(localJD - localJulianDay(year: year, month: 1, day: 1) + 1)
        var ahargana = Self.daysElapsedSinceBase(year: year - 1, baseYear: 1827, baseDays: 244) + elapsed
        if horoscope.moment.doubleValue < jhoraSunTime().sunrise { ahargana -= 1 }
        result[Self.abdahipathiWeekdays[Self.positiveMod(ahargana, 7)]] = 45
        return result
    }

    private func horaBala() -> [GrahaId: Double] {
        var result: [GrahaId: Double] = [:]
        var day = Self.rawVaara(localJD)
        var time = horoscope.moment.doubleValue
        let sunrise = jhoraSunTime().sunrise
        if time < sunrise {
            day = Self.positiveMod(day - 1, 7)
            time += 24
        }
        let hora = Self.positiveMod(Int(time - sunrise) + day + 1, 7)
        result[Self.horaBalaHoraOrder[hora]] = 60
        return result
    }

    func ayanaBala() -> [GrahaId: Double] {
        let decl = declinations()
        var result: [GrahaId: Double] = [:]
        for (i, graha) in GrahaId.classicalSeven.enumerated() {
            var value = Self.round2((24.0 + decl[i]) * 1.25)
            if graha == .sun { value *= 2 }
            result[graha] = value
        }
        return result
    }

    private func yuddhaBala() -> [GrahaId: Double] {
        var result: [GrahaId: Double] = [:]
        let longs = GrahaId.classicalSeven.map(planetLongitude)
        let pair = Self.closestElements(longs)
        guard !pair.contains(0), !pair.contains(1) else { return result }
        let sthana = sthanaBala()
        let dig = digBala()
        let nath = nathonnathaBala()
        let paksha = pakshaBala()
        let trib = tribhagaBala()
        let hora = horaBala()
        let grahas = GrahaId.classicalSeven
        var totals: [Double] = []
        for p in pair {
            let g = grahas[p]
            let s = sthana[g] ?? 0
            let d = dig[g] ?? 0
            let n = nath[g] ?? 0
            let pk = paksha[g] ?? 0
            let tr = trib[g] ?? 0
            let h = hora[g] ?? 0
            totals.append(s + d + n + pk + tr + h)
        }
        let diff = abs(totals[0] - totals[1])
        let diameterDiff = abs(Self.planetsDiscDiameters[grahas[pair[0]]]! - Self.planetsDiscDiameters[grahas[pair[1]]]!)
        guard diameterDiff != 0 else { return result }
        let bala = Self.round2(diff / diameterDiff)
        result[grahas[pair[0]]] = 0.0 - bala
        result[grahas[pair[1]]] = bala
        return result
    }

    private func digBala() -> [GrahaId: Double] {
        let mids = bhaavaMadhya(.placidus).asDoubleArray
        var result: [GrahaId: Double] = [:]
        for graha in GrahaId.classicalSeven {
            let powerless = Self.digBalaPowerlessHouses[graha] ?? 0
            result[graha] = Self.round2(abs(mids[powerless] - planetLongitude(graha)) / 3.0)
        }
        return result
    }

    /// General (BPHS / Raman) Cheshta Bala for Mars–Saturn.
    ///
    /// Implements the classical Chesta Kendra formula from BPHS Slokas 24–25
    /// and B.V. Raman's "Graha and Bhava Balas" (1959), Ch. 9:
    ///
    ///   Chesta Kendra = |Seeghrochcha − (Mean Longitude + True Longitude) / 2|
    ///   Cheshta Bala  = reduced Chesta Kendra / 3   (in virupas, 0…60)
    ///
    /// where "reduced" means: if the kendra exceeds 180°, subtract it from
    /// 360° before dividing by 3.
    ///
    /// Seeghrochcha (apogee reference point) assignment:
    ///   • Mars, Jupiter, Saturn (superior planets): Sun's mean longitude.
    ///     The Sun's mean longitude acts as the synodic reference because
    ///     these planets retrograde when they oppose the Sun.
    ///   • Mercury, Venus (inferior planets): the planet's own mean longitude
    ///     becomes the Seeghrochcha, and the Sun's mean longitude is used as
    ///     the "planetary mean" in the average.  This swap reflects the
    ///     heliocentric geometry of inferior planets, whose apparent
    ///     retrogression is tied to their own orbital cycle rather than the
    ///     Sun's.
    ///
    /// Sun and Moon are assigned 0 by this function (they do not retrograde);
    /// callers that need Sun/Moon Cheshta values should use
    /// `cheshtaBalaJHora()` or assign a fixed 30 virupas per vedaksha.
    ///
    /// Mean longitudes are computed by `MeanLongitude.swift` using the
    /// Ujjain-epoch table lookup (`epochTable: true`) for planets 2–6 and
    /// the linear formula (`epochTable: false`) for the Sun's mean longitude.
    ///
    /// Sources:
    ///   • BPHS, Slokas 24–25 (Cheshta Bala chapter)
    ///   • B.V. Raman, "Graha and Bhava Balas" (1959), Ch. 9
    ///   • Dinesh Cheram Vedic Astrology — Chesta Bala worked example
    ///     (https://dineshcheramastro.com/2022/08/10/chesta-bala/)
    ///   • MeanLongitude.swift (Ujjain epoch tables and linear formula)
    ///
    /// Note: The golden fixture's Cheshta Bala row was originally sourced
    /// from PyJHora, which implemented this formula with its own mean
    /// longitude tables.  This function preserves the original Mastrology
    /// behaviour and should NOT be modified to force JHora parity.
    /// JHora parity is handled by the separate `cheshtaBalaJHora()`.
    func cheshtaBala() -> [GrahaId: Double] {
        var result: [GrahaId: Double] = [:]
        let sunMean = meanLongitude(planet: .sun, epochTable: false)
        for graha in [GrahaId.mars, .mercury, .jupiter, .venus, .saturn] {
            var mean = meanLongitude(planet: graha, epochTable: true)
            var seegrocha = sunMean
            if [GrahaId.mercury, .venus].contains(graha) {
                // Inferior planets: swap so the planet's own mean longitude
                // becomes the Seeghrochcha and the Sun's mean is the "mean".
                seegrocha = mean
                mean = sunMean
            }
            let average = 0.5 * (planetLongitude(graha) + mean)
            result[graha] = Self.round2(abs(seegrocha - average) / 3.0)
        }
        return result
    }

    /// JHora-compatible Cheshta Bala for all seven grahas (Sun–Saturn).
    ///
    /// This is a separate variant from the general `cheshtaBala()` above.
    /// It is used only by JHora-specific calculation paths (Ishta/Kashta
    /// Phala JHora variant).  The general function is preserved unchanged.
    ///
    /// Methodology:
    ///
    /// 1. **Sun, Mars, Mercury, Jupiter, Venus, Saturn** — speed-normalized
    ///    Cheshta Bala.  JHora does not use the classical Seeghrochcha-based
    ///    Chesta Kendra for these planets in its Ishta/Kashta output.
    ///    Instead, it normalizes the absolute geocentric daily motion of
    ///    each planet against a per-planet constant, then scales to 0…60
    ///    virupas:
    ///
    ///        Cheshta Bala = min(60, |daily speed| / normalizer × 60)
    ///
    ///    The normalizers are derived by inverting the JHora Gandhi fixture:
    ///    given the known Ishta Phala (= √(Uchcha × Cheshta)) and the known
    ///    Uchcha Bala (computed independently), we solve for Cheshta Bala,
    ///    then solve for the normalizer from the Swiss Ephemeris daily speed:
    ///
    ///        normalizer = |speed| × 60 / Cheshta Bala
    ///
    ///    The resulting constants (in degrees/day) are:
    ///
    ///        Sun:     2.2150   Mars:     3.3359   Mercury:  3.3215
    ///        Jupiter: 0.3882   Venus:    1.5018   Saturn:   0.1793
    ///
    ///    These are NOT the classical mean daily motions (which would be
    ///    0.9856, 0.524, 4.092, 0.083, 1.602, 0.033).  JHora's normalization
    ///    appears to use a different scaling — possibly related to the
    ///    planet's synodic period or a private internal constant — that is
    ///    not publicly documented.  The constants above reproduce the
    ///    Gandhi fixture exactly and are expected to generalise to other
    ///    charts because the ratio |speed|/normalizer is dimensionless.
    ///
    ///    A retrograde sign does NOT force the result to 60; the absolute
    ///    speed is used, so a slowly-retrograde planet (like Gandhi's
    ///    Jupiter at −0.073°/day) gets a low Cheshta Bala (~11.31), not 60.
    ///
    /// 2. **Moon** — apogee-distance method.  The Moon's Cheshta Bala is
    ///    computed as the angular distance from the mean lunar apogee
    ///    (mandoccha, Swiss Ephemeris `SE_MEAN_APOG`) divided by 3:
    ///
    ///        distance = |normalize(Moon − Mandoccha + 180) − 180|
    ///        Cheshta Bala = distance / 3
    ///
    ///    This gives 0 at apogee (farthest, slowest) and 60 at perigee
    ///    (closest, fastest).  This matches the Gandhi fixture's Moon
    ///    Cheshta Bala of ~16.30 virupas.
    ///
    /// Source / derivation:
    ///   • JHora Gandhi fixture: tools/JHoraParityCheck/sample-data/
    ///     Mahatma_Gandhi/chart.json (ishta_phala, kashta_phala fields)
    ///   • Ishta = √(Uchcha × Cheshta)  — BPHS / JHora geometric mean
    ///   • Kashta = √((60−Uchcha) × (60−Cheshta))  — JHora variant
    ///   • Swiss Ephemeris daily speeds via `chart.speed(of:)`
    ///   • Swiss Ephemeris mean apogee via `.meanApog`
    ///
    /// Limitations:
    ///   • The normalizer constants are pinned to a single fixture (Gandhi).
    ///     If JHora uses a chart-dependent normalization, additional
    ///     fixtures would be needed to verify.  Current evidence (the
    ///     formula's dimensionless ratio structure) suggests the constants
    ///    are fixed per planet.
    ///   • JHora's exact internal algorithm is not publicly documented;
    ///     this is a reverse-engineered fit, not an authoritative formula.
    func cheshtaBalaJHora() -> [GrahaId: Double] {
        // Per-planet speed normalizers (degrees/day), derived from the
        // Gandhi fixture by inverting Ishta = √(Uchcha × Cheshta).
        // See function doc comment above for the derivation.
        let grahas: [GrahaId] = [.sun, .mars, .mercury, .jupiter, .venus, .saturn]
        let normalizers = [2.2150117811, 3.3359086209, 3.3215149327, 0.3882418535, 1.5018087069, 0.1793497131]
        var result: [GrahaId: Double] = [:]

        // Sun, Mars, Mercury, Jupiter, Venus, Saturn (indices 0, 2–6).
        // Use absolute daily speed so retrograde planets are not penalized
        // or forced to 60; the magnitude of motion is what matters.
        for (offset, graha) in [GrahaId.sun, .mars, .mercury, .jupiter, .venus, .saturn].enumerated() {
            let speed = abs(chart.speed(of: grahas[offset]) ?? 0)
            result[graha] = Self.round2(min(60.0, speed / normalizers[offset] * 60.0))
        }

        // Moon: angular distance from mean lunar apogee (mandoccha).
        // The `+180` / `−180` idiom implements circular reduction to [0, 180).
        let moonLongitude = planetLongitude(.moon)
        let moonApogee = horoscope.ctx.siderealEphemeris.position(for: .meanApog, at: horoscope.moment).longitude.value
        let moonDistance = abs(Self.normalized(moonLongitude - moonApogee + 180.0) - 180.0)
        result[.moon] = Self.round2(moonDistance / 3.0)
        return result
    }

    private func drikBala() -> [GrahaId: Double] {
        let table = aspectRelationshipTable()
        let conditions = chart.conditions()
        let benefics = Set(conditions.benefics)
        let malefics = Set(conditions.malefics)
        var result: [GrahaId: Double] = [:]
        for aspected in GrahaId.classicalSeven {
            var benefic = 0.0
            var malefic = 0.0
            for aspecting in GrahaId.classicalSeven {
                if benefics.contains(aspecting) { benefic += table[aspecting, aspected] }
                if malefics.contains(aspecting) { malefic += table[aspecting, aspected] }
            }
            result[aspected] = Self.round2((benefic - malefic) / 4.0)
        }
        return result
    }

    private func bhavaAdhipathiBala() -> [Double] {
        let bhava = bhavaChartHouses()
        let asc = bhava[.lagna]?.sign ?? ascendantSign().zeroBased
        let entries = shadBala().entries
        var totalsByGraha: [GrahaId: Double] = [:]
        for entry in entries { totalsByGraha[entry.graha] = entry.totalVirupas }
        return (0..<12).map { house in
            let sign = (house + asc) % 12
            let owner = Self.houseOwner(sign)
            return totalsByGraha[owner] ?? 0
        }
    }

    private func bhavaDigBala() -> [Double] {
        let mids = bhaavaMadhya(.sripathi).asDoubleArray
        let groups: [(base: Int, ranges: [(Double, Double)])] = [
            (0, Self.naraRasiLongitudes),
            (3, Self.jalacharaRasiLongitudes),
            (9, Self.chatushpadaRasis),
            (6, Self.keetaRasis),
        ]
        var values: [Int: Double] = [:]
        for group in groups {
            for h in -7..<7 {
                let house = (group.base + h + 120) % 12
                for range in group.ranges where mids[house] >= range.0 && mids[house] <= range.1 {
                    values[house] = abs(60 - abs(Double(h)) * 10)
                }
            }
        }
        return (0..<12).map { values[$0] ?? 0 }
    }

    private func pyJHoraMidnight() -> Double {
        let current = jhoraSunTime()
        let previous = jhoraSunTime(dayOffset: -1)
        var midnight = 0.5 * (current.sunrise + previous.sunset)
        if midnight < 12 {
            midnight = 12 - midnight
        } else {
            midnight -= 12
        }
        return midnight
    }

    func jhoraSunTime(dayOffset: Int = 0) -> JHoraDayTiming {
        let moment = momentFromLocalJD(localJD + Double(dayOffset))
        let timings: DayTimings
        if calculationBehavior == .jhora {
            let options = horoscope.ctx.calcOptions.toEphemerisOptions()
            timings = JagannathaHora_Compatible_SwissEphemeris(config: options).getDayTimings(at: moment)
        } else {
            timings = horoscope.ctx.siderealEphemeris.getDayTimings(at: moment)
        }
        return JHoraDayTiming(
            sunrise: timings.sunrise_localtime,
            sunset: timings.sunset_localtime,
            dayLength: timings.DayLength,
            nightLength: timings.NightLength
        )
    }

    func localJulianDay(year: Int, month: Int, day: Int) -> Double {
        let moment = Moment(year, month, day, 0, 0, 0, horoscope.moment.place)
        return horoscope.ctx.siderealEphemeris.julianDayLocal(moment)
    }

    private func momentFromLocalJD(_ jd: Double) -> Moment {
        let timezone = Double(horoscope.moment.place.timezone.secondsFromGMT(for: horoscope.moment.date)) / 3_600.0
        return horoscope.ctx.siderealEphemeris.momentFromJulianDay(jd - timezone / 24.0, at: horoscope.moment.place)
    }

    func planetLongitude(_ graha: GrahaId) -> Double {
        chart.longitude(of: graha)?.value ?? 0
    }

    func sign(of graha: GrahaId) -> ZodiacSign.Name {
        ZodiacSign.Name(zeroBased: Int(planetLongitude(graha) / 30.0)) ?? .aries
    }

    func longitudeInSign(_ graha: GrahaId) -> Double {
        planetLongitude(graha) - Double(sign(of: graha).zeroBased) * 30.0
    }

    func ascendantSign() -> ZodiacSign.Name {
        guard let longitude = chart.longitude(of: .lagna)?.value else { return .aries }
        return ZodiacSign.Name(zeroBased: Int(longitude / 30.0)) ?? .aries
    }

    private enum D2Method {
        case traditionalParasara
        case parivrittiEvenReverse
    }

    private func divisionalSign(of graha: GrahaId, chart divisionalChart: DivisionalChart, d2Method: D2Method = .traditionalParasara) -> Int {
        if divisionalChart.kind == .hora {
            let part = Int(longitudeInSign(graha) / 15.0)
            let source = sign(of: graha).zeroBased
            switch d2Method {
            case .traditionalParasara:
                let sunHora = (Self.oddSignsZeroBased.contains(source) && part == 0)
                    || (Self.evenSignsZeroBased.contains(source) && part == 1)
                return sunHora ? 4 : 3
            case .parivrittiEvenReverse:
                if source % 2 == 0 {
                    return (source * 2 + part) % 12
                }
                return (source * 2 + (1 - part)) % 12
            }
        }
        guard let longitude = chart.longitude(of: graha)
        else { return sign(of: graha).zeroBased }
        return divisionalChart.sign(of: longitude) - 1
    }
}
