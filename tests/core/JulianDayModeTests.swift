// Exercises both Julian Day construction strategies exposed by `JulianDayMode`.
//
// `.civilTime` is the JHora / JHora convention (the project default and the
// accuracy authority for the golden pipeline). `.coordinatedUniversalTime` is
// the official Swiss Ephemeris convention (swephprg.htm §9.2 / §18.3.5–18.3.6)
// that is leap-second aware. These tests pin down each formula and bound the
// difference between them.

import Testing
@testable import Mastrology
import CSwissEphemeris

@Suite("Julian Day — civil-time vs UTC modes")
struct JulianDayModeTests {

    private static let place = Place("Chennai", longitude: 80.2785, latitude: 13.0878)

    private func ephemeris(_ mode: JulianDayMode) -> SwissEphemeris {
        let eph = SwissEphemeris(config: nil)
        eph.julianDayMode = mode
        return eph
    }

    @Test("Civil-time is the default mode")
    func civilIsDefault() {
        #expect(SwissEphemeris(config: nil).julianDayMode == .civilTime)
    }

    @Test("Civil-time mode reproduces the JHora formula exactly")
    func civilMatchesJHoraFormula() {
        let moment = Moment(1996, 12, 7, 10, 34, 0, Self.place)
        let timezoneHours = 5.5
        let localHours = 10.0 + 34.0 / 60.0 + 0.0 / 3600.0
        let expected = swe_julday(1996, 12, 7, localHours, SE_GREG_CAL) - timezoneHours / 24.0
        #expect(abs(ephemeris(.civilTime).julianDayUT(moment) - expected) < 1e-12)
    }

    @Test("UTC mode reproduces swe_utc_time_zone + swe_utc_to_jd exactly")
    func utcMatchesSweUtcToJd() {
        let moment = Moment(1996, 12, 7, 10, 34, 0, Self.place)

        var year: Int32 = 0, month: Int32 = 0, day: Int32 = 0
        var hour: Int32 = 0, minute: Int32 = 0, second = 0.0
        swe_utc_time_zone(1996, 12, 7, 10, 34, 0.0, 5.5,
                          &year, &month, &day, &hour, &minute, &second)

        var dret = [Double](repeating: 0, count: 2)
        var serr = [CChar](repeating: 0, count: 256)
        _ = swe_utc_to_jd(year, month, day, hour, minute, second, SE_GREG_CAL, &dret, &serr)

        #expect(abs(ephemeris(.coordinatedUniversalTime).julianDayUT(moment) - dret[1]) < 1e-12)
    }

    @Test("The two modes agree to within one second", arguments: sampleMoments())
    func modesAgreeWithinOneSecond(_ moment: Moment) {
        let civil = ephemeris(.civilTime).julianDayUT(moment)
        let utc = ephemeris(.coordinatedUniversalTime).julianDayUT(moment)
        let diffSeconds = abs(civil - utc) * 86_400.0
        #expect(diffSeconds < 1.0, "\(moment.year) differs by \(diffSeconds)s, expected < 1s")
    }

    @Test("Pre-1972 dates are identical in both modes")
    func pre1972Identical() {
 // swe_utc_to_jd treats pre-1972 input as UT1, so it matches civil time.
        let moment = Moment(1947, 8, 15, 0, 1, 0, Self.place)
        let civil = ephemeris(.civilTime).julianDayUT(moment)
        let utc = ephemeris(.coordinatedUniversalTime).julianDayUT(moment)
        #expect(abs(civil - utc) < 1e-9)
    }

    @Test("A modern post-1972 date differs only by the sub-second leap offset")
    func modernDiffersSubSecond() {
        let moment = Moment(1996, 12, 7, 10, 34, 0, Self.place)
        let civil = ephemeris(.civilTime).julianDayUT(moment)
        let utc = ephemeris(.coordinatedUniversalTime).julianDayUT(moment)
        let diffSeconds = abs(civil - utc) * 86_400.0
        #expect(diffSeconds > 0.0 && diffSeconds < 1.0)
    }

    private static func sampleMoments() -> [Moment] {
        [
            Moment(1947, 8, 15, 0, 1, 0, place),
            Moment(1970, 1, 1, 0, 0, 30, place),
            Moment(1996, 12, 7, 10, 34, 0, place),
            Moment(2026, 6, 14, 5, 30, 0, place),
            Moment(2042, 12, 21, 6, 7, 8, place),
            Moment(2050, 7, 1, 12, 0, 0, place),
        ]
    }
}
