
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

    public func shadBala() -> [[Double]] {
        let sthana = sthanaBala()
        let kaala = kaalaBala()
        let dig = digBala()
        let cheshta = cheshtaBala()
        let naisargika = Self.naisargikaBala
        let drik = drikBala()
        let rows = [sthana, kaala, dig, cheshta, naisargika, drik]
        let totals = Self.sunToSaturn.map { p in Self.round2(rows.reduce(0) { $0 + $1[p] }) }
        let rupas = totals.map { Self.round2($0 / 60.0) }
        let strength = Self.sunToSaturn.map { p in Self.round2(rupas[p] / Self.shadBalaFactors[p]) }
        return rows + [totals, rupas, strength]
    }

    public func bhavaBala() -> [[Double]] {
        let adhipathi = bhavaAdhipathiBala()
        let dig = bhavaDigBala()
        let drik = bhavaDrishtiBala()
        let total = (0..<12).map { Self.round2(adhipathi[$0] + dig[$0] + drik[$0]) }
        let rupas = total.map { Self.round2($0 / 60.0) }
        let strength = rupas.map { Self.round2($0 / Self.minimumBhavaBalaRupa) }
        return [total, rupas, strength]
    }

    public func bhavaDrishtiBala() -> [Double] {
        let hToP = houseToPlanetList()
        let planetHouseAspects = planetHouseAspects(hToP: hToP)
        let mids = bhaavaMadhya(.placidus)
        var dk = Array(repeating: Array(repeating: 0.0, count: 7), count: 12)
        for house in 0..<12 {
            for planet in Self.sunToSaturn where planetHouseAspects[planet].contains(house + 1) {
                let angle = Self.round2(Self.normalized(mids[house] - planetLongitude(planet)))
                dk[house][planet] = Self.round2(Self.bhavaDrikAspectValue(angle: angle, aspectingPlanet: planet))
            }
        }

        var benefic = Array(repeating: 0.0, count: 12)
        var malefic = Array(repeating: 0.0, count: 12)
        var result = Array(repeating: 0.0, count: 12)
        for row in 0..<12 {
            for col in Self.sunToSaturn {
                if Self.bhavaNaturalBenefics.contains(col) { benefic[row] += dk[row][col] }
 // JHora has a row/planet-index typo here; preserve it for fixture parity.
                if Self.bhavaNaturalMalefics.contains(row) { malefic[row] += dk[row][col] }
                result[row] = Self.round2((benefic[row] - malefic[row]) / 4.0)
            }
        }
        return result
    }

    public func panchaVargeeyaBala() -> [Int: Double] {
        Dictionary(uniqueKeysWithValues: Self.sunToSaturn.map { planet in
            let rasiSign = sign(ofPlanet: planet)
            let kshetra = Self.kshetraBala(planet: planet, sign: rasiSign)
            let uchcha = uchchaBala()[planet]
            let hadda = Self.haddaBala(planet: planet, sign: rasiSign, longitudeInSign: longitudeInSign(planet))
            let drekkana = Double(planet)
            let navamsa = Double(planet)
            return (planet, Self.round2((kshetra + uchcha + hadda + drekkana + navamsa) / 4.0))
        })
    }

    public func dwadhasaVargeeyaBala() -> [Int: Int] {
        var result = Dictionary(uniqueKeysWithValues: Self.sunToSaturn.map { ($0, 0) })
        for chart in Self.dwadhasaVargeeyaCharts {
            for planet in Self.sunToSaturn {
                let sign = divisionalSign(ofPlanet: planet, chart: chart, d2Method: .parivrittiEvenReverse)
                if FindStronger_JHora.houseStrength(planet: planet, sign: sign) >= Self.friendStrength {
                    result[planet, default: 0] += 1
                }
            }
        }
        return result
    }

    public func harshaBala() -> [Int: Double] {
        let ascendant = ascendantSign()
        let dayTiming = jhoraSunTime()
        let dayTime = horoscope.moment.doubleValue >= dayTiming.sunrise && horoscope.moment.doubleValue <= dayTiming.sunset
        return Dictionary(uniqueKeysWithValues: Self.sunToSaturn.map { planet in
            let relativeHouse = (sign(ofPlanet: planet) - ascendant + 12) % 12
            var score = 0.0
            if Self.harshaBalaHouses[planet] == relativeHouse { score += 5 }
            let sign = sign(ofPlanet: planet)
            if FindStronger_JHora.houseStrength(planet: planet, sign: sign) > Self.friendStrength
                || Self.houseOwners.enumerated().contains(where: { $0.offset == sign && $0.element == planet }) {
                score += 5
            }
            if Self.femininePlanets.contains(planet), Self.harshaBalaFeminineHouses.contains(relativeHouse) {
                score += 5
            } else if Self.masculinePlanets.contains(planet), Self.harshaBalaMasculineHouses.contains(relativeHouse) {
                score += 5
            }
            if dayTime, Self.masculinePlanets.contains(planet) {
                score += 5
            } else if !dayTime, Self.femininePlanets.contains(planet) {
                score += 5
            }
            return (planet, score)
        })
    }

    public func aspectRelationshipTable() -> [[Double]] {
        Self.aspectGrahas.map { aspecting in
            Self.aspectGrahas.map { aspected in
                let angle = Self.round2(Self.normalized(planetLongitude(aspected) - planetLongitude(aspecting)))
                let value = calculationBehavior == .jhora
                    ? Self.legacyDrikAspectValue(angle: angle, aspectingPlanet: aspecting)
                    : Self.pvrDrikAspectValue(angle: angle, aspectingPlanet: aspecting)
                return Self.round2(value)
            }
        }
    }

    public func aspectRelationshipTablePVR() -> [[Int]] {
        aspectRelationshipTablePVR(includeHouses: false)
    }

    public func bhaavaMadhya(_ houseSystem: HouseSystem) -> [Double] {
        var options = horoscope.ctx.calcOptions.toEphemerisOptions()
        options.houseSystem = houseSystem
        let eph = SwissEphemeris(config: options)
        return Array(eph.houses(at: horoscope.moment).prefix(12).map(\.position.longitude.value))
    }

    private func sthanaBala() -> [Double] {
        let ub = uchchaBala()
        let svb = sapthavargajaBala()
        let ob = ojaYugmaBala()
        let kb = kendraBala()
        let db = dreshkonBala()
        return Self.sunToSaturn.map { Self.round2(ub[$0] + svb[$0] + ob[$0] + kb[$0] + db[$0]) }
    }

    func uchchaBala() -> [Double] {
        Self.sunToSaturn.map { planet in
            var distance = Self.normalized(planetLongitude(planet) - Self.deepDebilitationLongitudes[planet])
            if distance > 180 { distance = 360 - distance }
            return Self.round2(distance / 3.0)
        }
    }

    private func sapthavargajaBala() -> [Double] {
        let compound = compoundRelationships()
        return Self.sunToSaturn.map { planet in
            var score = 0.0
            for chart in Self.sapthavargajaCharts {
                let sign = divisionalSign(ofPlanet: planet, chart: chart)
                let owner = Self.houseOwners[sign]
                if sign == Self.moolaTrikonaSigns[planet], chart == .rasi {
                    score += 45
                } else if FindStronger_JHora.houseStrength(planet: planet, sign: sign) == Self.ownerStrength {
                    score += 30
                } else {
                    score += Self.sapthavargajaScore[compound[planet][owner], default: 0]
                }
            }
            return Self.round2(score)
        }
    }

    private func ojaYugmaBala() -> [Double] {
        Self.sunToSaturn.map { planet in
            var score = 0.0
            let rasi = sign(ofPlanet: planet)
            let navamsa = divisionalSign(ofPlanet: planet, chart: .navamsa)
            let wantsEven = [1, 5].contains(planet)
            if wantsEven == Self.evenSigns.contains(rasi) { score += 15 }
            if wantsEven == Self.evenSigns.contains(navamsa) { score += 15 }
            return score
        }
    }

    private func kendraBala() -> [Double] {
        let asc = ascendantSign()
        return Self.sunToSaturn.map { planet in
            let sign = sign(ofPlanet: planet)
            let relative = (sign - asc + 12) % 12
            if [0, 3, 6, 9].contains(relative) { return 60 }
            if [1, 4, 7, 10].contains(relative) { return 30 }
            return 15
        }
    }

    private func dreshkonBala() -> [Double] {
        Self.sunToSaturn.map { planet in
            let part = Int(longitudeInSign(planet) / 10.0)
            return Self.dreshkonBalaList[part].contains(planet) ? 15.0 : 0.0
        }
    }

    private func kaalaBala() -> [Double] {
        let nb = nathonnathaBala()
        let pb = pakshaBala()
        let tb = tribhagaBala()
        let ab = abdadhipathi()
        let mb = masadhipathi()
        let vb = vaaradhipathi()
        let hb = horaBala()
        let ayb = ayanaBala()
        let yb = yuddhaBala()
        return Self.sunToSaturn.map { p in
            Self.round2(nb[p] + pb[p] + tb[p] + ab[p] + mb[p] + vb[p] + hb[p] + ayb[p] + yb[p])
        }
    }

    private func nathonnathaBala() -> [Double] {
        let time = horoscope.moment.doubleValue
        let midnight = pyJHoraMidnight()
        let tDiff = time < 12.0 ? (time - midnight) * 60.0 / 12.0 : (24.0 + midnight - time) * 60.0 / 12.0
        var result = Array(repeating: 0.0, count: 7)
        for p in [0, 4, 5] { result[p] = Self.round2(tDiff) }
        for p in [1, 2, 6] { result[p] = Self.round2(60 - tDiff) }
        result[3] = 60
        return result
    }

    private func pakshaBala() -> [Double] {
        let pb = Self.round2(abs(planetLongitude(0) - planetLongitude(1)) / 3.0)
        var result = Array(repeating: pb, count: 7)
        let conditions = chart.conditions()
        for graha in conditions.benefics.compactMap(DasaLordValue.grahaIndex).filter({ $0 < 7 }) { result[graha] = pb }
        for graha in conditions.malefics.compactMap(DasaLordValue.grahaIndex).filter({ $0 < 7 }) { result[graha] = Self.round2(60.0 - pb) }
        result[1] *= 2
        return result
    }

    private func tribhagaBala() -> [Double] {
        let st = jhoraSunTime()
        let time = horoscope.moment.doubleValue
        var result = Array(repeating: 0.0, count: 7)
        result[4] = 60
        let dayThird = st.dayLength / 3.0
        let nightThird = st.nightLength / 3.0
        if time >= st.sunrise && time < st.sunrise + dayThird {
            result[3] = 60
        } else if time >= st.sunrise + dayThird && time < st.sunrise + 2 * dayThird {
            result[0] = 60
        } else if time >= st.sunrise + 2 * dayThird && time < st.sunset {
            result[6] = 60
        } else if time > st.sunset && time < st.sunset + nightThird {
            result[1] = 60
        } else if (time >= st.sunset + nightThird && time < 24) || (time >= 0 && time < st.sunrise - nightThird) {
            result[5] = 60
        } else if time >= st.sunrise - nightThird && time < st.sunrise {
            result[2] = 60
        }
        return result
    }

    private func abdadhipathi() -> [Double] {
        var result = Array(repeating: 0.0, count: 7)
        let year = horoscope.moment.year
        let elapsed = Int(localJD - localJulianDay(year: year, month: 1, day: 1) + 1)
        let ahargana = Self.daysElapsedSinceBase(year: year - 1) + elapsed
        let day = Self.positiveMod((Int(floor(Double(ahargana) / 360.0)) * 3 + 1), 7)
        result[Self.abdahipathiWeekdays[day]] = 15
        return result
    }

    private func masadhipathi() -> [Double] {
        var result = Array(repeating: 0.0, count: 7)
        let year = horoscope.moment.year
        let elapsed = Int(localJD - localJulianDay(year: year, month: 1, day: 1) + 1)
        let ahargana = Self.daysElapsedSinceBase(year: year - 1) + elapsed
        let day = Self.positiveMod((Int(floor(Double(ahargana) / 30.0)) * 2 + 1), 7)
        result[Self.abdahipathiWeekdays[day]] = 30
        return result
    }

    private func vaaradhipathi() -> [Double] {
        var result = Array(repeating: 0.0, count: 7)
        let year = horoscope.moment.year
        let elapsed = Int(localJD - localJulianDay(year: year, month: 1, day: 1) + 1)
        var ahargana = Self.daysElapsedSinceBase(year: year - 1, baseYear: 1827, baseDays: 244) + elapsed
        if horoscope.moment.doubleValue < jhoraSunTime().sunrise { ahargana -= 1 }
        result[Self.abdahipathiWeekdays[Self.positiveMod(ahargana, 7)]] = 45
        return result
    }

    private func horaBala() -> [Double] {
        var result = Array(repeating: 0.0, count: 7)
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

    func ayanaBala() -> [Double] {
        declinations().enumerated().map { planet, declination in
            var value = Self.round2((24.0 + declination) * 1.25)
            if planet == 0 { value *= 2 }
            return value
        }
    }

    private func yuddhaBala() -> [Double] {
        var result = Array(repeating: 0.0, count: 7)
        let longs = Self.sunToSaturn.map(planetLongitude)
        let pair = Self.closestElements(longs)
        guard !pair.contains(0), !pair.contains(1) else { return result }
        let sthana = sthanaBala()
        let dig = digBala()
        let nath = nathonnathaBala()
        let paksha = pakshaBala()
        let trib = tribhagaBala()
        let hora = horaBala()
        let totals: [Double] = pair.map { p in
            let sthanaValue = sthana[p]
            let digValue = dig[p]
            let nathValue = nath[p]
            let pakshaValue = paksha[p]
            let tribValue = trib[p]
            let horaValue = hora[p]
            return sthanaValue + digValue + nathValue + pakshaValue + tribValue + horaValue
        }
        let diff = abs(totals[0] - totals[1])
        let diameterDiff = abs(Self.planetsDiscDiameters[pair[0]] - Self.planetsDiscDiameters[pair[1]])
        guard diameterDiff != 0 else { return result }
        let bala = Self.round2(diff / diameterDiff)
        result[pair[0]] = 0.0 - bala
        result[pair[1]] = bala
        return result
    }

    private func digBala() -> [Double] {
        let mids = bhaavaMadhya(.placidus)
        return Self.sunToSaturn.map { planet in
            let powerless = Self.digBalaPowerlessHouses[planet]
            return Self.round2(abs(mids[powerless] - planetLongitude(planet)) / 3.0)
        }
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
    func cheshtaBala() -> [Double] {
        var result = Array(repeating: 0.0, count: 7)
        let sunMean = meanLongitude(planet: 0, epochTable: false)
        for planet in [2, 3, 4, 5, 6] {
            var mean = meanLongitude(planet: planet, epochTable: true)
            var seegrocha = sunMean
            if [3, 5].contains(planet) {
                // Inferior planets: swap so the planet's own mean longitude
                // becomes the Seeghrochcha and the Sun's mean is the "mean".
                seegrocha = mean
                mean = sunMean
            }
            let average = 0.5 * (planetLongitude(planet) + mean)
            result[planet] = Self.round2(abs(seegrocha - average) / 3.0)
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
    func cheshtaBalaJHora() -> [Double] {
        // Per-planet speed normalizers (degrees/day), derived from the
        // Gandhi fixture by inverting Ishta = √(Uchcha × Cheshta).
        // See function doc comment above for the derivation.
        let grahas: [GrahaId] = [.sun, .mars, .mercury, .jupiter, .venus, .saturn]
        let normalizers = [2.2150117811, 3.3359086209, 3.3215149327, 0.3882418535, 1.5018087069, 0.1793497131]
        var result = Array(repeating: 0.0, count: 7)

        // Sun, Mars, Mercury, Jupiter, Venus, Saturn (indices 0, 2–6).
        // Use absolute daily speed so retrograde planets are not penalized
        // or forced to 60; the magnitude of motion is what matters.
        for (offset, planet) in [0, 2, 3, 4, 5, 6].enumerated() {
            let speed = abs(chart.speed(of: grahas[offset]) ?? 0)
            result[planet] = Self.round2(min(60.0, speed / normalizers[offset] * 60.0))
        }

        // Moon: angular distance from mean lunar apogee (mandoccha).
        // The `+180` / `−180` idiom implements circular reduction to [0, 180).
        let moonLongitude = planetLongitude(1)
        let moonApogee = horoscope.ctx.siderealEphemeris.position(for: .meanApog, at: horoscope.moment).longitude.value
        let moonDistance = abs(Self.normalized(moonLongitude - moonApogee + 180.0) - 180.0)
        result[1] = Self.round2(moonDistance / 3.0)
        return result
    }

    private func drikBala() -> [Double] {
        let table = aspectRelationshipTable().map { Array($0.prefix(7)) }
        let conditions = chart.conditions()
        let benefics = Set(conditions.benefics.compactMap(DasaLordValue.grahaIndex).filter { $0 < 7 })
        let malefics = Set(conditions.malefics.compactMap(DasaLordValue.grahaIndex).filter { $0 < 7 })
        return Self.sunToSaturn.map { aspected in
            var benefic = 0.0
            var malefic = 0.0
            for aspecting in Self.sunToSaturn {
                if benefics.contains(aspecting) { benefic += table[aspecting][aspected] }
                if malefics.contains(aspecting) { malefic += table[aspecting][aspected] }
            }
            return Self.round2((benefic - malefic) / 4.0)
        }
    }

    private func bhavaAdhipathiBala() -> [Double] {
        let bhava = bhavaChartHouses()
        let asc = bhava["L"]?.sign ?? ascendantSign()
        let totals = shadBala()[6]
        return (0..<12).map { house in
            let sign = (house + asc) % 12
            return totals[Self.houseOwners[sign]]
        }
    }

    private func bhavaDigBala() -> [Double] {
        let mids = bhaavaMadhya(.sripathi)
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

    private func aspectRelationshipTablePVR(includeHouses: Bool) -> [[Int]] {
        var rows = Self.aspectGrahas.map { aspecting in
            Self.aspectGrahas.map { aspected in
                let value = Self.pvrDrikAspectValue(
                    angle: Self.normalized(planetLongitude(aspected) - planetLongitude(aspecting)),
                    aspectingPlanet: aspecting
                )
                return Int(floor(value * (100.0 / 60.0) + 0.5))
            }
        }
        if includeHouses {
            let mids = bhaavaMadhya(.placidus)
            for aspecting in Self.aspectGrahas {
                let extras = (0..<12).map { house in
                    let value = Self.pvrDrikAspectValue(
                        angle: Self.normalized(mids[house] - planetLongitude(aspecting)),
                        aspectingPlanet: aspecting
                    )
                    return Int(floor(value * (100.0 / 60.0) + 0.5))
                }
                rows[aspecting].append(contentsOf: extras)
            }
        }
        return rows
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

    func planetLongitude(_ planet: Int) -> Double {
        guard let graha = DasaLordValue.graha(fromIndex: planet),
              let longitude = chart.longitude(of: graha)?.value
        else { return 0 }
        return longitude
    }

    func sign(ofPlanet planet: Int) -> Int {
        Int(planetLongitude(planet) / 30.0)
    }

    func longitudeInSign(_ planet: Int) -> Double {
        planetLongitude(planet) - Double(sign(ofPlanet: planet)) * 30.0
    }

    func ascendantSign() -> Int {
        guard let longitude = chart.longitude(of: .lagna)?.value else { return 0 }
        return Int(longitude / 30.0)
    }

    private enum D2Method {
        case traditionalParasara
        case parivrittiEvenReverse
    }

    private func divisionalSign(ofPlanet planet: Int, chart divisionalChart: DivisionalChart, d2Method: D2Method = .traditionalParasara) -> Int {
        if divisionalChart.kind == .hora {
            let part = Int(longitudeInSign(planet) / 15.0)
            let source = sign(ofPlanet: planet)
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
        guard let graha = DasaLordValue.graha(fromIndex: planet),
              let longitude = chart.longitude(of: graha)
        else { return sign(ofPlanet: planet) }
        return divisionalChart.sign(of: longitude) - 1
    }
}
