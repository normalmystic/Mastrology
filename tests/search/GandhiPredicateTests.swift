import Testing
import Foundation
@testable import Mastrology

/// Evaluate individual predicates against Mahatma Gandhi's natal chart (a known golden
/// chart: Sun in Virgo, Mercury & Venus in Libra, Saturn in Scorpio, Lagna Libra).
@Suite("Gandhi predicates")
struct GandhiPredicateTests {
    let parser = PegexQueryParser()

    private func gandhiContext() -> SearchContext {
        let moment = Moment(1869, 10, 2, 2, 40, 44,
                            Place("Porbandar", longitude: 69.8166666667, latitude: 21.6166666667, timezoneAbbr: "GMT"))
        let chart = VedicChart(VedicCalc().generate(for: moment))
        return SearchContext(transit: chart, moment: moment)
    }

    private func matches(_ query: String, _ ctx: SearchContext) throws -> Bool {
        let expr = try parser.parse(query)
        return expr.evaluate(ctx).matched
    }

    @Test func positions() throws {
        let ctx = gandhiContext()
        #expect(try matches("sun in virgo", ctx))
        #expect(try matches("mercury in libra", ctx))
        #expect(try matches("saturn in scorpio", ctx))
 // Negative control: Sun is not in Aries.
        #expect(try !matches("sun in aries", ctx))
    }

    @Test func sameSignRelation() throws {
        let ctx = gandhiContext()
 // Mercury (≈11° Libra) and Venus (≈24° Libra) share Libra.
        #expect(try matches("mercury samesign venus", ctx))
    }

    @Test func booleanCombination() throws {
        let ctx = gandhiContext()
        #expect(try matches("sun in virgo and saturn in scorpio", ctx))
        #expect(try matches("sun in aries or mercury in libra", ctx))
        #expect(try !matches("not saturn in scorpio", ctx))
    }
}
