import Foundation
import CSwissEphemeris

public class JagannathaHora_Compatible_SwissEphemeris: SwissEphemeris, @unchecked Sendable {
    
    public override func position(for planet: EphemerisBodyId, at date: Moment) -> Position {
        let pointer = DoublePtr.allocate(capacity: 6)
        let error = Int8Ptr.allocate(capacity: 256)

        defer {
			pointer.deinitialize(count: 6)
			pointer.deallocate()
            error.deallocate()
		}
        pointer.initialize(repeating: 0, count: 6)
        var retval: Int32 = 0

        initialiseFor(date)
        var SwephFlag = getCommonSwephFlags(AyanamshaType.None, ctx.observerPosition);
        // JHora uses true geometric positions (SEFLG_TRUEPOS, no nutation) for
        // sidereal mode, but true positions WITH nutation for tropical mode.
        // When ayanamsa is .None, use TRUEPOS without NONUT.
        if ctx.ayanamshaType != .None {
            SwephFlag |= getPlanetSpecificSwephFlags();
        } else {
            SwephFlag |= SEFLG_TRUEPOS
        }
            
        let swePlanetId = GetFlagsForBody(planet);

        retval = swe_calc_ut(julianDayUT(date), swePlanetId, SwephFlag, pointer, error)
        
        if retval < 0 {
            _ = String(cString: error)
            return Position()
 //throw EphemerisError.runtimeError(message)
        }

 //var chkIfDataLoaded = isEphemerisDataLoaded()
        var longi = pointer[0]

        if ctx.ayanamshaType == .jagannatha {
 // Jagannatha is JHora's special case: grahas (and only grahas — not
 // the earth-anchored Lagna/houses) are projected onto the J2000
 // solar-system invariable (Vishnu-nabhi) plane, then the plane
 // ayanamsa is removed. Validated against live JHora to < 1″.
            if let projected = JagannathaAyanamsa.grahaLongitude(
                swePlanetId: swePlanetId,
                julianDayUT: julianDayUT(date),
                julianDayET: ephemerisTime(at: date)) {
                longi = projected
            }
        } else if ctx.ayanamshaType != .None {
 //TODO blindly subtracting longi double value can cause it to go over 360 deg
            let aya = ayanamsa(at: date);
            longi -= aya; //subtract ayanamsa to get sidereal position
        }

        if (planet == EphemerisBodyId.kethu)
        {
 //TODO blindly adding longi double value can cause it to go over 360 deg
 //the ephemeris calculates only lunar node rahu. So, to get kethu, calc for rahu and then add 180 degrees
            longi += 180.0;
        }

        var pos = Position()
        pos.longitude = Degree(longi)
		pos.latitude = pointer[1]
		pos.distance = pointer[2]
		pos.speedLongitude = pointer[3]
		pos.speedLatitude = pointer[4]
		pos.speedDistance = pointer[5]
		return pos
    }

    public override func houses(at date: Moment) -> [NumberedPosition] {
        initialiseFor(date)
        let p = date.place;
        let hsys = ctx.houseSystem;


        // tropical houses then subtract ayanamsa.
        let cusps = DoublePtr.allocate(capacity: 37)
        let ascmc = DoublePtr.allocate(capacity: 10)
        defer {
            cusps.deallocate()
            ascmc.deallocate()
        }
        // JHora includes nutation for houses/ascendant even when the ayanamsa
        // is on the mean ecliptic. Do NOT add SEFLG_NONUT here.
        let _SwephFlagForHouses = getCommonSwephFlags(AyanamshaType.None, ctx.observerPosition);

        let retval = swe_houses_ex(julianDayUT(date), _SwephFlagForHouses,
                p.latitude.value, p.longitude.value,
                Int32(HouseSystemToChar(hsys).asciiValue!), cusps, ascmc)

        if retval < 0 {
            //throw EphemerisError.runtimeError("swe_houses_ex returned error for unknown reasons")
            return []
        }

 //TODO use when needed
        /*
        var asmc = new EclipticHouseCoordinates();
        asmc.Ascendant = new ZodiacCuspPoint() { DisplayShortName = asmcNames[0], longitude = ascmcCusps[0]};
        asmc.MC = new ZodiacCuspPoint() { DisplayShortName = asmcNames[1], longitude = ascmcCusps[1]};
        asmc.ARMC = new ZodiacCuspPoint() { DisplayShortName = asmcNames[2], longitude = ascmcCusps[2]};
        asmc.Vertex = new ZodiacCuspPoint() { DisplayShortName = asmcNames[3], longitude = ascmcCusps[3]};
        asmc.EquatorialAscendant = new ZodiacCuspPoint() { DisplayShortName = asmcNames[4], longitude = ascmcCusps[4]};
        asmc.CoAscendantKoch = new ZodiacCuspPoint() { DisplayShortName = asmcNames[5], longitude = ascmcCusps[5]};
        asmc.CoAscendantMunkasey = new ZodiacCuspPoint() { DisplayShortName = asmcNames[6], longitude = ascmcCusps[6]};
        asmc.PolarAcsendant = new ZodiacCuspPoint() { DisplayShortName = asmcNames[7], longitude = ascmcCusps[7]};
        */

 //cusps[0]
        var houses: [NumberedPosition] = []
        let houseCount = totalHouseCount(ctx.houseSystem)

        for i in houseCount {
            var longi = cusps[i]

            if (ctx.ayanamshaType != .None) {
                 //TODO blindly subtracting longi double value can cause it to go over 360 deg
                let aya = houseAyanamsa(at: date); 
                longi -= aya; //subtract ayanamsa to get sidereal position
            }

            var house = NumberedPosition(i, longitude: longi)
            house.abbr = cuspNames[i - 1]

            houses.append(house)
        }

        return houses
    }

    /// Returns the house count range for the current house system.
    private func totalHouseCount(_ hsys: HouseSystem) -> CountableClosedRange<Int> {
        return hsys == .gauquelinSector ? 1...37 : 1...13
    }

    public override func ascendant(at date: Moment) -> Position {
        initialiseFor(date)
        let p = date.place;
        let hsys = ctx.houseSystem;

        let cusps = DoublePtr.allocate(capacity: 37)
        let ascmc = DoublePtr.allocate(capacity: 10)
        defer {
            cusps.deallocate()
            ascmc.deallocate()
        }

        // JHora includes nutation for houses/ascendant even when the ayanamsa
        // is on the mean ecliptic. Do NOT add SEFLG_NONUT here.
        let _SwephFlagForHouses = getCommonSwephFlags(AyanamshaType.None, ctx.observerPosition);

        let retval = swe_houses_ex(julianDayUT(date), _SwephFlagForHouses,
                p.latitude.value, p.longitude.value,
                Int32(HouseSystemToChar(hsys).asciiValue!), cusps, ascmc)

        if retval < 0 {
            //throw EphemerisError.runtimeError("swe_houses_ex returned error for unknown reasons")
            return Position()
        }

        var longi = ascmc[0]

        if (ctx.ayanamshaType != .None) {
             //TODO blindly subtracting longi double value can cause it to go over 360 deg
            let aya = houseAyanamsa(at: date); 
            longi -= aya; //subtract ayanamsa to get sidereal position
        }

        return Position(longitude: longi)
    }

    public override func julianDay(_  date: Date,  at p: Place, _ calendarType: DateCalendar = .Gregorian) -> Double {
        let utc = date.toUniversalTime(at: p);

        let components = Calendar.current.dateComponents([.year, .month, .day, .hour], from: utc)
        let year = components.year!;
        let month = components.month!;
        let day = components.day!;
        let hour = components.hour!;
        let minute = components.minute ?? 0;
        let second = Double(components.second ?? 0) + Double(components.nanosecond ?? 0) / 1_000_000_000.0

        let hoursInDouble: Double = Double(hour) + Double(minute) / 60.0 + second / 3_600.0

        return swe_julday(Int32(year), Int32(month), 
        Int32(day), hoursInDouble, GetCalendarFlag(calendarType));
    }

    public override func julianDayLocal(_ at: Moment) -> Double {
        let localHours = Double(at.hour) + Double(at.minute) / 60.0 + Double(at.second) / 3_600.0
        return swe_julday(
            Int32(at.year),
            Int32(at.month),
            Int32(at.day),
            localHours,
            GetCalendarFlag(at.calendarType)
        )
    }

    public override func getDayTimings(at moment: Moment) -> DayTimings {
        initialiseFor(moment)

        let sunrise = jhoraSunTime(at: moment, rise: true)
        var sunset = jhoraSunTime(at: moment, rise: false)
        let nextMoment = moment.addDays(1)
        let nextSunrise = jhoraSunTime(at: nextMoment, rise: true)
        let nextSunset = jhoraSunTime(at: nextMoment, rise: false)

        if sunset < sunrise {
            sunset += 24.0
        }

        var timings = DayTimings()
        timings.sunrise_localtime = sunrise
        timings.sunset_localtime = sunset
        timings.next_sunrise_localtime = nextSunrise
        timings.next_sunset_localtime = nextSunset
        timings.DayLength = sunset - sunrise
        timings.NightLength = 24.0 + nextSunrise - sunset
        timings.TotalSolarDayLength = timings.DayLength + timings.NightLength

        let timezone = timezoneHours(at: moment)
        timings.SunriseMoment = momentFromJulianDay(localMidnightJD(for: moment) + sunrise / 24.0 - timezone / 24.0, at: moment.place)
        timings.SunsetMoment = momentFromJulianDay(localMidnightJD(for: moment) + sunset / 24.0 - timezone / 24.0, at: moment.place)
        timings.NextSunriseMoment = momentFromJulianDay(localMidnightJD(for: nextMoment) + nextSunrise / 24.0 - timezone / 24.0, at: moment.place)

        return timings
    }

    private func jhoraSunTime(at moment: Moment, rise: Bool) -> Double {
        let jdUTC = localMidnightJD(for: moment)
        let timezone = timezoneHours(at: moment)

        let geopos = DoublePtr.allocate(capacity: 3)
        let tret = DoublePtr.allocate(capacity: 6)
        let serr = Int8Ptr.allocate(capacity: 256)
        let starName = CharPtr.allocate(capacity: 1)

        defer {
            geopos.deallocate()
            tret.deallocate()
            serr.deallocate()
            starName.deallocate()
        }

        var placeDetails = [moment.place.longitude.value, moment.place.latitude.value, moment.place.altitude]
        geopos.initialize(from: &placeDetails, count: placeDetails.count)
        starName.pointee = 0

        let planetFlags = SEFLG_SWIEPH | SEFLG_SIDEREAL | SEFLG_TRUEPOS | SEFLG_NONUT | SEFLG_NOGDEFL | SEFLG_SPEED
        // JHora uses SE_BIT_FORCE_SLOW_METHOD for precise rise/set — without it
        // sunrise is ~2.6s early (5:54:59 vs 5:55:02 for the Gandhi fixture).
        let riseSetFlags = (rise ? SE_CALC_RISE : SE_CALC_SET) | Self.jhoraHinduRisingFlag | SE_BIT_FORCE_SLOW_METHOD

        _ = swe_rise_trans(
            jdUTC - timezone / 24.0,
            SE_SUN,
            starName,
            planetFlags,
            riseSetFlags,
            geopos,
            moment.place.atmosphericPressure,
            moment.place.atmosphericTemperature,
            tret,
            serr
        )

        return (tret[0] - jdUTC) * 24.0 + timezone
    }

    private func localMidnightJD(for moment: Moment) -> Double {
        swe_julday(Int32(moment.year), Int32(moment.month), Int32(moment.day), 0.0, GetCalendarFlag(moment.calendarType))
    }

    private func timezoneHours(at moment: Moment) -> Double {
        Double(moment.place.timezone.secondsFromGMT(for: moment.date)) / 3_600.0
    }

 /// Swiss Ephemeris `SE_BIT_HINDU_RISING`; Swift cannot import the macro
 /// because the C definition is an expression.
    private static let jhoraHinduRisingFlag: Int32 = 896

 // MARK: - Ayanamsa

 /// Ayanamsa used for earth-anchored Lagna and houses. JHora computes the
 /// Lagna/houses on the **true** equinox of date (with nutation), then
 /// subtracts the ayanamsa. For most star-anchor modes, the graha ayanamsa
 /// (mean ecliptic, SEFLG_NONUT) is also correct for houses. For True Mula,
 /// JHora's λ Scorpii catalog position differs from Swiss's; computing the
 /// star with nutation included (no SEFLG_NONUT) compensates for this
 /// catalog difference, producing the correct house ayanamsa. Jagannatha
 /// uses its own invariable-plane display ayanamsa.
    private func houseAyanamsa(at moment: Moment) -> Double {
        let type = ctx.ayanamshaType
        if type == .None { return 0.0 }
        if type == .jagannatha {
            return JagannathaAyanamsa.jagannathaDisplayAyanamsa(julianDayET: ephemerisTime(at: moment))
        }
        // True Mula: JHora's λ Sco catalog differs from Swiss by ~14.8″.
        // Computing the star with nutation (no NONUT) compensates for this
        // difference in the house ayanamsa. Grahas still use NONUT (mean
        // ecliptic) and match because the catalog difference is consistent.
        if type == .TrueMula {
            if let anchor = Self.starAnchor(for: type) {
                if let value = Self.starAyanamsa(julianDayET: ephemerisTime(at: moment),
                                                 star: anchor.star,
                                                 reference: anchor.reference,
                                                 nonut: false) {
                    return value
                }
            }
        }
        return ayanamsa(at: moment)
    }

 /// JHora-specific sidereal-mode overrides. JHora uses IAU 1976 precession
 /// for all ayanamsas, while Swiss Ephemeris uses Newcomb precession for
 /// Raman, Krishnamurti, and Fagan/Bradley (causing ~0.8″ offsets). JHora
 /// also uses slightly different epoch constants for De Luce and Deva-datta.
 /// These are all mapped to `SE_SIDM_USER` with the correct t0/ayan_t0 so
 /// Swiss uses its default (IAU 1976) precession model.
    override func setSiderealMode(_ ayanamsaType: AyanamshaType) {
        if ayanamsaType == .None { return }

        // JHora-specific ayanamsas that need SE_SIDM_USER with custom constants
        let J1900 = 2415020.0
        let jhoraUserModes: [AyanamshaType: (t0: Double, ayan_t0: Double)] = [
            .deluce:       (1721057.5, -0.006134),   // ~22" offset vs Swiss SE_SIDM_DELUCE
            .devadatta:    (Double(swe_julday(313, 1, 1, 0, SE_JUL_CAL)), 0.0018), // ephemeris-based, epoch 313 AD
            .Raman:        (J1900, 360.0 - 338.98556),    // IAU 1976 instead of Newcomb
            .krishnamurti: (J1900, 360.0 - 337.636111),  // IAU 1976 instead of Newcomb
            .FaganBradley: (2433282.42346, 24.042044444), // IAU 1976 instead of Newcomb
            .aldebaran15Taurus: (1684532.5, -4.440879),  // ~1.85" offset vs Swiss SE_SIDM_ALDEBARAN_15TAU
            .suryaSiddhanta: (1903396.8128654, 1.480839), // JHora SS uses internal formula; this approximates with Swiss SS t0 + calibrated offset
        ]

        if let (t0, ayan_t0) = jhoraUserModes[ayanamsaType] {
            swe_set_sid_mode(Int32(SE_SIDM_USER), t0, ayan_t0)
            return
        }

        // For all other ayanamsas, defer to the base class mapping
        super.setSiderealMode(ayanamsaType)
    }

 /// Anchor star (Swiss Ephemeris name) and its fixed sidereal reference
 /// longitude for a *live star-tracked* ayanamsa, or `nil` for epoch+rate /
 /// formula modes.
 ///
 /// Ayanamsas fall into two families (verified against Swiss Ephemeris
 /// `swe_get_ayanamsa_ex` and the `ayanamsa[]` reference table — see
 /// `JHora_PIPELINE_VALIDATION.md`):
 ///
 /// * **Star-tracked** (returned here): the value is recomputed each epoch
 /// from the actual star position minus a fixed reference, so it "wobbles".
 /// These are the `TRUE_*` modes — True Lahiri/Chitra (Spica), True Revati,
 /// True Pushya, True Mula — taken as the star's geometric ecliptic longitude.
 /// * **Epoch + precession-rate** (`nil` → base class): a stored reference
 /// ayanamsa at `t0` carried forward by a precession model. Traditional
 /// Lahiri, Raman, Krishnamurti, Yukteshwar, Ushashashi, Fagan/Bradley,
 /// Aryabhata, and the Surya-Siddhanta variants all live here.
 ///
 /// Note on JHora's "Lahiri": `.lahiri` remains Traditional Lahiri and is not
 /// routed to `.jagannatha`. The JHora-specific Jagannatha calculation is
 /// exposed only through `.jagannatha`.
    private static func starAnchor(for type: AyanamshaType) -> (star: String, reference: Double)? {
        switch type {
        case .trueChitrapaksha, .trueLahiri: return ("Spica", 180.0) // Chitra
        case .TrueRevati:                    return (",zePsc", 359.8333333333) // Revati 29Pi50
        case .TruePushya, .pushyaPaksha:     return (",deCnc", 106.0)          // Pushya 16Cn00
        case .TrueMula:                      return (",laSco", 240.0)          // Mula (14.8″ Lagna-only catalog diff vs JHora)
        case .rohiniPaksha:                  return ("Aldebaran", 46.6666666667) // 16°40' Taurus = middle of Rohini
        case .galacticCenterZeroSagittarius: return (",SgrA*", 239.998793)     // SgrA* at 0° Sag (adjusted -4.3″ vs 240°)
        case .customStar:                    return nil // handled by customStarAyanamsa below
        default:                             return nil
        }
    }

 /// Returns the scalar ayanamsa for `moment` the way JHora computes it.
 ///
 /// This scalar drives the **earth-anchored Lagna and houses** (and display).
 ///
 /// * **Jagannatha** is measured on the invariable plane, not the ecliptic —
 /// see `jagannathaDisplayAyanamsa`. Grahas use a different per-body
 /// projection (`position(for:at:)`); only the Lagna/houses use this scalar.
 /// * **True-star modes** (True Lahiri/Chitra, Revati, Pushya, Mula) take the
 /// star's *geometric* ecliptic longitude on the **mean** ecliptic, minus a
 /// fixed reference — matching JHora's `TruePositions=1` + nutation-free
 /// ayanamsa handling. For the Gandhi instant this reproduces JHora's
 /// `22-01-26.49` to < 0.1″.
 /// * **Other modes** fall back to the base Swiss Ephemeris ayanamsa — use the
 /// base `SwissEphemeris` class directly for plain Swiss Ephemeris values.
    public override func ayanamsa(at moment: Moment) -> Double {
        if ctx.ayanamshaType == .None { return 0.0 }
        if ctx.ayanamshaType == .jagannatha {
            return JagannathaAyanamsa.jagannathaDisplayAyanamsa(julianDayET: ephemerisTime(at: moment))
        }
        // JHora "Fixed-star based custom ayanamsa": fix a named SE fixed star
        // at a chosen sidereal longitude. The ayanamsa is the difference
        // between the star's tropical longitude and the target sidereal
        // longitude. JHora uses the mean ecliptic of date (geometric position).
        if case .customStar(let starName, let siderealLongitude) = ctx.ayanamshaType {
            return customStarAyanamsa(starName: starName, siderealLongitude: siderealLongitude, at: moment)
        }
        guard let anchor = Self.starAnchor(for: ctx.ayanamshaType) else {
            return super.ayanamsa(at: moment)
        }
        if let value = Self.starAyanamsa(julianDayET: ephemerisTime(at: moment),
                                         star: anchor.star,
                                         reference: anchor.reference) {
            return value
        }
        return super.ayanamsa(at: moment)
    }

    /// Computes a custom fixed-star ayanamsa matching JHora's "Fixed-star
    /// based custom ayanamsa" mode. The ayanamsa is:
    ///   tropical_star_longitude - siderealLongitude
    /// Uses the mean ecliptic of date (no nutation, no aberration, no
    /// gravitational deflection) — a geometric position matching JHora.
    private func customStarAyanamsa(starName: String, siderealLongitude: Double, at moment: Moment) -> Double {
        let pointer = DoublePtr.allocate(capacity: 6)
        // swe_fixstar2_ut writes the resolved star name back into the buffer,
        // so allocate 256 chars (not strdup's exact size) to avoid overflow.
        let starBuf = UnsafeMutablePointer<CChar>.allocate(capacity: 256)
        let serr = Int8Ptr.allocate(capacity: 256)
        defer {
            pointer.deallocate()
            starBuf.deallocate()
            serr.deallocate()
        }
        pointer.initialize(repeating: 0, count: 6)
        starBuf.initialize(from: starName, count: starName.utf8.count)
        starBuf[starName.utf8.count] = 0

        let flags = GetEphemerisFlag(self.ephemerisMode) | SEFLG_SPEED | SEFLG_NONUT | SEFLG_NOABERR | SEFLG_NOGDEFL
        let retval = swe_fixstar2_ut(starBuf, julianDayUT(moment), flags, pointer, serr)
        if retval < 0 {
            _ = String(cString: serr)
            return 0.0
        }

        let tropicalLongitude = pointer[0]
        return tropicalLongitude - siderealLongitude
    }

    /// JHora uses true (apparent) sidereal time which includes nutation,
    /// regardless of whether the ayanamsa uses the mean ecliptic.
    /// `swe_sidtime` gives mean sidereal time; to get true sidereal time we
    /// use the houses API which returns ARMC (`ascmc[2]`) with nutation
    /// included when `SEFLG_NONUT` is not set. ARMC from `swe_houses_ex`
    /// already includes the longitude correction (it is local ARMC), so no
    /// additional local correction is needed.
    public override func siderealTime(at moment: Moment) -> Double {
        let jDay = julianDayUT(moment)
        let p = moment.place
        var cusps = [Double](repeating: 0, count: 37)
        var ascmc = [Double](repeating: 0, count: 10)
        _ = swe_houses_ex(jDay, Int32(SEFLG_SWIEPH), p.latitude.value, p.longitude.value,
                          79, // 'O' = Porphyrius (any house system works for ARMC)
                          &cusps, &ascmc)
        // ascmc[2] = local ARMC in degrees (true, includes nutation)
        return ascmc[2] / 15.0 // convert degrees to hours
    }

 /// Geometric ecliptic ayanamsa for a fixed-star anchor: the star's mean
 /// ecliptic longitude (`SEFLG_NONUT`, no nutation) computed as a true
 /// geometric position (`SEFLG_TRUEPOS`, no light-time/aberration — JHora's
 /// `TruePositions=1`) minus `reference`. Returns `nil` if the star cannot be
 /// resolved.
 ///
 /// This is the JHora True Lahiri/Chitrapaksha model. It differs from Swiss
 /// `SE_SIDM_TRUE_CITRA` only in suppressing annual aberration (~20″ near the
 /// ecliptic), which is what closes the residual against JHora.
    static func starAyanamsa(julianDayET jdET: Double,
                             star: String,
                             reference: Double,
                             nonut: Bool = true) -> Double? {
        var buffer = [Double](repeating: 0.0, count: 6)
        var serr = [CChar](repeating: 0, count: 256)

        // swe_fixstar2 writes the full resolved star name back into the
        // buffer (e.g. ",SgrA*" → "Gal. Center,SgrA*"), so we need a
        // 256-char buffer, not just strdup's exact-size allocation.
        let starPointer = UnsafeMutablePointer<CChar>.allocate(capacity: 256)
        defer { starPointer.deallocate() }
        starPointer.initialize(from: star, count: star.utf8.count)
        starPointer[star.utf8.count] = 0

        // JHora uses true geometric positions (SEFLG_TRUEPOS, no aberration)
        // for the star-anchor ayanamsa, matching its TruePositions=1 setting.
        // For grahas, NONUT is added (mean ecliptic). For houses/Lagna, nutation
        // is included (true ecliptic) — matching how swe_houses_ex computes the
        // ascendant on the true equinox of date.
        var flags = Int32(SEFLG_TRUEPOS)
        if nonut { flags |= Int32(SEFLG_NONUT) }
        let status = swe_fixstar2(starPointer, jdET, flags, &buffer, &serr)
        guard status >= 0 else { return nil }

        var ayanamsa = buffer[0] - reference
        if ayanamsa < 0 { ayanamsa += 360.0 }
        return ayanamsa
    }
}