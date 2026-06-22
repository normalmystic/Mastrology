import Testing
import Foundation
@testable import Mastrology

/// The search module is system-agnostic: Vedic by default, KP when a KP predicate is used
/// or the option selects it, and SBC vedha facts run as a system-neutral overlay.
@Suite("Multi-system search")
struct MultiSystemTests {
    let parser = PegexQueryParser()

    private var gandhi: Moment {
        Moment(1869, 10, 2, 2, 40, 44,
               Place("Porbandar", longitude: 69.8166666667, latitude: 21.6166666667, timezoneAbbr: "GMT"))
    }

    private func kpContext() -> SearchContext {
        let h = KPCalc().generate(for: gandhi)
        return SearchContext(transit: VedicChart(h), moment: gandhi, system: .kp)
    }

 // MARK: - System detection

    @Test func vedicByDefault() throws {
        let plan = try QuerySearch(options: SearchOptions(mode: .scan)).explain("moon in aries")
        #expect(plan.system == .vedic)
    }

    @Test func kpFactForcesKPSystem() throws {
        for q in ["saturn signifies 5", "jupiter is ruling", "moon sublordof sun", "venus subsublordof mars"] {
            let plan = try QuerySearch().explain(q)
            #expect(plan.system == .kp, "expected KP for \(q)")
            #expect(plan.requirements.requiredSystem == .kp)
        }
    }

    @Test func optionSelectsKP() throws {
        let plan = try QuerySearch(options: SearchOptions(system: .kp)).explain("moon in aries")
        #expect(plan.system == .kp)
    }

 // MARK: - KP parsing

    @Test func kpVerbsParse() throws {
        guard case .fact(let s) = try parser.parse("saturn signifies 5") else { Issue.record("expected fact"); return }
        #expect(s is KPSignifiesFact)
        guard case .fact(let r) = try parser.parse("jupiter is ruling") else { Issue.record("expected fact"); return }
        #expect(r is KPRulingPlanetFact)
        guard case .fact(let l) = try parser.parse("moon is sublordof sun") else { Issue.record("expected fact"); return }
        #expect(l is LordshipIdentityFact)
    }

 // MARK: - KP evaluation on a real KP chart

    @Test func kpSubLordsResolve() {
        let ctx = kpContext()
        #expect(ctx.kpSubLord(of: .moon) != nil)
        #expect(ctx.kpSubSubLord(of: .moon) != nil)
        #expect(ctx.kpStarLord(of: .moon) != nil)
    }

    @Test func kpSignificatorsAndRuling() {
        let ctx = kpContext()
        let planets: [GrahaId] = [.sun, .moon, .mars, .mercury, .jupiter, .venus, .saturn]
 // Every planet signifies at least one house in a full KP chart.
        #expect(!ctx.kpSignifiedHouses(of: .moon).isEmpty)
 // At least one planet is a ruling planet at any instant.
        #expect(planets.contains { ctx.kpIsRulingPlanet($0) })
    }

    @Test func kpSignifiesParseEvaluateRoundTrip() throws {
        let ctx = kpContext()
        let houses = ctx.kpSignifiedHouses(of: .moon)
        let target = try #require(houses.first)
        let expr = try parser.parse("moon signifies \(target)")
        #expect(expr.requirements.requiredSystem == .kp)
        #expect(expr.evaluate(ctx).matched)
 // A house the Moon does not signify must not match.
        if let absent = (1...12).first(where: { !houses.contains($0) }) {
            #expect(!(try parser.parse("moon signifies \(absent)").evaluate(ctx).matched))
        }
    }

    @Test func kpHouseCuspLordOperandsResolve() throws {
        let ctx = kpContext()
        let sub = try #require(ctx.houseSubLord(of: 10, in: .transit))
        let subSub = try #require(ctx.houseSubSubLord(of: 10, in: .transit))

        #expect(try parser.parse("\(sub.rawValue) is sublordof 10th").requirements.requiredSystem == .kp)
        #expect(try parser.parse("\(sub.rawValue) is sublordof 10th").evaluate(ctx).matched)
        #expect(try parser.parse("\(subSub.rawValue) is subsublordof 10th").evaluate(ctx).matched)
    }

 // MARK: - SBC overlay (system-neutral)

    @Test func sbcVedhaParses() throws {
        guard case .fact(let f) = try parser.parse("mars starvedha saturn") else { Issue.record("expected fact"); return }
        #expect(f is StarVedhaFact)
 // SBC does not force a system — it runs in whatever system is active.
        #expect(try parser.parse("mars starvedha saturn").requirements.requiredSystem == nil)
    }

    @Test func sbcRunsInBothSystems() throws {
        let expr = try parser.parse("mars signvedha aries")
 // Vedic chart
        let vh = VedicCalc().generate(for: gandhi)
        let vctx = SearchContext(transit: VedicChart(vh), moment: gandhi, system: .vedic)
        _ = expr.evaluate(vctx)   // must not crash
 // KP chart
        _ = expr.evaluate(kpContext())   // must not crash
    }

 // MARK: - End-to-end KP search

    @Test func kpSearchRuns() async throws {
        let place = Places.defaultPlace
        let start = Moment(2024, 1, 1, 0, 0, 0, place)
        let end = Moment(2024, 1, 3, 0, 0, 0, place)
        let results = try await QuerySearch(options: SearchOptions(mode: .scan, system: .kp, step: .hours(12)))
            .search("moon signifies 1", from: start, to: end)
        #expect(results.allSatisfy { $0.end.date >= $0.start.date })
    }
}
