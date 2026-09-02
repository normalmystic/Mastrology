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
        SwephFlag |= getPlanetSpecificSwephFlags();
            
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
            if let projected = jagannathaGrahaLongitude(swePlanetId: swePlanetId, at: date) {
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
 //GauquelinSector house system has 37 values, others has 13 values
 //let cusps = DoublePtr.allocate(capacity: 13)
        let cusps = DoublePtr.allocate(capacity: 37)
        let ascmc = DoublePtr.allocate(capacity: 10)
        defer {
            cusps.deallocate()
            ascmc.deallocate()
        }
        var retval: Int32 = 0

        initialiseFor(date)
        let p = date.place;
        let hsys = ctx.houseSystem;
        // JHora includes nutation for houses/ascendant even when the ayanamsa
        // is on the mean ecliptic. The ascendant is computed on the true equinox
        // of date, then the ayanamsa is subtracted. Do NOT add SEFLG_NONUT here.
        let _SwephFlagForHouses = getCommonSwephFlags(AyanamshaType.None, ctx.observerPosition);


        retval = swe_houses_ex(julianDayUT(date), _SwephFlagForHouses,
                p.latitude.value, p.longitude.value,
                Int32(HouseSystemToChar(hsys).asciiValue!), cusps, ascmc)

        if retval < 0 {
            return []
 //throw EphemerisError.runtimeError("swe_houses_ex returned error for unknown reasons")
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
        var totalHouseCount: CountableClosedRange = 1...13
        if (ctx.houseSystem) == .gauquelinSector {
            totalHouseCount = 1...37
        }

        for i in totalHouseCount {
            var longi = cusps[i]

            if (ctx.ayanamshaType != .None) {
 //TODO blindly subtracting longi double value can cause it to go over 360 deg
                let aya = ayanamsa(at: date);
                longi -= aya; //subtract ayanamsa to get sidereal position
            }

            var house = NumberedPosition(i, longitude: longi)
            house.abbr = cuspNames[i - 1]

            houses.append(house)
        }

        return houses
    }

    public override func ascendant(at date: Moment) -> Position {
 //GauquelinSector house system has 37 values, others has 13 values
 //let cusps = DoublePtr.allocate(capacity: 13)
        let cusps = DoublePtr.allocate(capacity: 37)
        let ascmc = DoublePtr.allocate(capacity: 10)
        defer {
            cusps.deallocate()
            ascmc.deallocate()
        }
        var retval: Int32 = 0

        initialiseFor(date)
        let p = date.place;
        let hsys = ctx.houseSystem;
        // JHora includes nutation for houses/ascendant even when the ayanamsa
        // is on the mean ecliptic. Do NOT add SEFLG_NONUT here.
        let _SwephFlagForHouses = getCommonSwephFlags(AyanamshaType.None, ctx.observerPosition);


        retval = swe_houses_ex(julianDayUT(date), _SwephFlagForHouses,
                p.latitude.value, p.longitude.value,
                Int32(HouseSystemToChar(hsys).asciiValue!), cusps, ascmc)

        if retval < 0 {
            return Position()
 //throw EphemerisError.runtimeError("swe_houses_ex returned error for unknown reasons")
        }
        
        var longi = ascmc[0]

        if (ctx.ayanamshaType != .None) {
 //TODO blindly subtracting longi double value can cause it to go over 360 deg
            let aya = ayanamsa(at: date);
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
        case .TrueMula:                      return (",laSco", 240.0)          // Mula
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
            return Self.jagannathaDisplayAyanamsa(julianDayET: ephemerisTime(at: moment))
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
                             reference: Double) -> Double? {
        var buffer = [Double](repeating: 0.0, count: 6)
        var serr = [CChar](repeating: 0, count: 256)

        let starPointer = strdup(star)
        defer { free(starPointer) }

        let flags = SEFLG_NONUT | SEFLG_TRUEPOS
        let status = swe_fixstar2(starPointer, jdET, flags, &buffer, &serr)
        guard status >= 0 else { return nil }

        var ayanamsa = buffer[0] - reference
        if ayanamsa < 0 { ayanamsa += 360.0 }
        return ayanamsa
    }

 // MARK: - Vishnu-nabhi (invariable-plane) graha projection

 // The "Vishnu-nabhi" plane is the solar-system invariable plane onto which
 // JHora projects grahas for the Jagannatha ayanamsa (P.V.R. Narasimha Rao).
 // Its orientation is a defined physical constant, not a runtime quantity, so
 // we mirror Swiss Ephemeris's own definition — the ephemeris JHora is built
 // on — keeping a single source of truth. These match the `#define`s in
 // `CSwissEphemeris/sweph/src/sweph.h` (internal header, not part of the public
 // `swephexp.h` API, hence mirrored here rather than imported):
    //
 // #define SSY_PLANE_NODE_E2000 (107.582569 * DEGTORAD) // node on J2000 ecliptic
 // #define SSY_PLANE_INCL (1.578701 * DEGTORAD) // inclination
    //
 // The node cancels in the Spica anchoring (`projected − 180`), so only the
 // inclination affects results; either value reproduces live JHora identically
 // (Gandhi 0.60″, Raman 0.22″ worst-case, both limited by the Moon).

 /// Inclination of the invariable plane to the J2000 ecliptic, in degrees
 /// (Swiss Ephemeris `SSY_PLANE_INCL`).
    private static let invariablePlaneInclination = 1.578701
 /// Ascending-node longitude of the invariable plane on the J2000 ecliptic, in
 /// degrees (Swiss Ephemeris `SSY_PLANE_NODE_E2000`).
    private static let invariablePlaneNode = 107.582569

 /// Projects a **J2000-ecliptic** Cartesian point (x, y, z) onto the invariable
 /// plane and returns its longitude there, normalised to [0, 360). The plane
 /// constants are fixed in the J2000 frame, so the projection is epoch-stable —
 /// validated against live JHora across charts decades apart to < 1″.
    private static func projectToInvariablePlane(x: Double, y: Double, z: Double) -> Double {
        let inclinationRad = invariablePlaneInclination * .pi / 180.0
        let nodeRad = invariablePlaneNode * .pi / 180.0

 // Align the frame to the ascending-node axis.
        let cosNode = cos(nodeRad), sinNode = sin(nodeRad)
        let xPrime = (x * cosNode) + (y * sinNode)
        let yPrime = (-x * sinNode) + (y * cosNode)

 // Tilt across the plane's inclination.
        let cosI = cos(inclinationRad), sinI = sin(inclinationRad)
        let xFinal = xPrime
        let yFinal = (yPrime * cosI) + (z * sinI)

 // Back to an angular longitude, restoring the node origin.
        var planeLongitude = atan2(yFinal, xFinal) * 180.0 / .pi
        planeLongitude += invariablePlaneNode

        var angle = planeLongitude.truncatingRemainder(dividingBy: 360.0)
        if angle < 0 { angle += 360.0 }
        return angle
    }

 /// Flags for a graha's geometric J2000 position used by the projection:
 /// `SEFLG_J2000` (fixed reference frame so the plane constants stay valid),
 /// `SEFLG_TRUEPOS` (true geometric position, JHora's `TruePositions=1`), and
 /// `SEFLG_XYZ` (Cartesian, required to project off the ecliptic).
    private static let grahaProjectionFlags = SEFLG_XYZ | SEFLG_J2000 | SEFLG_TRUEPOS

 /// Jagannatha sidereal longitude of a graha: its J2000 geometric position
 /// projected onto the invariable plane, minus the plane ayanamsa. Returns
 /// `nil` if the body cannot be resolved (caller then falls back).
 ///
 /// This is JHora's per-graha Vishnu-nabhi projection. It is applied **only**
 /// to grahas — the Lagna and houses are earth-anchored and keep the scalar
 /// `ayanamsa(at:)`. Matches live JHora (Gandhi/Raman, `UserSelectedAyanamsa=1`)
 /// to < 1″ for every graha.
    private func jagannathaGrahaLongitude(swePlanetId: Int32, at date: Moment) -> Double? {
        var buffer = [Double](repeating: 0.0, count: 6)
        var serr = [CChar](repeating: 0, count: 256)

        let status = swe_calc_ut(julianDayUT(date), swePlanetId, Self.grahaProjectionFlags, &buffer, &serr)
        guard status >= 0 else { return nil }

        let projected = Self.projectToInvariablePlane(x: buffer[0], y: buffer[1], z: buffer[2])
        let ayanamsa = Self.jagannathaPlaneAyanamsa(julianDayET: ephemerisTime(at: date))

        var longitude = (projected - ayanamsa).truncatingRemainder(dividingBy: 360.0)
        if longitude < 0 { longitude += 360.0 }
        return longitude
    }

 /// Jagannatha plane ayanamsa: Spica's J2000 geometric position projected onto
 /// the invariable plane, anchored so Chitra sits at 180°. This is the offset
 /// removed from each projected graha; it is an internal reference in the J2000
 /// frame and is **not** the value JHora shows as "Ayanamsa" (that scalar — used
 /// for the Lagna/houses — is handled separately by `ayanamsa(at:)`).
    static func jagannathaPlaneAyanamsa(julianDayET jdET: Double) -> Double {
        var buffer = [Double](repeating: 0.0, count: 6)
        var serr = [CChar](repeating: 0, count: 256)

        let starPointer = strdup("Spica")
        defer { free(starPointer) }

        let status = swe_fixstar2(starPointer, jdET, grahaProjectionFlags, &buffer, &serr)
        guard status >= 0 else { return 0.0 }

        var ayanamsa = projectToInvariablePlane(x: buffer[0], y: buffer[1], z: buffer[2]) - 180.0
        if ayanamsa < 0 { ayanamsa += 360.0 }
        return ayanamsa
    }

 /// JHora's **displayed** Jagannatha ayanamsa — the scalar used for the
 /// earth-anchored Lagna and houses (grahas use the per-body projection above).
 ///
 /// Unlike a star-based ayanamsa, this is measured **on the invariable plane**,
 /// consistently with the graha projection: it is the plane-longitude gap
 /// between the projected sidereal zero (Chitra anchored at 180°, i.e. the plane
 /// ayanamsa) and the projected **equinox of date**. This is why JHora's
 /// Jagannatha value sits ~50″ above True Chitra — the extra offset is purely
 /// the difference between measuring the equinox on the plane versus on the
 /// ecliptic, not any physical correction (aberration/refraction/deflection
 /// play no part). The equinox precession step intentionally routes through
 /// Swiss Ephemeris's internal machinery instead of duplicating precession
 /// coefficients in Swift.
 ///
    static func jagannathaDisplayAyanamsa(julianDayET jdET: Double) -> Double {
        let planeAyanamsa = jagannathaPlaneAyanamsa(julianDayET: jdET)
 // The equinox of date is the x-axis of the ecliptic-of-date frame.
        let equinoxJ2000 = precessEclipticOfDateToJ2000((1.0, 0.0, 0.0), julianDayET: jdET)
        let projectedEquinox = projectToInvariablePlane(x: equinoxJ2000.0, y: equinoxJ2000.1, z: equinoxJ2000.2)

        var ayanamsa = (planeAyanamsa - projectedEquinox).truncatingRemainder(dividingBy: 360.0)
        if ayanamsa < 0 { ayanamsa += 360.0 }
        return ayanamsa
    }

 /// Precesses an **ecliptic-of-date** unit vector back to the **J2000 ecliptic**
 /// frame using Swiss Ephemeris's internal precession/obliquity model.
    private static func precessEclipticOfDateToJ2000(_ v: (Double, Double, Double),
                                                     julianDayET jdET: Double) -> (Double, Double, Double) {
        var input = [v.0, v.1, v.2]
        var output = [Double](repeating: 0.0, count: 3)
        swe_mastrology_precess_ecl_date_to_j2000(jdET, &input, &output)
        return (output[0], output[1], output[2])
    }
}