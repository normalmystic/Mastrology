// GOLDEN values from JHora for a complete natal chart.
//
// Reference birth: 1996-12-07, 10:34:00, Chennai (13.0878 N, 80.2785 E), +5:30,
// Lahiri ayanamsa. Generated with:
// charts.rasi_chart / charts.divisional_chart(..., 9)
// ashtakavarga.get_ashtaka_varga
// vimsottari.get_vimsottari_dhasa_bhukthi(..., MAHA_DHASA_ONLY)
//
// Where the earlier golden suites validate each *pure* engine in isolation, this
// suite validates the chart-coupled `VedicChart` facade: it builds a Horoscope
// from JHora's planet longitudes and checks that the facade reproduces
// JHora's divisional chart, ashtakavarga and vimsottari dasa end to end. The
// chart is built from explicit longitudes (not the live ephemeris) so the test
// is fully deterministic and independent of timezone/JD plumbing.

import Foundation
import Testing
@testable import Mastrology

@Suite("Chart facade — JHora full-chart golden values")
struct ChartIntegrationGoldenTests {

 // Sidereal (Lahiri) longitudes from JHora's rasi_chart, in degrees.
    private static let longitudes: [GrahaId: Double] = [
        .lagna: 292.445759,
        .sun: 231.565282,
        .moon: 186.959489,
        .mars: 145.539747,
        .mercury: 249.936449,
        .jupiter: 265.828052,
        .venus: 203.717133,
        .saturn: 336.807276,
        .rahu: 161.702109,
        .kethu: 341.702109,
    ]

 // Builds a chart from the fixed longitudes above. The VedicContext is only
 // needed to satisfy Horoscope's initializer; the facade reads the body
 // longitudes directly and performs no ephemeris calculation. (Swiss
 // Ephemeris is built thread-local here — see sweodef.h — so parallel tests
 // each get their own calculation state.)
    private func chart() -> VedicChart {
        let place = Place("Chennai", longitude: "80.16", latitude: "13.05")
        let context = VedicContext()
        context.options.Dasa.depth = .maha
        var h = Horoscope(moment: Moment.nowAt(place), ctx: context)
        for id in VedicChart.standardBodies {
            let position = Position(longitude: Self.longitudes[id]!)
            h.add(VedicGraha(id, tropical: position, sidereal: position))
        }
        return VedicChart(h)
    }

    @Test("Navamsa (D-9) sign of every body Matches golden")
    func navamsaMatchesGolden() {
 // JHora D-9 signs (0 = Aries), per body.
        let expected: [GrahaId: Int] = [
            .lagna: 3, .sun: 9, .moon: 8, .mars: 7, .mercury: 2,
            .jupiter: 7, .venus: 1, .saturn: 5, .rahu: 0, .kethu: 6,
        ]
        let d9 = chart().divisionalChart(.navamsa)
        for (id, sign0) in expected {
            #expect(d9[id]?.rawValue == sign0 + 1, "D-9 of \(id): expected \(sign0 + 1), got \(String(describing: d9[id]))")
        }
    }

    @Test("Bhinnashtakavarga of all eight bodies Matches golden")
    func bavMatchesGolden() throws {
 // BAV rows in AshtakavargaBody order (Sun…Saturn, then Lagna), Aries…Pisces.
        let expected: [AshtakavargaBody: [Int]] = [
            .sun:     [6, 4, 4, 2, 5, 5, 4, 5, 4, 1, 3, 5],
            .moon:    [4, 3, 7, 5, 4, 4, 5, 1, 5, 5, 2, 4],
            .mars:    [2, 4, 3, 0, 4, 5, 4, 4, 2, 3, 2, 6],
            .mercury: [5, 5, 4, 3, 5, 4, 6, 7, 3, 4, 4, 4],
            .jupiter: [3, 5, 6, 5, 6, 5, 3, 5, 3, 4, 7, 4],
            .venus:   [4, 5, 5, 4, 5, 4, 7, 5, 3, 5, 4, 1],
            .saturn:  [2, 5, 3, 3, 5, 3, 4, 4, 3, 3, 1, 3],
            .lagna:   [2, 5, 5, 2, 5, 4, 6, 2, 5, 6, 2, 5],
        ]
        let av = try chart().ashtakavarga()
        for (body, row) in expected {
            #expect(av.bav(of: body) == row, "BAV of \(body) mismatch")
        }
    }

    @Test("Sarvashtakavarga Matches golden")
    func savMatchesGolden() throws {
        let expected = [26, 31, 32, 22, 34, 30, 33, 31, 23, 25, 23, 27]
        #expect(try chart().ashtakavarga().sav() == expected)
    }

    @Test("Vimsottari maha dasa lord order Matches golden")
    func vimsottariSequenceMatchesGolden() throws {
 // JHora maha dasa lords from the Moon's Swati nakshatra (Rahu first).
        let expected: [GrahaId] = [.rahu, .jupiter, .saturn, .mercury, .kethu, .venus, .sun, .moon, .mars]
        let dasa = try chart().dasa(.vimsottari)
        #expect(dasa.entries.compactMap { entry -> GrahaId? in
            guard case .graha(let graha) = entry.lords.first else { return nil }
            return graha
        } == expected)
    }

    @Test("Vimsottari balance of the running maha dasa Matches golden (17y 7m 8d)")
    func vimsottariBalanceMatchesGolden() throws {
 // JHora vim_bal = (17, 7, 8) → years remaining of the first (Rahu) dasa.
        let expectedYears = 17.0 + 7.0 / 12.0 + 8.0 / 360.0
        let dasa = try chart().dasa(.vimsottari)
 // endOffset of the first entry (start is back-dated to birth) = balance.
        let first = try #require(dasa.entries.first)
        #expect(abs((first.startOffset + first.durationYears) - expectedYears) < 0.02)
    }

    @Test("Tithi and yoga match golden's Sun/Moon elongation")
    func panchangMatchesGolden() throws {
 // tithi = floor((moon-sun+360)%360 / 12)+1 = 27; yoga = floor((sun+moon)%360 / (360/27))+1 = 5
        let c = chart()
        #expect(try #require(c.tithi()).number == 27)
        #expect(try #require(c.yoga()).number == 5)
    }
}
