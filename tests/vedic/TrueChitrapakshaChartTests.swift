// Validates True Chitrapaksha (JHora `UserSelectedAyanamsa=17`, "True Lahiri")
// planet + Lagna longitudes against a live JHora 8.x dump (captured via JHoraKit).
//
// True Chitrapaksha applies *no* invariable-plane projection: every body is the
// plain tropical position minus the geometric Chitra-anchored scalar ayanamsa.
// To match JHora the engine must use JHora's own settings — geocentric observer
// and true positions (`jhora.ini`: TruePositions=1) — which is what the
// production `CalculationOptions` pipeline already does. With those, every body
// agrees to < 1″.

import Testing
@testable import Mastrology

@Suite("True Chitrapaksha — live JHora chart parity")
struct TrueChitrapakshaChartTests {
    private func engine() -> JagannathaHora_Compatible_SwissEphemeris {
        EphemerisDataManager.loadFiles()
        var options = EphemerisOptions()
        options.ayanamshaType = .trueChitrapaksha
        options.observerPosition = .geocentric        // JHora is geocentric
        options.planetPositionType = .True            // jhora.ini TruePositions=1
        return JagannathaHora_Compatible_SwissEphemeris(config: options)
    }

 /// Asserts every (planet/Lagna) longitude and the displayed ayanamsa match the
 /// live JHora idx-17 dump to < 1″.
    private func assertChartMatches(_ moment: Moment, ayanamsa: Double,
                                    rows: [(String, EphemerisBodyId?, Double)]) {
        let eph = engine()
        let ayaArcsec = abs(eph.ayanamsa(at: moment) - ayanamsa) * 3600.0
        #expect(ayaArcsec < 1.0, "Ayanamsa off by \(ayaArcsec)″")
        for (name, body, golden) in rows {
            let actual = body == nil
                ? eph.ascendant(at: moment).longitude.value
                : eph.position(for: body!, at: moment).longitude.value
            var diff = (actual - golden).truncatingRemainder(dividingBy: 360)
            if diff > 180 { diff -= 360 }; if diff < -180 { diff += 360 }
            #expect(abs(diff) * 3600.0 < 1.0, "\(name) off by \(abs(diff) * 3600.0)″")
        }
    }

    @Test("Gandhi planets + Lagna + ayanamsa match live JHora (idx 17)")
    func gandhi() {
        assertChartMatches(
            Moment(1869, 10, 2, 2, 40, 44, Place("Porbandar", longitude: 69.8166666667, latitude: 21.6166666667, timezoneAbbr: "GMT")),
            ayanamsa: 22.0 + 1.0 / 60.0 + 26.49 / 3600.0,
            rows: [
                ("Lagna", nil, 186.461769),
                ("Sun", .sun, 166.918347), ("Moon", .moon, 118.024967), ("Mars", .mars, 206.392075),
                ("Mercury", .mercury, 191.755997), ("Jupiter", .jupiter, 28.150794), ("Venus", .venus, 204.427975),
                ("Saturn", .saturn, 230.346886), ("Rahu", .rahu, 102.161178), ("Ketu", .kethu, 282.161178),
            ])
    }

    @Test("Raman planets + Lagna + ayanamsa match live JHora (idx 17)")
    func raman() {
        assertChartMatches(
            Moment(1912, 8, 8, 14, 8, 0, Place("Bangalore", longitude: 77.5833333333, latitude: 12.9833333333, timezoneAbbr: "GMT")),
            ayanamsa: 22.0 + 37.0 / 60.0 + 18.40 / 3600.0,
            rows: [
                ("Lagna", nil, 309.129525),
                ("Sun", .sun, 113.004700), ("Moon", .moon, 53.650028), ("Mars", .mars, 141.385767),
                ("Mercury", .mercury, 133.971283), ("Jupiter", .jupiter, 222.982353), ("Venus", .venus, 122.270361),
                ("Saturn", .saturn, 40.176903), ("Rahu", .rahu, 352.809772), ("Ketu", .kethu, 172.809772),
            ])
    }
}
