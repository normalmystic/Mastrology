// Self-tests for the JHora test harness: the longitude parser and
// circular-difference logic must match the golden helpers before any golden
// expected value can be trusted.

import Testing
@testable import Mastrology

@Suite("Harness — longitude parsing & circular difference")
struct LongitudeLiteralTests {

    @Test("Sign strings parse to absolute degrees")
    func parsesSignStrings() throws {
 // 6 Li 27'42" → 180 + 6 + 27/60 + 42/3600
        let libra = try LongitudeLiteral.parse("6 Li 27'42\"")
        #expect(abs(libra - (180 + 6 + 27.0/60 + 42.0/3600)) < 1e-6)

 // dotted minutes form: "2 Ge 16" → 60 + 2 + 16/60
        let gemini = try LongitudeLiteral.parse("2 Ge 16")
        #expect(abs(gemini - (60 + 2 + 16.0/60)) < 1e-6)

 // bare numeric passes through, normalised
        let numeric = try LongitudeLiteral.parse(371.5)
        #expect(abs(numeric - 11.5) < 1e-9)
    }

    @Test("Circular difference wraps across 0°/360°")
    func circularDifferenceWraps() {
        #expect(abs(LongitudeLiteral.circularDifference(359.9, 0.1) - 0.2) < 1e-6)
        #expect(abs(LongitudeLiteral.circularDifference(10, 350) - 20) < 1e-9)
        #expect(LongitudeLiteral.circularDifference(0, 180) == 180)
    }

    @Test("Reference charts carry the BV Raman birth data")
    func referenceChartsLoaded() {
 // A.B. Vajpayee — sanity that the data table transcribed correctly.
        #expect(ReferenceCharts.chart3.year == 1926)
        #expect(ReferenceCharts.chart3.divisionalChart == .rasi)
        #expect(abs(ReferenceCharts.chart3.timezone - 5.5) < 1e-9)
    }
}
