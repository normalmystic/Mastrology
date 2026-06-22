// A declarative description of how a single fact can be solved analytically by jumping
// to event instants via the transit layer, instead of brute-force scanning. The
// AnalyticStrategy interprets these against the unified TransitCoordinator / scrubbers.

public enum AnalyticPlan: Sendable {
 /// A body reaches a sign cusp (entry/exit boundaries) — PlanetLocationScrubber.
    case planetTouchesSign(GrahaId, ZodiacSign.Name)
 /// A body reaches an explicit sidereal longitude — PlanetLocationScrubber.
    case planetTouchesLongitude(GrahaId, Degree)
 /// A body stations (changes direction) — PlanetMotionScrubber.
    case planetChangesDirection(GrahaId)
 /// A panchang element boundary — PanchangTransitTracker.Movement.
    case panchang(PanchangTransitTracker.Movement)
 /// A solar timeline boundary — SolarTimelineScrubber.
    case solarTimeline(SolarTimelineScrubber.Name)
 /// A specific tithi recurrence — LunarTimelineScrubber (.lunarTithi).
    case lunarTithi(Tithi.Name)
 /// An eclipse — EclipseFinder.
    case eclipse(TransitEclipseType)
}
