public protocol Ephemeris: Sendable {
 /// How wall-clock `Moment`s are converted to Julian Days. Defaults to the
 /// civil-time convention used by JHora
    var julianDayMode: JulianDayMode { get set }

    func position(for planet: EphemerisBodyId, at date: Moment) -> Position
    func declination(for planet: EphemerisBodyId, at date: Moment) -> Double
    func houses(at date: Moment) -> [NumberedPosition]
    func ascendant(at date: Moment) -> Position
    func ayanamsa(at moment: Moment) -> Double
    func siderealTime(at moment: Moment) -> Double
    func julianDayUT(_ at: Moment) -> Double
    func julianDayLocal(_ at: Moment) -> Double
    func weekday(forJulianDay jd: Double) -> Weekday
    func momentFromJulianDay(_ jd: Double, at place: Place) -> Moment
    func getDayTimings(at moment: Moment) -> DayTimings
    func getLocalMeanTimeOffset(at moment: Moment) -> Double
    func getLocalSolarEclipseDataData(at moment: Moment) -> LocalSolarEclipseData
    func getGlobalSolarEclipseDataData(at moment: Moment) -> GlobalSolarEclipseData
    func getLocalLunarEclipseDataData(at moment: Moment) -> LocalLunarEclipseData
    func getGlobalLunarEclipseDataData(at moment: Moment) -> GlobalLunarEclipseData
}

public extension GrahaId {
    func toEphemerisBody() -> EphemerisBodyId
    {
        switch self
        {
            case .sun : return EphemerisBodyId.sun
            case .moon : return EphemerisBodyId.moon
            case .mars : return EphemerisBodyId.mars
            case .mercury : return EphemerisBodyId.mercury
            case .jupiter : return EphemerisBodyId.jupiter
            case .venus : return EphemerisBodyId.venus
            case .saturn : return EphemerisBodyId.saturn
            case .rahu : return EphemerisBodyId.rahu
            case .kethu : return EphemerisBodyId.kethu

            case .uranus : return EphemerisBodyId.uranus
            case .neptune : return EphemerisBodyId.neptune
            case .pluto : return EphemerisBodyId.pluto
            default: return .unknown
        };
    }
}