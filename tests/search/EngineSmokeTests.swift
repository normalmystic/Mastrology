import Testing
import Foundation
@testable import Mastrology

@Suite("Engine smoke")
struct EngineSmokeTests {
    let place = Places.defaultPlace

    @Test func scanFindsMoonInAries() async throws {
 // The Moon passes through Aries about once a month; over ~40 days we must find it.
        let opts = SearchOptions(mode: .scan, step: .hours(6), traceLevel: .summary)
        let qs = QuerySearch(options: opts)
        let start = Moment(2024, 1, 1, 0, 0, 0, place)
        let end = Moment(2024, 2, 10, 0, 0, 0, place)
        let results = try await qs.search("moon in aries", from: start, to: end)
        #expect(!results.isEmpty)
 // Each result carries a closeness peak.
        #expect(results.allSatisfy { $0.closeness != nil })
    }

    @Test func analyticAgreesWithScan() async throws {
        let start = Moment(2024, 1, 1, 0, 0, 0, place)
        let end = Moment(2024, 3, 1, 0, 0, 0, place)

        let scan = try await QuerySearch(options: SearchOptions(mode: .scan, step: .hours(6)))
            .search("moon in aries", from: start, to: end)
        let analytic = try await QuerySearch(options: SearchOptions(mode: .analytic, step: .hours(6)))
            .search("moon in aries", from: start, to: end)

        #expect(!scan.isEmpty)
        #expect(!analytic.isEmpty)
 // Both should find the same number of Aries passages (±1 for edge effects).
        #expect(abs(scan.count - analytic.count) <= 1)

 // For each analytic interval, its midpoint should also satisfy the scan predicate
 // (cross-check that the analytic interval truly matches).
        for r in analytic {
            let mid = r.start.addSeconds(r.end.timeIntervalSince(r.start) / 2)
            let overlapping = scan.contains { $0.start.date <= mid.date && mid.date <= $0.end.date }
            #expect(overlapping, "analytic interval midpoint not covered by scan")
        }
    }

    @Test func explainReportsStrategy() throws {
        let plan = try QuerySearch(options: SearchOptions(mode: .auto)).explain("moon in aries")
        #expect(plan.strategy == .analytic)
        #expect(plan.requirements.bodies.contains(.moon))
    }
}
