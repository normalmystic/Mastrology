import Testing
import Foundation
@testable import Mastrology

/// Backs the worked sample in `src/search/samples/DharmaKarmadhipatiYoga.md`.
///
/// Gandhi golden chart: Lagna Libra ⇒ 9th house = Gemini (lord **Mercury**),
/// 10th house = Cancer (lord **Moon**). The doc uses dynamic house-lord operands,
/// so these assertions keep both the resolved chart facts and dynamic query forms honest.
@Suite("Dharma Karmadhipati sample")
struct DharmaKarmadhipatiSampleTests {
    let parser = PegexQueryParser()

    private func gandhiMoment() -> Moment {
        Moment(1869, 10, 2, 2, 40, 44,
               Place("Porbandar", longitude: 69.8166666667, latitude: 21.6166666667, timezoneAbbr: "GMT"))
    }

    private func gandhiContext() -> SearchContext {
        let chart = VedicChart(VedicCalc().generate(for: gandhiMoment()))
        return SearchContext(transit: chart, moment: gandhiMoment())
    }

    private func matches(_ q: String, _ ctx: SearchContext) throws -> Bool {
        try parser.parse(q).evaluate(ctx).matched
    }

 /// Documented planet placements (9L = Mercury in Libra/h1, 10L = Moon in Cancer/h10).
    @Test func placements() throws {
        let ctx = gandhiContext()
        #expect(try matches("mercury in libra", ctx))
        #expect(try matches("moon in cancer", ctx))
 // Regression guard: Moon's *own* sign is Cancer (not Taurus, which is its exaltation).
        #expect(try matches("moon in own", ctx))
        #expect(try !matches("moon is exalted", ctx))
    }

 /// House-lord operands resolve dynamically from the chart: Gandhi has Libra Lagna, so
 /// the 10th house is Cancer and its sign lord is Moon. Derived chains continue from
 /// that resolved planet, so the star lord of the 10th lord is Mercury.
    @Test func dynamicHouseLordOperands() throws {
        let ctx = gandhiContext()
        #expect(try matches("lordof10 in cancer", ctx))
        #expect(try matches("10th lord in cancer", ctx))
        #expect(try matches("10thlord in cancer", ctx))
        #expect(try matches("signlordof 10th in cancer", ctx))
        let tenthCuspStarLord = try #require(ctx.houseStarLord(of: 10, in: .transit))
        #expect(try parser.parse("\(tenthCuspStarLord.rawValue) is starlordof 10th").evaluate(ctx).matched)
        #expect(try matches("starlordof signlordof 10th in libra", ctx))
        #expect(try matches("lordof9 in libra", ctx))
    }

 /// The strong-form yoga does NOT hold for Gandhi: no mutual aspect and Mercury lacks dignity.
    @Test func strongFormFails() throws {
        let ctx = gandhiContext()
        #expect(try !matches("mercury aspects moon", ctx))
        #expect(try !matches("moon aspects mercury", ctx))
        #expect(try !matches("mercury is exalted", ctx))
        #expect(try !matches("mercury in own", ctx))

        let full = """
        9th lord aspects 10th lord and 10th lord aspects 9th lord \
        and not 9th lord is debilitated and not 10th lord is debilitated \
        and (9th lord is exalted or 9th lord in own) and (10th lord is exalted or 10th lord in own) \
        and not in navamsa 9th lord is debilitated and not in navamsa 10th lord is debilitated
        """
        #expect(try !matches(full, ctx))
    }

 /// The comprehensive sample query is intentionally a best-effort translation of the
 /// whole free-text yoga: core connection, Kendra/Trikona placement, dignity, D9 dignity,
 /// and a mechanical no-affliction screen. It must stay parseable even though Gandhi's
 /// chart does not satisfy it.
    @Test func comprehensiveBestEffortQueryParses() throws {
        let ctx = gandhiContext()
        let query = """
        (
          9th lord with 10th lord
          or (10th lord is signlordof 9th lord and 9th lord is signlordof 10th lord)
          or (9th lord aspects 10th lord and 10th lord aspects 9th lord)
        )
        and (9th lord in 1 or 9th lord in 4 or 9th lord in 5 or 9th lord in 7 or 9th lord in 9 or 9th lord in 10)
        and (10th lord in 1 or 10th lord in 4 or 10th lord in 5 or 10th lord in 7 or 10th lord in 9 or 10th lord in 10)
        and not 9th lord is debilitated and not 10th lord is debilitated
        and (9th lord is exalted or 9th lord in own or 9th lord in moolatrikona)
        and (10th lord is exalted or 10th lord in own or 10th lord in moolatrikona)
        and not in navamsa 9th lord is debilitated and not in navamsa 10th lord is debilitated
        and not mars afflicts 9th lord and not saturn afflicts 9th lord and not rahu afflicts 9th lord and not ketu afflicts 9th lord
        and not mars afflicts 10th lord and not saturn afflicts 10th lord and not rahu afflicts 10th lord and not ketu afflicts 10th lord
        """
        let outcome = try parser.parse(query).evaluate(ctx)
        #expect(!outcome.matched)
    }

 /// The query-sugar layer keeps the same intent as the verbose best-effort query while
 /// showing the expanded canonical query in the plan.
    @Test func sugaredBestEffortQueryParsesAndExplainsExpansion() throws {
        let ctx = gandhiContext()
        let query = """
        (
          9th lord with 10th lord
          or 9th lord exchanges 10th lord
          or 9th lord mutual aspects 10th lord
        )
        and [9th lord, 10th lord] in kendraOrTrikona
        and [9th lord, 10th lord] dignified
        and in navamsa { 9th lord is not debilitated and 10th lord is not debilitated }
        and [mars, saturn, rahu, ketu] not afflicts [9th lord, 10th lord]
        """
        let outcome = try parser.parse(query).evaluate(ctx)
        #expect(!outcome.matched)

        let plan = try SearchSystem().plan(query)
        #expect(plan.description.contains("Expanded:"))
        #expect(plan.expandedQuery.contains("signlordof"))
        #expect(plan.expandedQuery.contains("moolatrikona"))
        #expect(plan.expandedQuery.contains("in navamsa {"))
        #expect(plan.expandedQuery.contains("not ("))
    }

 /// The "no debilitation, in D1 and D9" core DOES hold — used as the SearchSystem demo.
    @Test func dignityCoreHolds() async throws {
        let ctx = gandhiContext()
        let core = """
        not mercury is debilitated and not moon is debilitated \
        and not in navamsa mercury is debilitated and not in navamsa moon is debilitated
        """
        #expect(try matches(core, ctx))

 // Drive it through the SearchSystem facade over a one-step window at birth.
        let birth = gandhiMoment()
        let end = birth.addSeconds(60)
        let system = SearchSystem(options: SearchOptions(mode: .scan, step: .minutes(1)))
        let x = try await system.run(core, from: birth, to: end)
        #expect(x.results.count == 1)
        #expect(x.plan.system == .vedic)
    }

 /// `in navamsa not <fact>` is a parse error — the scope binds to one predicate, so the
 /// negation must wrap the scoped fact as `not in navamsa <fact>`.
    @Test func scopeNegationOrder() throws {
        #expect(throws: (any Error).self) {
            _ = try parser.parse("in navamsa not moon is debilitated")
        }
        #expect((try? parser.parse("not in navamsa moon is debilitated")) != nil)
    }
}
