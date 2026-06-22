// Validation for Batch 8 (dasa timeline core + Vimsottari). Checks the cycle
// length, classical maha-dasa ordering from a known seed, the proportional
// antardasa subdivision, and the tithi/yoga/karana seed lord wiring.

import Foundation
import Testing
@testable import Mastrology

@Suite("Dasa — Vimsottari timeline core")
struct VimsottariDasaTests {
    static func testDasa(moonLongitude: Double = 0.0) -> VimsottariDasa {
        var h = Horoscope(
            moment: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace),
            ctx: VedicContext()
        )
        let defaultPosition = Position(longitude: 0.0)
        for graha in [GrahaId.sun, .moon, .mars, .rahu, .jupiter, .saturn, .mercury, .kethu, .venus] {
            let position = graha == .moon ? Position(longitude: moonLongitude) : defaultPosition
            h.add(VedicGraha(graha, tropical: position, sidereal: position))
        }
        return VimsottariDasa(h)
    }

    @Test("The Vimsottari cycle is 120 years across nine lords")
    func cycleLength() {
        let cycle = VimsottariDasaSystem.lordCycle()
        #expect(cycle.count == 9)
        #expect(cycle.totalLength == 120)
        #expect(cycle.length(of: .venus) == 20)
        #expect(cycle.length(of: .sun) == 6)
        #expect(VimsottariDasaSystem.lengthOfDasa(.venus) == 20)
        #expect(VimsottariDasaSystem.lengthOfDasa(.sun) == 6)
        #expect(VimsottariDasa.LengthOfDasa(.venus) == 20)
        #expect(VimsottariDasa.LengthOfDasa(.sun) == 6)
    }

    @Test("Reference Vimsottari nakshatra lord lookup is preserved")
    func nakshatraLordLookup() {
        #expect(VimsottariDasaSystem.LordOfNakshatra(.Aswini) == .kethu)
        #expect(VimsottariDasaSystem.LordOfNakshatra(.Bharani) == .venus)
        #expect(VimsottariDasaSystem.LordOfNakshatra(.Revati) == .mercury)
        #expect(VimsottariDasa.LordOfNakshatra(.Aswini) == .kethu)
        #expect(VimsottariDasa.LordOfNakshatra(.Bharani) == .venus)
        #expect(VimsottariDasa.LordOfNakshatra(.Revati) == .mercury)
    }

    @Test("Maha dasa from the very start of Aswini begins with Kethu")
    func mahaDasaOrderFromAswini() {
 // 0° → Aswini, whose Vimsottari lord is Kethu; 0% traversed → start at 0.
        let dasa = Self.testDasa()
        let maha = VimsottariDasaSystem.mahaDasa(moon: Degree(0.0), dasa: dasa)
        #expect(maha.count == 9)
        #expect(maha.first?.graha == .kethu)
        #expect(abs((maha.first?.startOffset ?? -1) - 0) < 1e-9)

 // Classical order beginning at Kethu.
        let order: [GrahaId] = [.kethu, .venus, .sun, .moon, .mars, .rahu, .jupiter, .saturn, .mercury]
        #expect(maha.map(\.graha) == order)
    }

    @Test("Reference VimsottariDasa instance is seeded from horoscope Moon")
    func horoscopeBackedVimsottari() {
        let dasa = Self.testDasa()
        let h = dasa.h
        let maha = dasa.MahaDasa()

        #expect(dasa.Description() == "Vimsottari Dasa Seeded from moon")
        #expect(dasa.DasaLengthInYears() == 120)
        #expect(dasa.numberOfDasaItems() == 9)
        #expect(dasa.lengthOfDasa(.kethu) == 7)
        #expect(maha.first?.graha == .kethu)
        #expect(maha.map(\.graha) == [.kethu, .venus, .sun, .moon, .mars, .rahu, .jupiter, .saturn, .mercury])

        let first = maha[0]
        let yearHelper = AstroYearHelper(base: h.moment)
        let remaining = dasa.getRemainingPeriod(h.moment, first, yearHelper: yearHelper)
        #expect(remaining?.lord.code == .kethu)
        #expect(remaining?.period.end.year == yearHelper.AddYears(first.endOffset).year)
        #expect(remaining?.period.end.month == yearHelper.AddYears(first.endOffset).month)
        #expect(remaining?.period.end.day == yearHelper.AddYears(first.endOffset).day)
    }

    @Test("Maha dasa periods are contiguous and span exactly 120 years")
    func mahaDasaContiguity() {
        let dasa = Self.testDasa()
        let maha = VimsottariDasaSystem.mahaDasa(moon: Degree(0.0), dasa: dasa)
        var cursor = 0.0
        for entry in maha {
            #expect(abs(entry.startOffset - cursor) < 1e-9)
            cursor += entry.length
        }
        #expect(abs(cursor - 120) < 1e-9)
    }

    @Test("Antardasa subdivides a maha dasa proportionally and contiguously")
    func antardasaProportions() {
        let timeline = VimsottariDasaSystem.timeline()
 // A clean Moon maha dasa of 10 years starting at offset 0.
        let parent = DasaEntry(dasa: Self.testDasa(), graha: .moon, startOffset: 0, length: 10, level: 0, description: "")
        let antar = timeline.antarDasa(of: parent)

        #expect(antar.count == 9)
        #expect(antar.first?.graha == .moon)              // starts with its own lord
 // Moon-in-Moon antardasa = (10/120) * 10 years.
        #expect(abs((antar.first?.length ?? 0) - (10.0 / 120.0 * 10.0)) < 1e-9)

        var cursor = 0.0
        for entry in antar {
            #expect(abs(entry.startOffset - cursor) < 1e-9)
            #expect(entry.level == 1)
            cursor += entry.length
        }
        #expect(abs(cursor - parent.length) < 1e-9) // sub-periods exactly fill the parent
    }

    @Test("A mid-nakshatra seed back-dates the cycle start")
    func midNakshatraSeed() {
 // Half-way through Aswini (star span = 360/27). Kethu maha (7y) is 50% gone,
 // so the cycle's notional start is −3.5 years.
        let span = 360.0 / 27.0
        let dasa = Self.testDasa(moonLongitude: span / 2.0)
        let maha = VimsottariDasaSystem.mahaDasa(moon: Degree(span / 2.0), dasa: dasa)
        #expect(maha.first?.graha == .kethu)
        #expect(abs((maha.first?.startOffset ?? 0) - (-0.5 * 7.0)) < 1e-6)
    }

    @Test("Reference nakshatra longitude helpers are preserved on Degree")
    func nakshatraLongitudeHelpers() {
        let span = 360.0 / 27.0
        let padaSpan = span / 4.0
        let longitude = Degree(span + padaSpan * 2.5)

        #expect(longitude.toNakshatra27Number() == 2)
        #expect(abs(longitude.toNakshatra27Offset() - padaSpan * 2.5) < 1e-9)
        #expect(abs(longitude.percentageOfNakshatra27() - 62.5) < 1e-9)
        #expect(longitude.toNakshatra27Pada() == 3)
        #expect(longitude.toAbsoluteNakshatra27Pada() == 7)
        #expect(abs(longitude.toNakshatra27PadaPercentage() - 50.0) < 1e-9)
    }
}

@Suite("Dasa — panchang-seeded Vimsottari")
struct PanchangSeededDasaTests {

    @Test("Tithi/yoga/karana seeds resolve their lord via the panchang types")
    func elementLords() {
 // Elongation 0° → tithi 1 (Shukla Pratipada), lord Sun.
        #expect(VimsottariDasaSystem.lordOfTithi(at: Degree(0.0)) == .sun)
 // Sum 0° → yoga 1 (Vishkambha), lord Saturn.
        #expect(VimsottariDasaSystem.lordOfYoga(at: Degree(0.0)) == .saturn)
 // Elongation 0° → karana 1 (Kimstughna), lord Moon.
        #expect(VimsottariDasaSystem.lordOfKarana(at: Degree(0.0)) == .moon)
    }

    @Test("Element-seeded maha dasas still total 120 years and start with the seed lord")
    func elementSeededTotals() {
        let dasa = VimsottariDasaTests.testDasa()

        let tithi = VimsottariDasaSystem.tithiDasa(elongation: Degree(0.0), dasa: dasa)
        #expect(tithi.first?.graha == .sun)
        #expect(abs(tithi.reduce(0) { $0 + $1.length } - 120) < 1e-9)

        let yoga = VimsottariDasaSystem.yogaDasa(sum: Degree(0.0), dasa: dasa)
        #expect(yoga.first?.graha == .saturn)
        #expect(abs(yoga.reduce(0) { $0 + $1.length } - 120) < 1e-9)

        let karana = VimsottariDasaSystem.karanaDasa(elongation: Degree(0.0), dasa: dasa)
        #expect(karana.first?.graha == .moon)
        #expect(abs(karana.reduce(0) { $0 + $1.length } - 120) < 1e-9)
    }
}
