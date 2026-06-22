// Validation for Batch 13 (search/transit). Uses synthetic motion models so the
// pure crossing finder, wrap-aware comparators, and the retrograde-aware mover
// can be checked without an ephemeris.

import Foundation
import Testing
@testable import Mastrology

@Suite("Search — crossing finder & wrap-aware comparators")
struct EphemerisSearchTests {

 /// A body moving 1°/day from 0°.
    private func linear(_ ut: Double) -> Degree { Degree(ut) }

    @Test("Crossing converges on the target to within a second")
    func crossing() {
        let ut = EphemerisSearch.crossing(near: 90, target: Degree(100.5), longitude: linear)
        #expect(abs(ut - 100.5) < JulianDayDuration.oneSecond * 2)
        #expect(abs(linear(ut).value - 100.5) < 0.001)
    }

    @Test("approachDay brackets the day before the crossing")
    func approach() {
        let day = EphemerisSearch.approachDay(near: 90, target: Degree(100.5), longitude: linear)
        #expect(day == 100)
    }

    @Test("Wrap-aware comparison treats the 0°/360° seam as continuous")
    func wrapComparison() {
        #expect(Degree(350).isLessThan(Degree(10)))
        #expect(!Degree(10).isLessThan(Degree(350)))
        #expect(Degree(10).isGreaterThan(Degree(350)))
        #expect(Degree(40).isLessThan(Degree(50)))   // ordinary case
        #expect(Degree(0).isBetween(start: Degree(350), end: Degree(10)))
        #expect(!Degree(200).isBetween(start: Degree(350), end: Degree(10)))
    }
}

@Suite("Search — retrograde-aware PlanetMover")
struct PlanetMoverTests {

 /// A body whose speed crosses zero at UT = 10.5 (retrograde before, direct
 /// after). Longitude is unused for station tests.
    private var stationModel: PlanetMover {
        PlanetMover { ut in BodyState(longitude: Degree(0), numericSpeed: ut - 10.5) }
    }

    @Test("stationWithinDay binary-locates the speed sign change")
    func stationWithinDay() {
        let ut = stationModel.stationWithinDay(start: 10, end: 11)
        #expect(abs(ut - 10.5) < 0.001)
    }

    @Test("forwardToStation finds the next station and reports the turn")
    func forwardToStation() {
        var becomesDirect = false
        let ut = stationModel.forwardToStation(from: 0, becomesDirect: &becomesDirect)
        #expect(abs(ut - 10.5) < 0.001)
        #expect(becomesDirect) // started retrograde, turns direct
    }

    @Test("linearSearch on a direct body matches the bare crossing finder")
    func linearSearch() {
        let mover = PlanetMover { ut in BodyState(longitude: Degree(ut), numericSpeed: 1) }
        let ut = mover.linearSearch(from: 90, target: Degree(100.5))
        #expect(abs(ut - 100.5) < JulianDayDuration.oneSecond * 2)
    }

    @Test("refineRetrograde converges on a decreasing longitude crossing")
    func refineRetrograde() {
        let ut = EphemerisSearch.refineRetrograde(start: 0,
                                                  end: 10,
                                                  target: Degree(5),
                                                  longitude: { Degree(10 - $0) })
        #expect(abs(ut - 5) < JulianDayDuration.oneSecond * 2)
    }

    @Test("nonLinearSearch refines a retrograde segment with the retrograde branch")
    func nonLinearRetrogradeSearch() {
        let mover = PlanetMover { ut in
            BodyState(longitude: Degree(10 - ut), numericSpeed: ut - 10.5)
        }
        let ut = mover.nonLinearSearch(from: 0, target: Degree(5))
        #expect(abs(ut - 5) < JulianDayDuration.oneSecond * 2)
    }

    @Test("nonLinearSearch does not require a future station")
    func nonLinearSearchWithoutStation() {
        let direct = PlanetMover { ut in BodyState(longitude: Degree(ut), numericSpeed: 1) }
        let directUT = direct.nonLinearSearch(from: 0, target: Degree(5))
        #expect(abs(directUT - 5) < JulianDayDuration.oneSecond * 2)

        let retrograde = PlanetMover { ut in BodyState(longitude: Degree(10 - ut), numericSpeed: -1) }
        let retrogradeUT = retrograde.nonLinearSearch(from: 0, target: Degree(5))
        #expect(abs(retrogradeUT - 5) < JulianDayDuration.oneSecond * 2)
    }

    @Test("closestTransitDay steps to the day before the transit")
    func closestTransitDay() {
        let mover = PlanetMover { ut in BodyState(longitude: Degree(ut), numericSpeed: 1) }
        #expect(mover.closestTransitDay(near: 0, target: Degree(50.5)) == 50)
    }
}

@Suite("Search — transit locators and timeline scrubber")
struct TransitLocatorTests {

    @Test("directTransit uses the direct-motion approximation before refining")
    func directTransit() {
        let mover = PlanetMover { ut in BodyState(longitude: Degree(ut), numericSpeed: 1) }
        let locator = TransitLocator(mover: mover)
        let result = locator.directTransit(from: 90, target: Degree(100.5), approxDirectSpeed: 360)

        #expect(abs(result.foundUT - 100.5) < JulianDayDuration.oneSecond * 2)
        #expect(abs(result.foundLongitude.value - 100.5) < 0.001)
    }

    @Test("nonlinearTransit delegates to the retrograde-aware mover")
    func nonlinearTransit() {
        let mover = PlanetMover { ut in
            BodyState(longitude: Degree(ut), numericSpeed: 10.5 - ut)
        }
        let locator = TransitLocator(mover: mover)
        let result = locator.nonlinearTransit(from: 0, target: Degree(5))

        #expect(abs(result.foundUT - 5) < JulianDayDuration.oneSecond * 2)
    }

    @Test("dailyTransit searches inside one UT day")
    func dailyTransit() {
        let mover = PlanetMover { ut in BodyState(longitude: Degree(ut * 360), numericSpeed: 360) }
        let locator = TransitLocator(mover: mover)
        let result = locator.dailyTransit(from: 0, target: Degree(90))

        #expect(abs(result.foundUT - 0.25) < JulianDayDuration.oneSecond * 2)
    }

    @Test("PlanetMotionScrubber exposes the station tracker result")
    func motionScrubberStationResult() {
        var scrubber = PlanetMotionScrubber(searchBody: .saturn,
                                            stateAt: { _, ut in
                                                BodyState(longitude: Degree(0), numericSpeed: ut - 10.5)
                                            })
        let result = scrubber.moveNext(from: 0)

        #expect(abs(result.foundUT - 10.5) < 0.001)
        #expect(result.becomesDirect)
    }

}

@Suite("Search — panchang transit boundary trackers")
struct PanchangTransitTrackerTests {

    @Test("tithi tracker finds the next Moon-Sun elongation boundary")
    func nextTithi() {
        let result = PanchangTransitTracker.nextTithi(from: 0) { ut in
            Degree(11 + 2 * ut)
        }

        #expect(abs(result.foundUT - 0.5) < JulianDayDuration.oneSecond * 2)
        #expect(result.value.number == 2)
        #expect(result.targetLongitude.value == 12)
    }

    @Test("TransitMoving panchang tracker selects the requested movement")
    func panchangTransitMoving() throws {
        var tithi = PanchangTransitTracker(movement: .tithi) { ut in
            Degree(11 + 2 * ut)
        }
        let tithiFound = tithi.moveNext(from: 0)
        let tithiResult = try #require(tithiFound)
        guard case .tithi(let tithiBoundary) = tithiResult else {
            Issue.record("Expected tithi boundary result")
            return
        }
        #expect(tithiBoundary.value.number == 2)
        #expect(abs(tithiResult.foundUT - 0.5) < JulianDayDuration.oneSecond * 2)

        var yoga = PanchangTransitTracker(movement: .yoga) { ut in
            Degree(13 + ut)
        }
        let yogaFound = yoga.moveNext(from: 0)
        let yogaResult = try #require(yogaFound)
        guard case .yoga(let yogaBoundary) = yogaResult else {
            Issue.record("Expected yoga boundary result")
            return
        }
        #expect(yogaBoundary.value.number == 2)
        #expect(abs(yogaResult.targetLongitude.value - (360.0 / 27.0)) < 0.001)
    }

    @Test("karana tracker returns nil when no boundary is crossed")
    func nextKaranaNoBoundary() {
        let result = PanchangTransitTracker.nextKarana(from: 0) { ut in
            Degree(1 + ut)
        }

        #expect(result?.foundUT == nil)
    }

    @Test("karana tracker finds the next half-tithi boundary")
    func nextKarana() throws {
        let result = try #require(PanchangTransitTracker.nextKarana(from: 0) { ut in
            Degree(5 + 2 * ut)
        })

        #expect(abs(result.foundUT - 0.5) < JulianDayDuration.oneSecond * 2)
        #expect(result.value.number == 2)
        #expect(result.targetLongitude.value == 6)
    }

    @Test("boundary trackers handle wrap around to zero degrees")
    func nextKaranaWrapBoundary() throws {
        let result = try #require(PanchangTransitTracker.nextKarana(from: 0) { ut in
            Degree(359 + 2 * ut)
        })

        #expect(abs(result.foundUT - 0.5) < JulianDayDuration.oneSecond * 2)
        #expect(result.value.number == 1)
        #expect(result.targetLongitude.value == 0)
    }

    @Test("yoga tracker finds the next Sun+Moon boundary")
    func nextYoga() throws {
        let result = try #require(PanchangTransitTracker.nextYoga(from: 0) { ut in
            Degree(13 + ut)
        })

        #expect(abs(result.foundUT - (1.0 / 3.0)) < JulianDayDuration.oneSecond * 2)
        #expect(result.value.number == 2)
        #expect(abs(result.targetLongitude.value - (360.0 / 27.0)) < 0.001)
    }

    @Test("nakshatra tracker finds the Moon's next star boundary")
    func nextNakshatra() throws {
        let result = try #require(PanchangTransitTracker.nextNakshatra(from: 0) { ut in
            Degree(13 + ut)
        })

        #expect(abs(result.foundUT - (1.0 / 3.0)) < JulianDayDuration.oneSecond * 2)
        #expect(result.value.Number == 2)
        #expect(abs(result.targetLongitude.value - (360.0 / 27.0)) < 0.001)
    }

    @Test("relative longitude helpers match the reference LongitudesForSearch formulas")
    func relativeLongitudeHelpers() {
        let sun: PanchangTransitTracker.LongitudeAt = { Degree(10 + $0) }
        let moon: PanchangTransitTracker.LongitudeAt = { Degree(40 + 2 * $0) }

        #expect(PanchangTransitTracker.tithiLongitude(sunAt: sun, moonAt: moon)(5).value == 35)
        #expect(PanchangTransitTracker.yogaLongitude(sunAt: sun, moonAt: moon)(5).value == 65)
    }
}

@Suite("Search — transit scrubber facades")
struct TransitScrubberFacadeTests {

    private var stateAt: EphemerisSearch.BodyStateAt {
        { body, ut in
            switch body {
            case .lagna:
                return BodyState(longitude: Degree(ut * 360), numericSpeed: 360)
            case .saturn:
                return BodyState(longitude: Degree(ut), numericSpeed: 10.5 - ut)
            default:
                return BodyState(longitude: Degree(ut), numericSpeed: 1)
            }
        }
    }

    private struct MockTransitEphemeris: Ephemeris {
        let place = Place("Test", longitude: 0.0, latitude: 0.0, timezoneAbbr: "UTC")
        var julianDayMode: JulianDayMode = .civilTime

        func position(for planet: EphemerisBodyId, at date: Moment) -> Position {
            switch planet {
            case .sun:
                return Position(longitude: 10 + date.doubleValue, speed: 1)
            case .moon:
                return Position(longitude: 40 + 2 * date.doubleValue, speed: 2)
            case .mercury:
                return Position(longitude: date.doubleValue, speed: 0.5 - date.doubleValue)
            case .kethu:
                return Position(longitude: 280 + date.doubleValue, speed: -0.1)
            default:
                return Position(longitude: date.doubleValue, speed: 1)
            }
        }

        func declination(for planet: EphemerisBodyId, at date: Moment) -> Double {
            0
        }

        func houses(at date: Moment) -> [NumberedPosition] {
            []
        }

        func ascendant(at date: Moment) -> Position {
            Position(longitude: date.doubleValue * 360, speed: 360)
        }

        func ayanamsa(at moment: Moment) -> Double {
            0
        }

        func siderealTime(at moment: Moment) -> Double {
            0
        }

        func julianDayUT(_ at: Moment) -> Double {
            at.doubleValue
        }

        func julianDayLocal(_ at: Moment) -> Double {
            julianDayUT(at)
        }

        func weekday(forJulianDay jd: Double) -> Weekday {
            .Monday
        }

        func momentFromJulianDay(_ jd: Double, at place: Place) -> Moment {
            let totalSeconds = Int(round(jd * 3_600.0))
            return Moment(2024, 1, 1, 0, 0, totalSeconds, place)
        }

        func getDayTimings(at moment: Moment) -> DayTimings {
            var timings = DayTimings()
            timings.SunriseMoment = makeMoment(6)
            timings.SunsetMoment = makeMoment(18)
            timings.NextSunriseMoment = makeMoment(30)
            return timings
        }

        func getLocalMeanTimeOffset(at moment: Moment) -> Double {
            0
        }

        func getLocalSolarEclipseDataData(at moment: Moment) -> LocalSolarEclipseData {
            var data = LocalSolarEclipseData()
            data.Solar_Eclipse_Maximum = makeMoment(8)
            data.Eclipse_1st_Contact = makeMoment(9)
            data.Eclipse_2nd_Contact = makeMoment(10)
            data.Eclipse_3rd_Contact = makeMoment(11)
            data.Eclipse_4th_Contact = makeMoment(12)
            return data
        }

        func getGlobalSolarEclipseDataData(at moment: Moment) -> GlobalSolarEclipseData {
            var data = GlobalSolarEclipseData()
            data.Solar_Eclipse_Maximum = makeMoment(1)
            data.Eclipse_Begins = makeMoment(2)
            data.Eclipse_Ends = makeMoment(3)
            data.Eclipse_Totality_Begins = makeMoment(4)
            data.Eclipse_Totality_Ends = makeMoment(5)
            data.Eclipse_Centerline_Begins = makeMoment(6)
            data.Eclipse_Centerline_Ends = makeMoment(7)
            return data
        }

        func getLocalLunarEclipseDataData(at moment: Moment) -> LocalLunarEclipseData {
            var data = LocalLunarEclipseData()
            data.Lunar_Eclipse_Maximum = makeMoment(20)
            data.Partial_Phase_Begins = makeMoment(21)
            data.Partial_Phase_Ends = makeMoment(22)
            data.Eclipse_Totality_Begins = makeMoment(23)
            data.Eclipse_Totality_Ends = makeMoment(18)
            data.Penumbral_Phase_Begins = makeMoment(19)
            data.Penumbral_Phase_Ends = makeMoment(17)
            return data
        }

        func getGlobalLunarEclipseDataData(at moment: Moment) -> GlobalLunarEclipseData {
            var data = GlobalLunarEclipseData()
            data.Lunar_Eclipse_Maximum = makeMoment(13)
            data.Partial_Phase_Begins = makeMoment(14)
            data.Partial_Phase_Ends = makeMoment(15)
            data.Eclipse_Totality_Begins = makeMoment(16)
            data.Eclipse_Totality_Ends = makeMoment(17)
            data.Penumbral_Phase_Begins = makeMoment(18)
            data.Penumbral_Phase_Ends = makeMoment(19)
            return data
        }

        func makeMoment(_ hour: Int) -> Moment {
            Moment(2024, 1, 1, hour, 0, 0, place)
        }
    }

    private struct MockTransitContext: Context {
        let ephemeris = MockTransitEphemeris()

        var siderealEphemeris: Ephemeris { ephemeris }
        var tropicalEphemeris: Ephemeris { ephemeris }
        var calcOptions: CalculationOptions { CalculationOptions() }
        var display: DisplayContext { DisplayContext() }
        var place: Place { ephemeris.place }
    }

    @Test("EphemerisSearch creates body-specific movers")
    func bodyStateMover() {
        let mover = EphemerisSearch.mover(for: .moon, stateAt: stateAt)
        #expect(mover.state(12).longitude.value == 12)
        #expect(mover.state(12).numericSpeed == 1)
    }

    @Test("Context-backed transit helpers use the shared ephemeris")
    func contextBackedTransitHelpers() {
        let context = MockTransitContext()
        let stateAt = EphemerisSearch.bodyState(context: context)

        #expect(stateAt(.sun, 5).longitude.value == 15)
        #expect(stateAt(.moon, 5).longitude.value == 50)
        #expect(stateAt(.kethu, 5).longitude.value == 285)
        #expect(stateAt(.kethu, 5).numericSpeed == -0.1)
        #expect(stateAt(.lagna, 0.25).longitude.value == 90)
        #expect(PanchangTransitTracker.tithiLongitude(context: context)(5).value == 35)
        #expect(PanchangTransitTracker.yogaLongitude(context: context)(5).value == 65)

        var lagna = PlanetLocationScrubber(searchBody: .lagna,
                                           transitPoint: Degree(90),
                                           context: context)
        let lagnaResult = lagna.moveNext(from: 0.1)
        #expect(abs(lagnaResult.foundUT - 0.25) < JulianDayDuration.seconds(20))

        var solarDay = SolarTimelineScrubber(searchStartUT: 10,
                                             solarMoverType: .solarDay,
                                             context: context)
        #expect(solarDay.next() == 6)
    }

    @Test("PlanetLocationScrubber selects the reference locator behavior by body")
    func planetLocationScrubber() {
        var sun = PlanetLocationScrubber(searchBody: .sun,
                                         transitPoint: Degree(100.5),
                                         stateAt: stateAt)
        let sunResult = sun.moveNext(from: 90)
        #expect(abs(sunResult.foundUT - 100.5) < JulianDayDuration.oneSecond * 2)
        #expect(sun.resultFound)
        #expect(sun.lastResult?.foundLongitude.value == sunResult.foundLongitude.value)

        var moon = PlanetLocationScrubber(searchBody: .moon,
                                          transitPoint: Degree(100.5),
                                          stateAt: stateAt)
        let moonResult = moon.moveNext(from: 90)
        #expect(abs(moonResult.foundUT - 100.5) < JulianDayDuration.oneSecond * 2)

        var lagna = PlanetLocationScrubber(searchBody: .lagna,
                                           transitPoint: Degree(90),
                                           stateAt: stateAt,
                                           startOfDayUT: { _ in 0 })
        let lagnaResult = lagna.moveNext(from: 0.1)
        #expect(abs(lagnaResult.foundUT - 0.25) < JulianDayDuration.oneSecond * 2)

        let retrogradeAwareStateAt: EphemerisSearch.BodyStateAt = { _, ut in
            BodyState(longitude: Degree(ut), numericSpeed: 10.5 - ut)
        }
        var mars = PlanetLocationScrubber(searchBody: .mars,
                                          transitPoint: Degree(5),
                                          stateAt: retrogradeAwareStateAt)
        let marsResult = mars.moveNext(from: 0)
        #expect(abs(marsResult.foundUT - 5) < JulianDayDuration.oneSecond * 2)
    }

    @Test("PlanetMotionScrubber stores the last station result")
    func planetMotionScrubber() {
        var scrubber = PlanetMotionScrubber(searchBody: .saturn, stateAt: stateAt)
        let result = scrubber.moveNext(from: 0)

        #expect(abs(result.foundUT - 10.5) < 0.001)
        #expect(scrubber.becomesDirect == false)
        #expect(scrubber.lastResult?.foundUT == result.foundUT)

        let retrogradeStateAt: EphemerisSearch.BodyStateAt = { _, ut in
            BodyState(longitude: Degree(0), numericSpeed: ut - 10.5)
        }
        var retrogradeScrubber = PlanetMotionScrubber(searchBody: .saturn,
                                                      stateAt: retrogradeStateAt)
        let retrogradeResult = retrogradeScrubber.moveNext(from: 0)
        #expect(abs(retrogradeResult.foundUT - 10.5) < 0.001)
        #expect(retrogradeScrubber.becomesDirect)
    }

    @Test("SolarTimelineScrubber handles solar day and solar month")
    func solarTimelineScrubber() {
        var day = SolarTimelineScrubber(searchStartUT: 10,
                                        solarMoverType: .solarDay,
                                        sunLongitudeAt: { Degree($0) },
                                        sunriseUT: { $0 + 0.25 })
        #expect(day.next() == 10.25)
        #expect(day.currentUT == 11.25)

        var month = SolarTimelineScrubber(searchStartUT: 25,
                                          solarMoverType: .solarMonth,
                                          sunLongitudeAt: { Degree($0) },
                                          sunriseUT: { $0 })
        #expect(abs(month.next() - 30) < JulianDayDuration.oneSecond * 2)
    }

    @Test("LunarTimelineScrubber can search for a requested month-start tithi")
    func lunarTimelineScrubber() throws {
        var scrubber = LunarTimelineScrubber(searchStartUT: 0,
                                             lunarMoverType: .lunarMonth,
                                             monthStartType: .paurnami,
                                             relativeLongitude: { Degree(160 + 16 * $0) })
        let found = scrubber.next()
        let result = try #require(found)

        #expect(result.value.name == .paurnami)
        #expect(abs(result.foundUT - 0.5) < JulianDayDuration.oneSecond * 2)
        #expect(abs((scrubber.currentUT ?? 0) - 1.5) < JulianDayDuration.oneSecond * 2)
    }

    @Test("LunarTimelineScrubber leaves lunar year unsupported like the source")
    func lunarTimelineYearIsUnsupported() {
        let scrubber = LunarTimelineScrubber(searchStartUT: 0,
                                             lunarMoverType: .lunarYear,
                                             relativeLongitude: { Degree(12 * $0) })

        #expect(scrubber.moveNext(from: 0) == nil)
    }

    @Test("EclipseFinder stores the configured ephemeris result data")
    func eclipseFinderStoresResultData() {
        let ephemeris = MockTransitEphemeris()
        var finder = EclipseFinder(ephemeris: ephemeris)

        finder.eclipseType = .globalLunarEclipse
        let result = finder.moveNext(from: ephemeris.makeMoment(0))

        #expect(result.foundUT == 17)
        #expect(finder.lastResult?.data.events.first?.name == "Lunar Eclipse Maximum")
        #expect(finder.lastResult?.data.events.first?.ut == 13)
    }

    @Test("EclipseFinder ports the reference ephemeris-backed branch logic")
    func eclipseFinderProviderLogic() {
        let ephemeris = MockTransitEphemeris()
        var finder = EclipseFinder(eclipseType: .globalSolarEclipse, ephemeris: ephemeris)
        let seed = ephemeris.makeMoment(0)

        var result = finder.moveNext(from: seed)
        #expect(result.data.name == "Global Solar Eclipse")
        #expect(result.foundUT == 5)
        #expect(result.data.events.map(\.name) == [
            "Solar Eclipse Maximum",
            "Eclipse Begins",
            "Eclipse Ends",
            "Eclipse Totality Begins",
            "Eclipse Totality Ends",
            "Eclipse Centerline Begins",
            "Eclipse Centerline Begins",
        ])
        #expect(result.data.events.map(\.ut) == [1, 2, 3, 4, 5, 6, 7])
        #expect(finder.resultFound)

        finder.eclipseType = .localSolarEclipse
        result = finder.moveNext(from: seed)
        #expect(result.data.name == "Local Solar Eclipse")
        #expect(result.foundUT == 8)
        #expect(result.data.events.map(\.ut) == [8, 9, 10, 11, 12])

        finder.eclipseType = .globalLunarEclipse
        result = finder.moveNext(from: seed)
        #expect(result.data.name == "Global Lunar Eclipse")
        #expect(result.foundUT == 17)

        finder.eclipseType = .localLunarEclipse
        result = finder.moveNext(from: seed)
        #expect(result.data.name == "Local Lunar Eclipse")
        #expect(result.foundUT == 20)
    }

    @Test("TransitMoveCoordinator wraps sign and longitude location scrubbers")
    func transitMoveCoordinatorLocationWrappers() throws {
        let context = MockTransitContext()
        let start = context.ephemeris.makeMoment(0)
        var coordinator = TransitCoordinator(context: context)

        let configuredSign = coordinator.setTouchesSign(.lagna, .taurus, from: start)
        #expect(configuredSign)
        #expect(coordinator.isMoverInitialised)

        let nextSignMove = coordinator.moveNext()
        let signMove = try #require(nextSignMove)
        #expect(signMove.body == .lagna)
        #expect(abs(signMove.foundUT - (1.0 / 12.0)) < JulianDayDuration.seconds(20))
        #expect(signMove.displayString == "Lagna touches Taurus")
        #expect(coordinator.moves.count == 1)

        let configuredLongitude = coordinator.setTouchesLongitude(.lagna, Degree(90), from: start)
        #expect(configuredLongitude)
        let nextLongitudeMove = coordinator.moveNext()
        let longitudeMove = try #require(nextLongitudeMove)
        #expect(abs(longitudeMove.foundUT - 0.25) < JulianDayDuration.seconds(20))
        #expect(longitudeMove.displayString == "Lagna touches 90-00-00")
        #expect(coordinator.moves.count == 2)
    }

    @Test("TransitMoveCoordinator wraps motion scrubber and reset")
    func transitMoveCoordinatorMotionWrapper() throws {
        let context = MockTransitContext()
        let start = context.ephemeris.makeMoment(0)
        var coordinator = TransitCoordinator(context: context)

        let configuredSun = coordinator.setChangesDirection(.sun, from: start)
        #expect(!configuredSun)
        #expect(!coordinator.isMoverInitialised)

        let configuredMercury = coordinator.setChangesDirection(.mercury, from: start)
        #expect(configuredMercury)
        let nextMove = coordinator.moveNext()
        let move = try #require(nextMove)

        #expect(abs(move.foundUT - 0.5) < 0.001)
        #expect(move.displayString == "Mercury becomes retrograde")

        coordinator.resetMover()
        #expect(!coordinator.isMoverInitialised)
        #expect(coordinator.moveNext() == nil)
        #expect(coordinator.moves.count == 1)
    }

    @Test("TransitMoveCoordinator wraps solar and lunar timeline scrubbers")
    func transitMoveCoordinatorTimelineWrappers() throws {
        let context = MockTransitContext()
        let start = context.ephemeris.makeMoment(0)
        var coordinator = TransitCoordinator(context: context)

        let configuredSolar = coordinator.setSolarTimeline(.solarDay, from: start)
        #expect(configuredSolar)
        let nextSolarMove = coordinator.moveNext()
        let solarMove = try #require(nextSolarMove)
        #expect(solarMove.body == .sun)
        #expect(solarMove.foundUT == 6)
        #expect(solarMove.displayString == "Solar day boundary")

        let configuredReturn = coordinator.setSolarReturn(from: start)
        #expect(configuredReturn)
        let nextReturnMove = coordinator.moveNext()
        let returnMove = try #require(nextReturnMove)
        #expect(returnMove.body == .sun)
        #expect(returnMove.foundUT == 0)
        #expect(returnMove.displayString == "Solar return year 1")

        let configuredLunar = coordinator.setLunarTimeline(.lunarDay, from: start)
        #expect(configuredLunar)
        let nextLunarMove = coordinator.moveNext()
        let lunarMove = try #require(nextLunarMove)
        #expect(lunarMove.body == .moon)
        #expect(lunarMove.displayString == "Lunar day: Shukla Chaturti")
    }

    @Test("TransitMoveCoordinator wraps panchang and eclipse scrubbers")
    func transitMoveCoordinatorPanchangAndEclipseWrappers() throws {
        let context = MockTransitContext()
        let start = context.ephemeris.makeMoment(0)
        var coordinator = TransitCoordinator(context: context)

        let configuredPanchang = coordinator.setPanchangTransit(.tithi, from: start)
        #expect(configuredPanchang)
        let nextPanchangMove = coordinator.moveNext()
        let panchangMove = try #require(nextPanchangMove)
        #expect(panchangMove.body == .unknown)
        #expect(panchangMove.displayString == "Tithi: Shukla Chaturti")

        let configuredEclipse = coordinator.setEclipse(.globalSolarEclipse, from: start)
        #expect(configuredEclipse)
        let nextEclipseMove = coordinator.moveNext()
        let eclipseMove = try #require(nextEclipseMove)
        #expect(eclipseMove.body == .unknown)
        #expect(eclipseMove.foundUT == 5)
        #expect(eclipseMove.displayString == "Global Solar Eclipse")
    }
}
