// Validates JHora's custom Jagannatha ayanamsa, computed by projecting Spica
// onto the solar-system invariable (Vishnunabhi) plane and anchoring it to the
// 180° marker. The `.jagannatha` mode has no Swiss Ephemeris sidereal-mode
// mapping, so it is computed directly in
// `JagannathaHora_Compatible_SwissEphemeris`.

import Testing
@testable import Mastrology

@Suite("Jagannatha ayanamsa — JHora invariable-plane model")
struct JagannathaAyanamsaTests {

    private static let place = Place("Greenwich", longitude: 0.0, latitude: 51.4779, timezoneAbbr: "GMT")

 /// A Jagannatha-configured JHora engine with ephemeris files loaded.
    private func engine() -> JagannathaHora_Compatible_SwissEphemeris {
        EphemerisDataManager.loadFiles()
        var options = EphemerisOptions()
        options.ayanamshaType = .jagannatha
        return JagannathaHora_Compatible_SwissEphemeris(config: options)
    }

    @Test("Reference instant yields a sane Jagannatha scalar ayanamsa")
    func referenceInstant() {
 // 2026-06-09 12:00:00. The scalar ayanamsa (Lagna/houses) sits within an
 // arcminute or so of Lahiri (~24.2° in 2026).
        let moment = Moment(2026, 6, 9, 12, 0, 0, Self.place)
        let aya = engine().ayanamsa(at: moment)
        #expect(aya > 24.0 && aya < 24.5)
    }

 // Live JHora `UserSelectedAyanamsa=1` (Jagannatha) graha longitudes, in decimal
 // degrees, captured from a live JHora 8.x run via JHoraKit.
    private static func gandhiMoment() -> Moment {
        Moment(1869, 10, 2, 2, 40, 44, Place("Porbandar", longitude: 69.8166666667, latitude: 21.6166666667, timezoneAbbr: "GMT"))
    }
    private static func gandhiGrahas() -> [(EphemerisBodyId, Double)] {
        [(.sun, 166.907761), (.moon, 118.036094), (.mars, 206.402303),
         (.mercury, 191.782125), (.jupiter, 28.133083), (.venus, 204.443150),
         (.saturn, 230.317667), (.rahu, 102.146992), (.kethu, 282.146992)]
    }
    private static func ramanMoment() -> Moment {
        Moment(1912, 8, 8, 14, 8, 0, Place("Bangalore", longitude: 77.5833333333, latitude: 12.9833333333, timezoneAbbr: "GMT"))
    }
    private static func ramanGrahas() -> [(EphemerisBodyId, Double)] {
        [(.sun, 112.987417), (.moon, 53.758956), (.mars, 141.381478),
         (.jupiter, 222.973283), (.venus, 122.282581), (.saturn, 40.139664),
         (.rahu, 352.801233)]
    }

    @Test("Graha longitudes match live JHora (Gandhi, UserSelectedAyanamsa=1)")
    func grahaLongitudesMatchLiveJHoraGandhi() {
        let eph = engine()
        let moment = Self.gandhiMoment()
        for (body, expected) in Self.gandhiGrahas() {
            let actual = eph.position(for: body, at: moment).longitude.value
            let arcsec = abs(actual - expected) * 3600.0
            #expect(arcsec < 1.0, "\(body) off by \(arcsec)″ (got \(actual), want \(expected))")
        }
    }

    @Test("Graha longitudes match live JHora (Raman, UserSelectedAyanamsa=1)")
    func grahaLongitudesMatchLiveJHoraRaman() {
        let eph = engine()
        let moment = Self.ramanMoment()
        for (body, expected) in Self.ramanGrahas() {
            let actual = eph.position(for: body, at: moment).longitude.value
            let arcsec = abs(actual - expected) * 3600.0
            #expect(arcsec < 1.0, "\(body) off by \(arcsec)″ (got \(actual), want \(expected))")
        }
    }

 // Live JHora `UserSelectedAyanamsa=1` Lagna (ascendant), in decimal degrees.
 // Gandhi: 6 Li 26' 51.77" · Raman: 9 Aq 06' 55.06".
    private static func gandhiLagna() -> Double { 180.0 + 6.0 + 26.0 / 60.0 + 51.77 / 3600.0 }
    private static func ramanLagna() -> Double { 300.0 + 9.0 + 6.0 / 60.0 + 55.06 / 3600.0 }

    @Test("Lagna (ascendant) matches live JHora (Jagannatha, UserSelectedAyanamsa=1)")
    func lagnaMatchesLiveJHora() {
        let eph = engine()
        let cases: [(Moment, Double)] = [
            (Self.gandhiMoment(), Self.gandhiLagna()),
            (Self.ramanMoment(),  Self.ramanLagna()),
        ]
        for (moment, expected) in cases {
            let actual = eph.ascendant(at: moment).longitude.value
            let arcsec = abs(actual - expected) * 3600.0
 // The Lagna is earth-anchored (not projected): tropical ascendant minus
 // the plane-measured Jagannatha display ayanamsa. Tracks JHora to ~1″.
            #expect(arcsec < 2.0, "Lagna off by \(arcsec)″ (got \(actual), want \(expected))")
        }
    }

    @Test("Houses share the Lagna's ayanamsa (all cusps sidereal-consistent)")
    func housesUseSameAyanamsaAsLagna() {
        let eph = engine()
        let moment = Self.gandhiMoment()
        let aya = eph.ayanamsa(at: moment)
        let asc = eph.ascendant(at: moment).longitude.value

 // Every house cusp must equal (tropical cusp − the same scalar ayanamsa);
 // the first cusp must coincide with the Lagna for Lagna-based systems.
        let houses = eph.houses(at: moment)
        #expect(!houses.isEmpty)
        let firstCusp = houses.first { $0.number == 1 }?.position.longitude.value
        if let firstCusp {
            #expect(abs(firstCusp - asc) * 3600.0 < 1.0, "House 1 (\(firstCusp)) ≠ Lagna (\(asc))")
        }
 // Sanity: the ayanamsa used is the Jagannatha plane scalar, ~50″ above True Chitra.
        #expect(aya > 22.0 && aya < 23.0)
    }

    @Test("Displayed Jagannatha ayanamsa (Lagna/houses) matches live JHora")
    func displayedAyanamsaMatchesLiveJHora() {
        let eph = engine()
 // Live JHora `UserSelectedAyanamsa=1` displayed ayanamsa values.
        let cases: [(Moment, Double)] = [
            (Self.gandhiMoment(), 22.0 + 2.0 / 60.0 + 17.09 / 3600.0),
            (Self.ramanMoment(),  22.0 + 38.0 / 60.0 + 9.64 / 3600.0),
        ]
        for (moment, expected) in cases {
            let arcsec = abs(eph.ayanamsa(at: moment) - expected) * 3600.0
 // Measured on the invariable plane (equinox-of-date vs Chitra@180);
 // ~50″ above True Chitra and within ~2″ of JHora's displayed value.
            #expect(arcsec < 2.0, "displayed ayanamsa off by \(arcsec)″")
        }
    }

    @Test("Displayed Jagannatha ayanamsa sits ~50″ above True Chitra")
    func displayedAyanamsaExceedsTrueChitra() {
        let moment = Self.gandhiMoment()
        let jag = engine().ayanamsa(at: moment)

        var chitraOptions = EphemerisOptions()
        chitraOptions.ayanamshaType = .trueChitrapaksha
        let chitra = JagannathaHora_Compatible_SwissEphemeris(config: chitraOptions).ayanamsa(at: moment)

        let diff = (jag - chitra) * 3600.0
        #expect(diff > 45.0 && diff < 55.0, "Jagannatha − True Chitra = \(diff)″")
    }

    @Test("Jagannatha projects grahas off the regular ecliptic (≠ True Chitra)")
    func grahaProjectionDiffersFromScalarSidereal() {
 // A high-latitude graha (Moon) must differ between the projected Jagannatha
 // longitude and a plain scalar-sidereal longitude; the projection is the
 // whole point of Jagannatha.
        let moment = Self.gandhiMoment()
        let jag = engine().position(for: .moon, at: moment).longitude.value

        var chitraOptions = EphemerisOptions()
        chitraOptions.ayanamshaType = .trueChitrapaksha
        let chitra = JagannathaHora_Compatible_SwissEphemeris(config: chitraOptions)
            .position(for: .moon, at: moment).longitude.value

        #expect(abs(jag - chitra) * 3600.0 > 30.0)
    }

    @Test("True Chitrapaksha uses the geometric mean-ecliptic star longitude")
    func trueChitrapakshaUsesGeometricEclipticLongitude() {
        EphemerisDataManager.loadFiles()
        var options = EphemerisOptions()
        options.ayanamshaType = .trueChitrapaksha
        let eph = JagannathaHora_Compatible_SwissEphemeris(config: options)
        let moment = Moment(2026, 6, 9, 12, 0, 0, Self.place)

        let viaPipeline = eph.ayanamsa(at: moment)
        let viaDirect = JagannathaHora_Compatible_SwissEphemeris
            .starAyanamsa(julianDayET: eph.ephemerisTime(at: moment),
                          star: "Spica",
                          reference: 180.0) ?? 0.0

        #expect(abs(viaPipeline - viaDirect) < 1e-12)
    }

    @Test("True Lahiri matches live JHora Gandhi value")
    func trueLahiriMatchesLiveJHoraGandhiValue() {
        EphemerisDataManager.loadFiles()
        var options = EphemerisOptions()
        options.ayanamshaType = .trueLahiri
        let eph = JagannathaHora_Compatible_SwissEphemeris(config: options)
        let moment = Moment(1869, 10, 2, 2, 40, 44, Place("Porbandar", longitude: 69.8167, latitude: 21.6167, timezoneAbbr: "GMT"))
        let target = 22.0 + 1.0 / 60.0 + 26.49 / 3600.0

 // Live JHora `UserSelectedAyanamsa=17` (True Lahiri/Chitrapaksha): the
 // geometric mean-ecliptic Spica longitude matches to < 0.1″.
        #expect(abs(eph.ayanamsa(at: moment) - target) * 3600.0 < 0.5)
    }

    @Test("True Lahiri aliases True Chitrapaksha")
    func trueLahiriAliasesTrueChitrapaksha() {
        EphemerisDataManager.loadFiles()
        let moment = Moment(1869, 10, 2, 2, 40, 44, Place("Porbandar", longitude: 69.8167, latitude: 21.6167, timezoneAbbr: "GMT"))

        var trueChitraOptions = EphemerisOptions()
        trueChitraOptions.ayanamshaType = .trueChitrapaksha
        let trueChitra = JagannathaHora_Compatible_SwissEphemeris(config: trueChitraOptions).ayanamsa(at: moment)

        var trueLahiriOptions = EphemerisOptions()
        trueLahiriOptions.ayanamshaType = .trueLahiri
        let trueLahiri = JagannathaHora_Compatible_SwissEphemeris(config: trueLahiriOptions).ayanamsa(at: moment)

        #expect(abs(trueLahiri - trueChitra) < 1e-12)
    }

    @Test("Traditional Lahiri grahas differ from Jagannatha grahas")
    func lahiriIsNotJagannatha() {
        EphemerisDataManager.loadFiles()
        let moment = Self.gandhiMoment()

        var lahiriOptions = EphemerisOptions()
        lahiriOptions.ayanamshaType = .lahiri
        let lahiri = JagannathaHora_Compatible_SwissEphemeris(config: lahiriOptions)
            .position(for: .moon, at: moment).longitude.value

        let jagannatha = engine().position(for: .moon, at: moment).longitude.value

        #expect(abs(lahiri - jagannatha) * 3600.0 > 30.0)
    }

    @Test("Ayanamsa advances with time (precession is positive)")
    func advancesWithTime() {
        let eph = engine()
        let earlier = eph.ayanamsa(at: Moment(2000, 1, 1, 0, 0, 0, Self.place))
        let later = eph.ayanamsa(at: Moment(2050, 1, 1, 0, 0, 0, Self.place))
        #expect(later > earlier)
 // ~50.3″/yr precession ⇒ ~0.7° over 50 years.
        #expect((later - earlier) > 0.5 && (later - earlier) < 0.9)
    }

    @Test("None mode reports zero ayanamsa")
    func noneModeIsZero() {
        EphemerisDataManager.loadFiles()
        var options = EphemerisOptions()
        options.ayanamshaType = .None
        let eph = JagannathaHora_Compatible_SwissEphemeris(config: options)
        #expect(eph.ayanamsa(at: Moment(2026, 6, 9, 12, 0, 0, Self.place)) == 0.0)
    }
}
