import Foundation
import CSwissEphemeris

 public class SwissEphemeris: Ephemeris, @unchecked Sendable
 {
    typealias NakshatraLocation = (degrees: Int, nakshatra: Int, minutes: Int, seconds: Int)
    typealias HouseLocation = (degrees: Int, house: Int, minutes: Int, seconds: Int)
    typealias DoublePtr = UnsafeMutablePointer<Double>
    typealias IntPtr = UnsafeMutablePointer<Int32>
    typealias Int8Ptr = UnsafeMutablePointer<Int8>
    typealias CharPtr = UnsafeMutablePointer<CChar>

    public var ephemerisMode = EphemerisMode.SwissEphemeris;

 /// How wall-clock `Moment`s are converted to Julian Days. Defaults to the
 /// civil-time convention used by JHora 
    public var julianDayMode = JulianDayMode.civilTime;

 // private enum AyanamshaType: Int, CaseIterable {
 // case FaganBradley = 0, Lahiri, Deluce, Raman, Ushashashi, Krishnamurti, DjwhalKhul, Yukteshwar, JnBhasin, BabylKugler1, BabylKugler2, BabylKugler3, BabylHuber, BabylEtpsc, Aldebaran15Tau, Hipparchos, Sassanian, Galcent0Sag, J2000, J1900, B1950, Suryasiddhanta, SuryasiddhantaMeansun, Aryabhata, AryabhataMsun, SsRevati, SsCitra, TrueCitra, TrueRevati, TruePushya, GalcentRgbrand, GalequIau1958, GalequTrue, GalequMula, GalalignMardyks, TrueMula, GalcentMulaWilhelm, Aryabhata522, BabylBritton, TrueSheoran, GalcentCochrane, GalequFiorenza, ValensMoon
 // }
    var ctx: EphemerisOptions

    public func position(for planet: EphemerisBodyId, at date: Moment) -> Position {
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
        var SwephFlag = getCommonSwephFlags(ctx.ayanamshaType, ctx.observerPosition);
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

    public func declination(for planet: EphemerisBodyId, at date: Moment) -> Double {
        let pointer = DoublePtr.allocate(capacity: 6)
        let error = Int8Ptr.allocate(capacity: 256)

        defer {
            pointer.deinitialize(count: 6)
            pointer.deallocate()
            error.deallocate()
        }
        pointer.initialize(repeating: 0, count: 6)

        initialiseFor(date)
        var flags = getCommonSwephFlags(.None, ctx.observerPosition)
        flags |= getPlanetSpecificSwephFlags()
        flags |= SEFLG_EQUATORIAL

        let jdUT = julianDayUT(date)
 // SEFLG_EQUATORIAL changes Swiss output from ecliptic
 // [longitude, latitude] to equatorial [right ascension, declination, distance, ...].
        let retval = swe_calc_ut(jdUT, GetFlagsForBody(planet), flags, pointer, error)
        if retval < 0 {
            _ = String(cString: error)
            return 0
        }

        return planet == .kethu ? -pointer[1] : pointer[1]
    }

 //call this function after calling swe_calc_ut() or swe_calc()
    private func isEphemerisDataLoaded() -> Bool {
        let d1 = DoublePtr.allocate(capacity: 600)
        let d2 = DoublePtr.allocate(capacity: 600)
        let e1: IntPtr = IntPtr.allocate(capacity: 256)
        swe_get_current_file_data(0, d1, d2, e1)

        if(d1[0] > 0 && d2[0] > 0) {
            return true
        } else {
            return false
        }
    }
    
    

    public func position(for fixedstar: FixedStar.Name, at date: Moment) -> Position {
        let pointer = DoublePtr.allocate(capacity: 6)
        var charPointer = CharPtr.allocate(capacity: 1)
        let error: Int8Ptr = Int8Ptr.allocate(capacity: 256)

        defer {
            pointer.deinitialize(count: 6)
			pointer.deallocate()
            charPointer.deinitialize(count: fixedstar.rawValue.count)
            charPointer.deallocate()
            error.deallocate()
			}
		
        let value = fixedstar.rawValue
        charPointer.initialize(from: value, count: value.count)
        charPointer = strdup(value)

 // Honour the configured sidereal mode / observer position so a fixed
 // star is reported on the same frame as the planets (rather than a bare
 // tropical position). swe_set_sid_mode/swe_set_topo are applied first.
        initialiseFor(date)
        let starFlags = getCommonSwephFlags(ctx.ayanamshaType, ctx.observerPosition)

        var retval: Int32 = 0
 // `julianDay(date)` is a UT1 Julian Day, so use the UT entry point
 // `swe_fixstar2_ut`; the bare `swe_fixstar2` expects ET (TT) and would
 // be off by Delta-T (~tens of seconds) for the same wall-clock instant.
        retval = swe_fixstar2_ut(charPointer, julianDayUT(date), starFlags, pointer, error)
        
        if retval < 0 {
            _ = String(cString: error)
            return Position()
 //throw EphemerisError.runtimeError(message)
        }

        var pos = Position()
        pos.longitude = Degree(pointer[0])
		pos.latitude = pointer[1]
		pos.distance = pointer[2]
		pos.speedLongitude = pointer[3]
		pos.speedLatitude = pointer[4]
		pos.speedDistance = pointer[5]
		return pos
    }

    public func phase(for planet: EphemerisBodyId, at date: Moment) -> GrahaPhase? {
        let response = DoublePtr.allocate(capacity: 20)
        let error = Int8Ptr.allocate(capacity: 256)
        defer {
            response.deallocate()
            error.deallocate()
        }

 // Topocentric output requires the observer location to be registered
 // first (swephprg.htm §8: call swe_set_topo before any SEFLG_TOPOCTR
 // calculation). Derive the observer flag from context instead of
 // hardcoding topocentric so the registered location is always consistent.
        initialiseFor(date)
        let phenoFlags = getCommonSwephFlags(AyanamshaType.None, ctx.observerPosition)

        var retval: Int32 = 0
        retval = swe_pheno_ut(julianDayUT(date), Int32(planet.rawValue), phenoFlags, response, error)
        if retval < 0 {
            _ = String(cString: error)
            return nil
 //throw EphemerisError.runtimeError(message)
        }

        return GrahaPhase(angle: response[0], illunation: response[1], 
                    elongation: response[2], diameter: response[3], 
                    magnitude: response[4])

    }

    let cuspNames: [String] = [
            "", "I", "II", "III", "IV", "V", "VI", "VII", "VIII",
            "IX", "X", "XI", "XII", "XII", "XIV", "XV", "XVI", "XVII", "XVIII", "XIX",
            "XX", "XXI", "XXII", "XXII", "XXIV", "XXV", "XXVI", "XXVII", "XXVIII", "XXIX",
            "XXX", "XXXI", "XXXII", "XXXII", "XXXIV", "XXXV", "XXXVI", "XXXVII", "XXXVIII", "XXXIX"
            ]
    let asmcNames: [String] = ["Ascendant", "MC", "ARMC", "Vertex", "Equatorial ascendant",
            "Co-ascendant (Walter Koch)", "Co-ascendant (Michael Munkasey)", "Polar ascendant (M. Munkasey)" ]

 
    public func houses(at date: Moment) -> [NumberedPosition] {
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
        let _SwephFlagForHouses = getCommonSwephFlags(ctx.ayanamshaType, ctx.observerPosition);
          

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

        if hsys == .sripathi {
            applySripathiCusps(cusps)
        }

        for i in totalHouseCount {
            let longi = cusps[i]
            var house = NumberedPosition(i, longitude: longi)
            house.abbr = cuspNames[i]

            houses.append(house)
        }

        return houses
    }

    public func houses(at date: Moment, startingAt firstCusp: Degree) -> [NumberedPosition] {
        initialiseFor(date)
        guard let eps = obliquity(at: date) else { return [] }

        let ayanamsa = ayanamsa(at: date)
        let targetAscendant = firstCusp.add(ayanamsa)
        guard let armc = armc(forAscendant: targetAscendant, at: date, eps: eps) else { return [] }

        return houses(at: date, armc: armc, eps: eps, ayanamsa: ayanamsa)
    }

    public func ascendant(at date: Moment) -> Position {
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
        let _SwephFlagForHouses = getCommonSwephFlags(ctx.ayanamshaType, ctx.observerPosition);
          

        retval = swe_houses_ex(julianDayUT(date), _SwephFlagForHouses, 
                p.latitude.value, p.longitude.value, 
                Int32(HouseSystemToChar(hsys).asciiValue!), cusps, ascmc)
        
        if retval < 0 {
            return Position()
 //throw EphemerisError.runtimeError("swe_houses_ex returned error for unknown reasons")
        }
        
        let longi = ascmc[0]
        return Position(longitude: longi)
}
    
    public func ayanamsa(at moment: Moment) -> Double
    {
        if (ctx.ayanamshaType == .None) { return 0.0;}

        initialiseFor(moment);

 // `swe_get_ayanamsa` is deprecated since Swiss Ephemeris 2.02 in favour
 // of `swe_get_ayanamsa_ex` (swephprg.htm §8), which takes an explicit
 // ephemeris flag and error buffer. `SEFLG_NONUT` reproduces the mean
 // (nutation-free) ayanamsha the deprecated function returned — also what
 // JHora / JHora report — so the value is unchanged.
        let daya = DoublePtr.allocate(capacity: 1)
        let serr = Int8Ptr.allocate(capacity: 256)
        defer { daya.deallocate(); serr.deallocate() }

        let iflag = GetEphemerisFlag(self.ephemerisMode) | SEFLG_NONUT
        _ = swe_get_ayanamsa_ex(ephemerisTime(at: moment), iflag, daya, serr)
        return daya.pointee
    }

	/// Creates a `Lunation`.
	/// - Parameter date: The exact date for the lunation time.
	public func lunation(at: Moment) -> Lunation {
 /// The pointer that holds all values.
        let pointerPresent = DoublePtr.allocate(capacity: 20)
 /// The pointer holds the percentage for the previous hour. This is used to know if the cycle is waxing or waning.
        let pointerFuture = DoublePtr.allocate(capacity: 20)

		defer {
			pointerPresent.deallocate()
			pointerFuture.deallocate()
		}

		// Route through the configured Julian Day mode (civil-time default) so the
		// lunation shares the same time base as the rest of the pipeline.
		swe_pheno_ut(julianDayUT(at),
					 EphemerisBodyId.moon.rawValue,
					 SEFLG_SPEED,
					 pointerPresent,
					 nil)
        let previousHour = at.removeSeconds(60 * 60)
		swe_pheno_ut(julianDayUT(previousHour),
					 EphemerisBodyId.moon.rawValue,
					 SEFLG_SPEED,
					 pointerFuture,
					 nil)


        var lunation = Lunation()
		lunation.percentage = pointerPresent[1]
		lunation.isWaxing = lunation.percentage > pointerFuture[1]
        return lunation
	}

    public func julianDayUT(_ at: Moment) -> Double {
        return julianDay(at).ut
    }

    public func julianDayLocal(_ at: Moment) -> Double {
        localJulianDay(at)
    }

 /// Converts a wall-clock `Moment` into a UT1 Julian Day and the matching
 /// ET (TT) Julian Day, using the configured `julianDayMode`. Both are
 /// returned from one conversion so callers stay mutually consistent:
 /// `swe_calc_ut`/`swe_houses_ex` consume the UT1 value, while ayanamsha and
 /// other TT-based calls consume the ET value.
    func julianDay(_ at: Moment) -> (ut: Double, et: Double) {
        switch julianDayMode {
        case .civilTime: return civilTimeJulianDays(at)
        case .coordinatedUniversalTime: return utcJulianDays(at)
        }
    }

 /// JHora / JHora civil-time conversion: build the Julian Day at local
 /// wall-clock time and subtract the timezone offset, treating the result as
 /// UT1 directly (no leap-second correction). ET is recovered via Delta-T.
    private func civilTimeJulianDays(_ at: Moment) -> (ut: Double, et: Double) {
        let timezoneHours = Double(at.place.timezone.secondsFromGMT(for: at.date)) / 3600.0
        let jdLocal = localJulianDay(at)
        let ut = jdLocal - timezoneHours / 24.0

        let serr = Int8Ptr.allocate(capacity: 256)
        defer { serr.deallocate() }
        let deltaT = swe_deltat_ex(ut, GetEphemerisFlag(self.ephemerisMode), serr)
        return (ut: ut, et: ut + deltaT)
    }

    private func localJulianDay(_ at: Moment) -> Double {
        let localHours = Double(at.hour) + Double(at.minute) / 60.0 + Double(at.second) / 3_600.0
        return swe_julday(Int32(at.year), Int32(at.month), Int32(at.day), localHours, GetCalendarFlag(at.calendarType))
    }

 /// Official Swiss Ephemeris conversion (swephprg.htm §9.2 / §18.3.5–18.3.6):
 /// `swe_utc_time_zone` reduces local wall-clock time to UTC, then
 /// `swe_utc_to_jd` returns the leap-second-correct UT1 and ET (TT).
    private func utcJulianDays(_ at: Moment) -> (ut: Double, et: Double) {
        let timezoneHours = Double(at.place.timezone.secondsFromGMT(for: at.date)) / 3600.0

        let yearOut = IntPtr.allocate(capacity: 1)
        let monthOut = IntPtr.allocate(capacity: 1)
        let dayOut = IntPtr.allocate(capacity: 1)
        let hourOut = IntPtr.allocate(capacity: 1)
        let minuteOut = IntPtr.allocate(capacity: 1)
        let secondOut = DoublePtr.allocate(capacity: 1)
        let dret = DoublePtr.allocate(capacity: 2)
        let serr = Int8Ptr.allocate(capacity: 256)
        defer {
            yearOut.deallocate(); monthOut.deallocate(); dayOut.deallocate()
            hourOut.deallocate(); minuteOut.deallocate(); secondOut.deallocate()
            dret.deallocate(); serr.deallocate()
        }

        swe_utc_time_zone(
            Int32(at.year), Int32(at.month), Int32(at.day),
            Int32(at.hour), Int32(at.minute), Double(at.second),
            timezoneHours,
            yearOut, monthOut, dayOut, hourOut, minuteOut, secondOut)

        _ = swe_utc_to_jd(
            yearOut.pointee, monthOut.pointee, dayOut.pointee,
            hourOut.pointee, minuteOut.pointee, secondOut.pointee,
            GetCalendarFlag(at.calendarType), dret, serr)

        return (ut: dret[1], et: dret[0])
	}


    public func julianDay(_  date: Date, at p: Place, _ calendarType: DateCalendar = .Gregorian) -> Double {
        let utc = date.toUniversalTime(at: p);
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        let components = calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: utc)
        let year = components.year!;
        let month = components.month!;
        let day = components.day!;
        let hour = components.hour!;
        let minute = components.minute ?? 0;
        let second = components.second ?? 0;

        let hours = Double(hour) + Double(minute) / 60.0 + Double(second) / 3600.0
        return swe_julday(Int32(year), Int32(month), Int32(day), hours, GetCalendarFlag(calendarType));
    }

    public func julianDayUtcMidnight(_ at: Moment) -> Double {
        return julianDay(at.date, at: at.place, at.calendarType);
    }

    public func julianDayUtcMidnight(_ date: Date,  at p: Place, _ calendarType: DateCalendar = .Gregorian) -> Double {
        let midNight = Date.from(date, hour: 0)!
        return julianDay(midNight, at: p, calendarType)
    }


    public func ephemerisTime(at: Moment) -> Double
    {
 // ET (TT) from the official UTC→JD conversion, consistent with the UT1
 // value returned by `julianDay(_:)`.
        return julianDay(at).et
    }

    public func siderealTime(at moment: Moment) -> Double  {
        let jDay = julianDayUT(moment)
        let p = moment.place
        let siderealUtc = swe_sidtime(jDay);
        let localCorrection = (p.longitude.value / 15.0); //to get local from utc
        return siderealUtc + localCorrection;
    }

    public func momentFromJulianDay(_ jd: Double, at place: Place) -> Moment {
        MomentFromJulianDay(jd: jd, place)
    }

    func MomentFromJulianDay(jd: Double, _ p: Place) -> Moment
    {
        let year = IntPtr.allocate(capacity: 1)
        let month = IntPtr.allocate(capacity: 1)
        let day = IntPtr.allocate(capacity: 1)
        let dhour = DoublePtr.allocate(capacity: 1)

        var isHourTruncated = false;
        
        swe_revjul(jd, SE_GREG_CAL, year, month, day, dhour);
        var hour: Double = dhour[0]

        hour = UtcHourToLocal (hour, &isHourTruncated, p);
        let hms = HMSInfo(hour);
            
        var moment = Moment(Int(year[0]), Int(month[0]), Int(day[0]), hms, p);

        if (isHourTruncated) // so, the day must be advanced to next day
        {
            moment = moment.addDays(1);
        }
            
        return moment;
    }

    public func UtcHourToLocal(_ utcHour: Double, _ isHourTruncated: inout Bool, _ p: Place) -> Double
    {
 //TODO chk if this is reqd for converting to local time
        let utcHourModified = utcHour + p.timezone.toDouble();
        let dhour = FixNumber.withinRange_ExcludeUpper(utcHourModified, lower: 0, upper: 24);

        if (dhour != utcHourModified) { isHourTruncated = true; }
            
        return dhour;
    }

    public func GetWeekDay(JulianDay jd: Double) -> Weekday
    {
        let wk = swe_day_of_week(jd);

        switch (wk)
        {
            case 0: return .Monday;
            case 1: return .Tuesday;
            case 2: return .Wednesday;
            case 3: return .Thursday;
            case 4: return .Friday;
            case 5: return .Saturday;
            case 6: return .Sunday;
            default: return .Sunday;
        }
    }

    public func weekday(forJulianDay jd: Double) -> Weekday {
        GetWeekDay(JulianDay: jd)
    }

    func JulianDayForSunrise(_ m:Moment) -> Double
    {
        var jd = julianDayUtcMidnight(m);
 //From https://www.astro.com/swisseph/swephprg.htm#_Toc19111199
 // convert geographic longitude to time (day fraction) and subtract it from tjd
 // this method should be good for all geographic latitudes except near in
 // polar regions
        let dt: Double = m.place.longitude.value / 360.0;
        jd = jd - dt;

        return jd;
    }

    public func getDayTimings(at moment: Moment) -> DayTimings
    {
        initialiseFor(moment)
            
        var t = DayTimings();

        let baseUT = JulianDayForSunrise(moment);// + (1.0 / (24.0 * 60.0 * 60.0)); //add one second to the baseUT so that when sunrise is calculated for the exact sunrise datetime, the present sunrise is got instead of the prev day sunrise

        var sunrise_ut = 0.0, sunset_ut = 0.0;
        var next_sunrise_ut = 0.0, next_sunset_ut = 0.0;
        var next_sunrise = 0.0, next_sunset = 0.0;
        var next_sunrise_isHourTruncated = false, next_sunset_isHourTruncated = false;
        var sunrise = 0.0, sunset = 0.0;
        var sunrise_isHourTruncated = false, sunset_isHourTruncated = false;
            
        self.populateSunriseAndset(baseUT, &sunrise, &sunset, &sunrise_ut, &sunset_ut,
            &sunrise_isHourTruncated, &sunset_isHourTruncated, moment);
        let nextdayUT = sunrise_ut + 1.0;//+ (1.0 / 24.0);
        self.populateSunriseAndset(nextdayUT, &next_sunrise, &next_sunset, &next_sunrise_ut, &next_sunset_ut,
            &next_sunrise_isHourTruncated, &next_sunset_isHourTruncated, moment);
            

 //TODO check
 // For example; Sun rises at 7PM and sets at 3AM (extreme latitudes)
        if (sunset < sunrise) {
            sunset += 24;
        }
            
        t.sunrise_localtime = sunrise;
        t.SunriseMoment = MomentFromJulianDay(jd: sunrise_ut, moment.place);
        t.sunset_localtime = sunset;
        t.SunsetMoment = MomentFromJulianDay(jd: sunset_ut, moment.place);
        t.next_sunrise_localtime = next_sunrise;
        t.NextSunriseMoment = MomentFromJulianDay(jd: next_sunrise_ut, moment.place);
        t.next_sunset_localtime = next_sunset;

        t.TotalSolarDayLength = FixNumber.withinRange_ExcludeUpper(next_sunrise + 24.0 - sunrise, lower: 0, upper: 24);
        t.DayLength = FixNumber.withinRange_ExcludeUpper(sunset - sunrise, lower: 0, upper: 24);
        t.NightLength = t.TotalSolarDayLength - t.DayLength;

        return t;
    }

    public func getLocalMeanTimeOffset(at moment: Moment) -> Double
    {
        let pointer = DoublePtr.allocate(capacity: 1)
        let error = Int8Ptr.allocate(capacity: 256)
        defer {
            pointer.deallocate()
            error.deallocate()
        }

        initialiseFor(moment)
            
 // determine offset from ephemeris time

        _ = julianDayUT(moment)
            
 //double tjd_et = tjd + swe_deltat(tjd);
        let tjd_et = ephemerisTime(at: moment);
        _ = swe_time_equ(tjd_et, pointer, error);

        let lmt_offset: Double = pointer[0];
        return lmt_offset;
    }
        
    private func populateSunriseAndset(_ ut: Double, _ sr: inout Double, _ ss: inout Double, _ sr_ut: inout Double, _ ss_ut: inout Double, 
        _ sr_isHourTruncated: inout Bool, _ ss_isHourTruncated: inout Bool, _ moment: Moment )
    {
        let geopos = DoublePtr.allocate(capacity: 3)
        let tret = DoublePtr.allocate(capacity: 6)
 //double[] tret = new Double[6] { 0, 0, 0, 0, 0, 0 };
        let serr = Int8Ptr.allocate(capacity: 256)
        let dummychar = CharPtr.allocate(capacity: 1)

        defer {
            geopos.deallocate()
            dummychar.deallocate()
            tret.deallocate()
            serr.deallocate()
        }
        let year = IntPtr.allocate(capacity: 1)
        let month = IntPtr.allocate(capacity: 1)
        let day = IntPtr.allocate(capacity: 1)
        let hour = DoublePtr.allocate(capacity: 1)


        let p = moment.place;
        var srflag = getCommonSwephFlags(AyanamshaType.None, ctx.observerPosition);
        var rsmi: Int32 = 0; // getPlanetSpecificSwephFlags();
        rsmi |= SE_BIT_FORCE_SLOW_METHOD;
 //rsmi |= SE_BIT_FIXED_DISC_SIZE;

 //TODO fix this as per options
        srflag |= SEFLG_NOABERR; //aberration
        srflag |= SEFLG_NONUT; //nutation
        srflag |= SEFLG_NOGDEFL; //gravitational deflection
        srflag |= SE_BIT_NO_REFRACTION; //refraction

        switch (ctx.SunrisePositionType)
        {
            case SunrisePositionTypeEnum.Lmt:
                let lmt_offset = getLocalMeanTimeOffset(at: moment);
                sr = 6.0 + lmt_offset * 24.0;
                ss = 18.0 + lmt_offset * 24.0;
                return;
                    
            case SunrisePositionTypeEnum.TrueDiscEdge:
                rsmi |= SE_BIT_NO_REFRACTION;
                break;
            case SunrisePositionTypeEnum.TrueDiscCenter:
                rsmi |= SE_BIT_NO_REFRACTION | SE_BIT_DISC_CENTER;
                break;
            case SunrisePositionTypeEnum.ApparentDiscCenter:
                rsmi |= SE_BIT_DISC_CENTER;
                break;
            case SunrisePositionTypeEnum.ApparentDiscEdge:
                break
 //default:
 // break;
        }

        var placeDetails : [Double] = [p.longitude.value, p.latitude.value, p.altitude ]
        geopos.initialize(from: &placeDetails, count: placeDetails.count)
        dummychar.pointee = "".utf8CString[0]

        swe_rise_trans(ut, SE_SUN, dummychar, srflag , SE_CALC_RISE | rsmi, geopos, 
            p.atmosphericPressure, p.atmosphericTemperature, tret, serr);
        sr_ut = tret[0];
        swe_revjul(sr_ut, 1, year, month, day, hour);
        sr = UtcHourToLocal(hour[0], &sr_isHourTruncated, p);

        swe_rise_trans(ut, SE_SUN, dummychar, srflag , SE_CALC_SET | rsmi, geopos,
            p.atmosphericPressure, p.atmosphericTemperature, tret, serr);
        ss_ut = tret[0];
        swe_revjul(ss_ut, 1, year, month, day, hour);
        ss = UtcHourToLocal(hour[0], &ss_isHourTruncated, p);

        sr = FixNumber.withinRange_ExcludeUpper(sr, lower: 0.0, upper: 24.0);
        ss = FixNumber.withinRange_ExcludeUpper(ss, lower: 0.0, upper: 24.0);
            
    }
        
        
    public func getGlobalSolarEclipseDataData(at moment: Moment) -> GlobalSolarEclipseData
    {
        let tret = DoublePtr.allocate(capacity: 10)
        let serr = Int8Ptr.allocate(capacity: 256)
        defer {
            tret.deallocate()
            serr.deallocate()
        }

        initialiseFor(moment)

        let srflag = getCommonSwephFlags(AyanamshaType.None, ctx.observerPosition);
        let eclipse_Type: Int32 = 0; //Any

        var t =  GlobalSolarEclipseData();

        let baseUT = julianDayUT(moment);// + (1.0 / (24.0 * 60.0 * 60.0)); //add one second to the baseUT so that when sunrise is calculated for the exact sunrise datetime, the present sunrise is got instead of the prev day sunrise

        swe_sol_eclipse_when_glob(baseUT, srflag, eclipse_Type, tret, 0, serr);

        t.Solar_Eclipse_Maximum = MomentFromJulianDay(jd: tret[0], moment.place);
        t.Local_Apparent_Time = MomentFromJulianDay(jd: tret[1], moment.place);

        t.Eclipse_Begins = MomentFromJulianDay(jd: tret[2], moment.place);
        t.Eclipse_Ends = MomentFromJulianDay(jd: tret[3], moment.place);
        t.Eclipse_Totality_Begins = MomentFromJulianDay(jd: tret[4], moment.place);
        t.Eclipse_Totality_Ends = MomentFromJulianDay(jd: tret[5], moment.place);
        t.Eclipse_Centerline_Begins = MomentFromJulianDay(jd: tret[6], moment.place);
        t.Eclipse_Centerline_Ends = MomentFromJulianDay(jd: tret[7], moment.place);


        return t;
    }

    public func getLocalSolarEclipseDataData(at moment: Moment) -> LocalSolarEclipseData
    {
        let tret = DoublePtr.allocate(capacity: 10)
        let attr = DoublePtr.allocate(capacity: 20)
        let serr = Int8Ptr.allocate(capacity: 256)
        let geopos = DoublePtr.allocate(capacity: 3)

        defer {
            geopos.deallocate()
            tret.deallocate()
            attr.deallocate()
            serr.deallocate()
        }

        initialiseFor(moment)    
        let p = moment.place;

        var placeDetails : [Double] = [p.longitude.value, p.latitude.value, p.altitude ]
        geopos.initialize(from: &placeDetails, count: placeDetails.count)


        let srflag = getCommonSwephFlags(AyanamshaType.None, ctx.observerPosition);

        var t =  LocalSolarEclipseData();

        let baseUT = julianDayUT(moment);// + (1.0 / (24.0 * 60.0 * 60.0)); //add one second to the baseUT so that when sunrise is calculated for the exact sunrise datetime, the present sunrise is got instead of the prev day sunrise

        swe_sol_eclipse_when_loc(baseUT, srflag, geopos, tret, attr, 0, serr);

        t.Solar_Eclipse_Maximum = MomentFromJulianDay(jd: tret[0], p);

        t.Eclipse_1st_Contact = MomentFromJulianDay(jd: tret[1], p);
        t.Eclipse_2nd_Contact = MomentFromJulianDay(jd: tret[2], p);
        t.Eclipse_3rd_Contact = MomentFromJulianDay(jd: tret[3], p);
        t.Eclipse_4th_Contact = MomentFromJulianDay(jd: tret[4], p);

        t.fraction_of_solar_disc_covered_by_moon = attr[2];

        return t;
    }

    public func getGlobalLunarEclipseDataData(at moment: Moment) -> GlobalLunarEclipseData
    {
        let tret = DoublePtr.allocate(capacity: 10)
        let serr = Int8Ptr.allocate(capacity: 256)
        defer {
            tret.deallocate()
            serr.deallocate()
        }

        initialiseFor(moment)
            
        let eclipse_Type:Int32 = 0; //Any

        let srflag = getCommonSwephFlags(AyanamshaType.None, ctx.observerPosition);

        var t =  GlobalLunarEclipseData();

        let baseUT = julianDayUT(moment);// + (1.0 / (24.0 * 60.0 * 60.0)); //add one second to the baseUT so that when sunrise is calculated for the exact sunrise datetime, the present sunrise is got instead of the prev day sunrise

        swe_lun_eclipse_when(baseUT, srflag, eclipse_Type, tret, 0, serr);

        t.Lunar_Eclipse_Maximum = MomentFromJulianDay(jd: tret[0], moment.place);

        t.Partial_Phase_Begins = MomentFromJulianDay(jd: tret[2], moment.place);
        t.Partial_Phase_Ends = MomentFromJulianDay(jd: tret[3], moment.place);
        t.Eclipse_Totality_Begins = MomentFromJulianDay(jd: tret[4], moment.place);
        t.Eclipse_Totality_Ends = MomentFromJulianDay(jd: tret[5], moment.place);
        t.Penumbral_Phase_Begins = MomentFromJulianDay(jd: tret[6], moment.place);
        t.Penumbral_Phase_Ends = MomentFromJulianDay(jd: tret[7], moment.place);

        return t;
    }

    public func getLocalLunarEclipseDataData(at moment: Moment) -> LocalLunarEclipseData
    {
        let tret = DoublePtr.allocate(capacity: 10)
        let attr = DoublePtr.allocate(capacity: 20)
        let serr = Int8Ptr.allocate(capacity: 256)
        let geopos = DoublePtr.allocate(capacity: 3)

        defer {
            geopos.deallocate()
            tret.deallocate()
            attr.deallocate()
            serr.deallocate()
        }

        initialiseFor(moment)            
        let p = moment.place;

        var placeDetails : [Double] = [p.longitude.value, p.latitude.value, p.altitude ]
        geopos.initialize(from: &placeDetails, count: placeDetails.count)

        let srflag = getCommonSwephFlags(AyanamshaType.None, ctx.observerPosition);

        var t = LocalLunarEclipseData();

        let baseUT = julianDayUT(moment);// + (1.0 / (24.0 * 60.0 * 60.0)); //add one second to the baseUT so that when sunrise is calculated for the exact sunrise datetime, the present sunrise is got instead of the prev day sunrise

        swe_lun_eclipse_when_loc(baseUT, srflag, geopos, tret, attr, 0, serr);

        t.Lunar_Eclipse_Maximum = MomentFromJulianDay(jd: tret[0], moment.place);

        t.Partial_Phase_Begins = MomentFromJulianDay(jd: tret[2], moment.place);
        t.Partial_Phase_Ends = MomentFromJulianDay(jd: tret[3], moment.place);
        t.Eclipse_Totality_Begins = MomentFromJulianDay(jd: tret[4], moment.place);
        t.Eclipse_Totality_Ends = MomentFromJulianDay(jd: tret[5], moment.place);
        t.Penumbral_Phase_Begins = MomentFromJulianDay(jd: tret[6], moment.place);
        t.Penumbral_Phase_Ends = MomentFromJulianDay(jd: tret[7], moment.place);

        return t;
    }

    func houseLocation(longitude:Double) -> HouseLocation {
        let degrees = IntPtr.allocate(capacity: 1)
        let minutes = IntPtr.allocate(capacity: 1)
        let seconds = IntPtr.allocate(capacity: 1)
        let sign = IntPtr.allocate(capacity: 1)
        defer {
            degrees.deallocate()
            minutes.deallocate()
            seconds.deallocate()
            sign.deallocate()
        }
        swe_split_deg(longitude, SE_SPLIT_DEG_ROUND_SEC | SE_SPLIT_DEG_ZODIACAL, degrees, minutes, seconds, nil, sign)
        return (Int(degrees.pointee), Int(sign.pointee), Int(minutes.pointee), Int(seconds.pointee))
    }
    
    func nakshatraLocation(longitude:Double) -> NakshatraLocation {
        let degrees = IntPtr.allocate(capacity: 1)
        let minutes = IntPtr.allocate(capacity: 1)
        let seconds = IntPtr.allocate(capacity: 1)
        let sign = IntPtr.allocate(capacity: 1)
        defer {
            degrees.deallocate()
            minutes.deallocate()
            seconds.deallocate()
            sign.deallocate()
        }
        swe_split_deg(longitude, SE_SPLIT_DEG_ROUND_SEC | SE_SPLIT_DEG_NAKSHATRA, degrees, minutes, seconds, nil, sign)
        return (Int(degrees.pointee), Int(sign.pointee), Int(minutes.pointee), Int(seconds.pointee))
    }

    func GetCalendarFlag(_ calendar: DateCalendar ) -> Int32
    {
        return calendar == .Gregorian ? SE_GREG_CAL : SE_JUL_CAL;
    }

    func getCommonSwephFlags(_ ayanamsaType: AyanamshaType , _ obPos: ObserverPosition ) -> Int32
    {
        var SweFlag:Int32 = SEFLG_SPEED;
            
 // observer Position
        switch (obPos)
        {
            case .topocentric:
                SweFlag |= SEFLG_TOPOCTR; break;
            case .heliocentric:
                SweFlag |= SEFLG_HELCTR; break;               
            case .geocentric:
                break
 //default:
 // break;
        }

        if (ayanamsaType != AyanamshaType.None) {
            SweFlag |= SEFLG_SIDEREAL;
        }

 // Ephemeris mode
        SweFlag |= GetEphemerisFlag(self.ephemerisMode);

        return SweFlag;
    }

 // set the swiss ephemeris flag and parameters
    func getPlanetSpecificSwephFlags() -> Int32
    {
        var SweFlag:Int32 = 0;

        if (ctx.planetPositionType == PlanetPositionType.apparent)
        {
            if (!ctx.IncludeRefraction_WhileCalculatingBody) {
                SweFlag |= SE_BIT_NO_REFRACTION;
            }

            if (!ctx.IncludeAnnualAberration_WhileCalculatingBody) {
                SweFlag |= SEFLG_NOABERR; //annual aberration
            }
        }

        if (!ctx.IncludeNutation_WhileCalculatingBody) {
            SweFlag |= SEFLG_NONUT; //nutation
        }

        if (!ctx.IncludeGravitationalDeflection_WhileCalculatingBody) {
            SweFlag |= SEFLG_NOGDEFL; //gravitational deflection
        }

 //calculate true planet positions
        if (ctx.planetPositionType == PlanetPositionType.True)
        {
            SweFlag |= SEFLG_TRUEPOS;
        }

        return SweFlag;
    }

    func GetFlagsForBody(_ b: EphemerisBodyId) -> Int32
    {
        switch (b)
        {
            case EphemerisBodyId.sun: return SE_SUN;
            case EphemerisBodyId.moon: return SE_MOON;
            case EphemerisBodyId.mars: return SE_MARS;
            case EphemerisBodyId.mercury: return SE_MERCURY;
            case EphemerisBodyId.jupiter: return SE_JUPITER;
            case EphemerisBodyId.venus: return SE_VENUS;
            case EphemerisBodyId.saturn: return SE_SATURN;
            case EphemerisBodyId.rahu:
                return ctx.lunarNodesPositionType == LunarNodesPositionType.True ? SE_TRUE_NODE : SE_MEAN_NODE;
            case EphemerisBodyId.kethu:
                return ctx.lunarNodesPositionType == LunarNodesPositionType.True ? SE_TRUE_NODE : SE_MEAN_NODE;
            case EphemerisBodyId.uranus: return SE_URANUS;
            case EphemerisBodyId.neptune: return SE_NEPTUNE;
            case EphemerisBodyId.pluto: return SE_PLUTO;

            case EphemerisBodyId.LilithDarkMoon: return SE_MEAN_APOG;
            case EphemerisBodyId.TrueDarkMoon: return SE_OSCU_APOG;
            case EphemerisBodyId.WhiteMoon: return SE_WHITE_MOON;
            case EphemerisBodyId.TransPluto: return SE_ISIS;
            default:
                break;
        }
                
        return 0;
    }

    func GetEphemerisFlag(_ eph: EphemerisMode ) -> Int32
    {
        switch (eph)
        {
            case .Moshier:
                return SEFLG_MOSEPH; 
            case .JPL:
                return SEFLG_JPLEPH; 
            case .SwissEphemeris:
                return SEFLG_SWIEPH; 
 //default:
 // return SEFLG_MOSEPH; 
        }
    }

    func initialiseFor(_ date: Moment) {
        setLocation(date.place);
        setSiderealMode(ctx.ayanamshaType)
    }

    func setLocation(_ p: Place)
    {
        if (ctx.observerPosition == ObserverPosition.topocentric)
        {
            swe_set_topo(p.longitude.value, p.latitude.value, p.altitude);
        }
    }

    func setSiderealMode(_ ayanamsaType: AyanamshaType)
    {
 //sidereal zodiac
        if (ayanamsaType != .None)
        {
            var sidmode: Int32 = -1;
            switch (ayanamsaType)
            {
                case .lahiri:
                    sidmode = SE_SIDM_LAHIRI;
                    break;
                case .krishnamurti:
                    sidmode = SE_SIDM_KRISHNAMURTI;
                    break;
                case .krishnamurti_new:
                    sidmode = SE_SIDM_KRISHNAMURTI_VP291;
                    break; 
                case .deluce:
                    sidmode = SE_SIDM_DELUCE;
                    break;
                case .devadatta:
                    // No Swiss predefined mode; JHora-compatible override
                    // lives in JagannathaHora_Compatible_SwissEphemeris.
                    break;
                case .suryaSiddhanta:
                    sidmode = SE_SIDM_SURYASIDDHANTA;
                    break;
                case .suryaSiddhantaMeansun:
                    sidmode = SE_SIDM_SURYASIDDHANTA_MSUN;
                    break;
                case .SsRevati:
                    sidmode = SE_SIDM_SS_REVATI;
                    break;
                case .SsCitra:
                    sidmode = SE_SIDM_SS_CITRA;
                    break;
                case .chitrapaksha:
                    sidmode = SE_SIDM_SS_CITRA;
                    break;
                case .trueChitrapaksha, .trueLahiri:
                    sidmode = SE_SIDM_TRUE_CITRA;
                    break;
                case .pushyaPaksha:
                    sidmode = SE_SIDM_TRUE_PUSHYA;
                    break;
                case .Raman:
                    sidmode = SE_SIDM_RAMAN;
                    break;
                case .Ushashashi:
                    sidmode = SE_SIDM_USHASHASHI;
                    break;
                case .Yukteshwar:
                    sidmode = SE_SIDM_YUKTESHWAR;
                    break;
                case .FaganBradley:
                    sidmode = SE_SIDM_FAGAN_BRADLEY;
                    break;
                case .Aryabhata:
                    sidmode = SE_SIDM_ARYABHATA;
                    break;
                case .AryabhataMsun:
                    sidmode = SE_SIDM_ARYABHATA_MSUN;
                    break;
                case .Aryabhata522:
                    sidmode = SE_SIDM_ARYABHATA_522;
                    break;
                case .TrueRevati:
                    sidmode = SE_SIDM_TRUE_REVATI;
                    break;
                case .TruePushya:
                    sidmode = SE_SIDM_TRUE_PUSHYA;
                    break;
                case .TrueMula:
                    sidmode = SE_SIDM_TRUE_MULA;
                    break;
                case .djwhalKhul:
                    sidmode = SE_SIDM_DJWHAL_KHUL;
                    break;
                case .jnBhasin:
                    sidmode = SE_SIDM_JN_BHASIN;
                    break;
                case .babylonianKugler1:
                    sidmode = SE_SIDM_BABYL_KUGLER1;
                    break;
                case .babylonianKugler2:
                    sidmode = SE_SIDM_BABYL_KUGLER2;
                    break;
                case .babylonianKugler3:
                    sidmode = SE_SIDM_BABYL_KUGLER3;
                    break;
                case .babylonianHuber:
                    sidmode = SE_SIDM_BABYL_HUBER;
                    break;
                case .babylonianEtaPiscium:
                    sidmode = SE_SIDM_BABYL_ETPSC;
                    break;
                case .aldebaran15Taurus:
                    sidmode = SE_SIDM_ALDEBARAN_15TAU;
                    break;
                case .hipparchos:
                    sidmode = SE_SIDM_HIPPARCHOS;
                    break;
                case .sassanian:
                    sidmode = SE_SIDM_SASSANIAN;
                    break;
                case .galacticCenterZeroSagittarius:
                    sidmode = SE_SIDM_GALCENT_0SAG;
                    break;
                case .j2000:
                    sidmode = SE_SIDM_J2000;
                    break;
                case .j1900:
                    sidmode = SE_SIDM_J1900;
                    break;
                case .b1950:
                    sidmode = SE_SIDM_B1950;
                    break;
                case .galacticCenterGilBrand:
                    sidmode = SE_SIDM_GALCENT_RGILBRAND;
                    break;
                case .galacticEquatorIAU1958:
                    sidmode = SE_SIDM_GALEQU_IAU1958;
                    break;
                case .galacticEquator:
                    sidmode = SE_SIDM_GALEQU_TRUE;
                    break;
                case .galacticEquatorMula:
                    sidmode = SE_SIDM_GALEQU_MULA;
                    break;
                case .galacticAlignmentMardyks:
                    sidmode = SE_SIDM_GALALIGN_MARDYKS;
                    break;
                case .galacticCenterMulaWilhelm:
                    sidmode = SE_SIDM_GALCENT_MULA_WILHELM;
                    break;
                case .babylonianBritton:
                    sidmode = SE_SIDM_BABYL_BRITTON;
                    break;
                case .trueSheoran:
                    sidmode = SE_SIDM_TRUE_SHEORAN;
                    break;
                case .galacticCenterCochrane:
                    sidmode = SE_SIDM_GALCENT_COCHRANE;
                    break;
                case .galacticEquatorFiorenza:
                    sidmode = SE_SIDM_GALEQU_FIORENZA;
                    break;
                case .ValensMoon:
                    sidmode = SE_SIDM_VALENS_MOON;
                    break;
                case .lahiri1940:
                    sidmode = SE_SIDM_LAHIRI_1940;
                    break;
                case .lahiriVP285:
                    sidmode = SE_SIDM_LAHIRI_VP285;
                    break;
                case .lahiriICRC:
                    sidmode = SE_SIDM_LAHIRI_ICRC;
                    break;
                // Custom ayanamshas computed directly (star anchors, plane
                // projections) — no Swiss Ephemeris sidereal-mode mapping.
                // Leaving sidmode = -1 skips the swe_set_sid_mode call below.
                case .jagannatha, .rohiniPaksha, .None:
                    break
                case .customStar:
                    break
            }

 // Custom ayanamshas (e.g. `.jagannatha`) are computed directly and
 // have no Swiss Ephemeris sidereal-mode mapping; skip rather than
 // pushing an invalid -1 mode into the library's global state.
            if (sidmode >= 0) {
                swe_set_sid_mode(sidmode, 0, 0);
            }
        }
    }

    func HouseSystemToChar(_ hs: HouseSystem ) -> Character
    {
        switch (hs)
        {
            case HouseSystem.koch: return "K";
            case HouseSystem.porphyrius: return "O";
            case HouseSystem.sripathi: return "P";
            case HouseSystem.regiomontanus: return "R";
            case HouseSystem.campanus: return "C";
            case HouseSystem.equal: return "E";
            case HouseSystem.vehlowEqual: return "V";
            case HouseSystem.wholeSign: return "W";
            case HouseSystem.meridianSystem: return "X";
            case HouseSystem.horizon: return "H";
            case HouseSystem.polichPage: return "T";
            case HouseSystem.alcabitus: return "B";
            case HouseSystem.morinus: return "M";
            case HouseSystem.krusinskiPisa: return "U";
            case HouseSystem.gauquelinSector: return "G";
            case HouseSystem.APC: return "Y";
            case HouseSystem.placidus: return "P";
 //default: return "P";
        }
    }

    private func applySripathiCusps(_ cusps: DoublePtr) {
        let anchors = [1, 4, 7, 10, 13]
        for anchorIndex in 1..<anchors.count {
            let currentAnchor = anchors[anchorIndex] == 13 ? 1 : anchors[anchorIndex]
            let previousAnchor = anchors[anchorIndex - 1]
            let start = cusps[previousAnchor]
            var end = cusps[currentAnchor]
            if end < start {
                end += 360
            }
            let increment = abs(end - start) / 3.0
            cusps[wrappedHouse(previousAnchor + 1)] = normalizedLongitude(start + increment)
            cusps[wrappedHouse(currentAnchor - 1)] = normalizedLongitude(end - increment)
        }
    }

    private func wrappedHouse(_ house: Int) -> Int {
        let wrapped = (house - 1) % 12
        return wrapped >= 0 ? wrapped + 1 : wrapped + 13
    }

    private func normalizedLongitude(_ longitude: Double) -> Double {
        var value = longitude.truncatingRemainder(dividingBy: 360)
        if value < 0 { value += 360 }
        return value
    }

    private func obliquity(at date: Moment) -> Double? {
        let values = DoublePtr.allocate(capacity: 6)
        let error = Int8Ptr.allocate(capacity: 256)
        defer {
            values.deallocate()
            error.deallocate()
        }

        let jdUT = julianDayUT(date)
        // `swe_calc` expects ephemeris time for `SE_ECL_NUT`; convert UT to ET
        // using Swiss Ephemeris delta-T before asking for true obliquity/nutation.
        let jdET = jdUT + swe_deltat_ex(jdUT, Int32(-1), error)
        let retval = swe_calc(jdET, SE_ECL_NUT, Int32(0), values, error)
        guard retval >= 0 else { return nil }
        // For `SE_ECL_NUT`, Swiss Ephemeris returns obliquity in `values[0]`.
        // `swe_houses_armc` needs this value together with ARMC.
        return values[0]
    }

    private func armc(forAscendant ascendant: Degree, at date: Moment, eps: Double) -> Double? {
        let houseSystem = Int32(HouseSystemToChar(ctx.houseSystem).asciiValue!)
        let latitude = date.place.latitude.value

        // Swiss Ephemeris cannot calculate houses directly from a desired cusp 1.
        // It can calculate houses from ARMC, so this score measures how close an
        // ARMC candidate gets us to the requested ascendant/cusp 1.
        func matchScore(for armc: Double) -> Double? {
            guard let candidate = tropicalAscendant(forARMC: armc, latitude: latitude, eps: eps, houseSystem: houseSystem) else {
                return nil
            }

        // Use circular angular distance: 359.9° and 0.1° are only 0.2° apart.
        // Lower score is a better match; 0 means exact.
            return abs(signedAngularDistance(from: candidate, to: ascendant))
        }

        var bestARMC = 0.0
        var bestMatch = Double.greatestFiniteMagnitude
        var armc = 0.0

        // First pass: scan the full 0°...360° ARMC circle in 1° steps. This gives
        // a reliable coarse starting point for the local refinement below.
        while armc < 360.0 {
            if let candidateMatch = matchScore(for: armc), candidateMatch < bestMatch {
                bestARMC = armc
                bestMatch = candidateMatch
            }
            armc += 1.0
        }

        guard bestMatch.isFinite else { return nil }

        var step = 0.5

        // Second pass: hill-climb around the best coarse ARMC. If either side is
        // better, move there; otherwise halve the step. Stop once the ascendant is
        // effectively exact for degree arithmetic.
        while step > 1e-9 && bestMatch > 1e-9 {
            var improved = false
            for candidate in [bestARMC - step, bestARMC + step] {
                let normalizedCandidate = normalizedLongitude(candidate)
                if let candidateMatch = matchScore(for: normalizedCandidate), candidateMatch < bestMatch {
                    bestARMC = normalizedCandidate
                    bestMatch = candidateMatch
                    improved = true
                }
            }
            if !improved {
                step /= 2.0
            }
        }

        return bestARMC
    }

    private func tropicalAscendant(forARMC armc: Double, latitude: Double, eps: Double, houseSystem: Int32) -> Degree? {
        let cusps = DoublePtr.allocate(capacity: 37)
        let ascmc = DoublePtr.allocate(capacity: 10)
        defer {
            cusps.deallocate()
            ascmc.deallocate()
        }

        // `swe_houses_armc` fills `ascmc[0]` with the ascendant produced by this
        // ARMC. During the search we only need that one value, not the cusp array.
        let retval = swe_houses_armc(armc, latitude, eps, houseSystem, cusps, ascmc)
        guard retval >= 0 else { return nil }
        return Degree(ascmc[0])
    }

    private func houses(at date: Moment, armc: Double, eps: Double, ayanamsa: Double) -> [NumberedPosition] {
        let cusps = DoublePtr.allocate(capacity: 37)
        let ascmc = DoublePtr.allocate(capacity: 10)
        defer {
            cusps.deallocate()
            ascmc.deallocate()
        }

        let houseSystem = Int32(HouseSystemToChar(ctx.houseSystem).asciiValue!)
        // Once ARMC is solved, ask Swiss Ephemeris for the full house cusp set
        // generated from that ARMC. This preserves the selected house system's real
        // geometry instead of faking cusps with 30° offsets.
        let retval = swe_houses_armc(armc, date.place.latitude.value, eps, houseSystem, cusps, ascmc)
        guard retval >= 0 else { return [] }

        var totalHouseCount: CountableClosedRange = 1...13
        if ctx.houseSystem == .gauquelinSector {
            totalHouseCount = 1...37
        }

        if ctx.houseSystem == .sripathi {
            applySripathiCusps(cusps)
        }

        // `swe_houses_armc` returns tropical cusps. Convert back to this ephemeris's
        // coordinate mode by subtracting ayanamsa when needed; for tropical ephemeris
        // `ayanamsa` is 0.
        return totalHouseCount.map { houseNumber in
            var house = NumberedPosition(houseNumber, longitude: normalizedLongitude(cusps[houseNumber] - ayanamsa))
            house.abbr = cuspNames[houseNumber]
            return house
        }
    }

    private func signedAngularDistance(from actual: Degree, to target: Degree) -> Double {
        // Return the shortest signed distance on a 360° circle. This avoids treating
        // points across the Aries boundary as far apart.
        var distance = target.value - actual.value
        if distance > 180.0 { distance -= 360.0 }
        if distance < -180.0 { distance += 360.0 }
        return distance
    }

    public init(config userConfig: EphemerisOptions?)
    {
        self.ctx = userConfig ?? EphemerisOptions()
    }

    
 }

 public enum EphemerisError: Error {
    case runtimeError(String)
}