public enum PlanetPositionType
{
    case True,apparent 
}

public enum LunarNodesPositionType
{
    case True, mean
}

public enum ObserverPosition: Sendable
{
    case geocentric,
    topocentric,
    heliocentric
}
    
public enum EphemerisMode
{
    case SwissEphemeris,
    Moshier,
    JPL
}

/// Strategy for turning a wall-clock birth `Moment` into a Julian Day.
///
/// Both strategies produce the same instant to within one second; they differ
/// only in how they treat the UTC↔UT1 distinction (i.e. leap seconds).
public enum JulianDayMode: Sendable
{
 /// Civil-time convention used by JHora / JHora (and most Vedic astrology
 /// software). The local wall-clock time is reduced to Universal Time by a
 /// plain timezone subtraction and used directly as UT1, ignoring the
 /// leap-second offset between UTC and UT1:
 ///
 /// jd_ut = swe_julday(y, m, d, h + m/60 + s/3600) − timezone_hours / 24
 ///
 /// This is the project default so that results reproduce JHora / JHora
 /// exactly (which is the accuracy authority for the golden tests).
    case civilTime

 /// Official Swiss Ephemeris convention (swephprg.htm §9.2 / §18.3.5–18.3.6).
 /// The wall-clock time is treated as UTC and converted with
 /// `swe_utc_time_zone` followed by `swe_utc_to_jd`, which accounts for leap
 /// seconds and yields a leap-second-correct UT1 and ET (TT). Astrodienst
 /// describes this as "more correct" for wall-clock input; it diverges from
 /// `.civilTime` by below one second (sub-arcsecond for slow bodies, up to a
 /// few arcseconds for the fast-moving ascendant).
    case coordinatedUniversalTime
}
    
public enum DateCalendar: Int, Sendable
{
    case Julian = 0,
    Gregorian = 1
}
    
public enum SunrisePositionTypeEnum : Int
{
    case TrueDiscCenter, //"Sun's center rises"
    TrueDiscEdge, //"Sun's edge rises"
    ApparentDiscCenter, //"Sun's center appears to rise"
    ApparentDiscEdge, //"Sun's edge apprears to rise"
    Lmt //"6am Local Mean Time"
}

public enum Weekday : Int
{
    case Monday = 0,
    Tuesday = 1,
    Wednesday = 2,
    Thursday = 3,
    Friday = 4,
    Saturday = 5,
    Sunday = 6
        
}