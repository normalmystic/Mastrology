import Testing
import Foundation
@testable import Mastrology

@Suite("Search features")
struct SearchFeatureTests {
    let place = Places.defaultPlace

    private var span: (Moment, Moment) {
        (Moment(2024, 1, 1, 0, 0, 0, place), Moment(2024, 2, 10, 0, 0, 0, place))
    }

    @Test func parallelEqualsSerial() async throws {
        let (start, end) = span
        let serial = try await QuerySearch(options: SearchOptions(mode: .scan, step: .hours(6), parallelism: 1))
            .search("moon in aries", from: start, to: end)
        let parallel = try await QuerySearch(options: SearchOptions(mode: .scan, step: .hours(6), parallelism: 4))
            .search("moon in aries", from: start, to: end)

        #expect(serial.count == parallel.count)
        for (s, p) in zip(serial, parallel) {
            #expect(s.start.date == p.start.date)
            #expect(s.end.date == p.end.date)
        }
    }

 /// Heavier load with many concurrent per-thread ephemeris contexts (lock-free): the
 /// closeness peaks — not just the intervals — must match the serial scan exactly.
    @Test func parallelEqualsSerialHighConcurrency() async throws {
        let (start, end) = span
        let q = "moon in aries or sun in leo"
        let serial = try await QuerySearch(options: SearchOptions(mode: .scan, step: .hours(3), parallelism: 1))
            .search(q, from: start, to: end)
        let parallel = try await QuerySearch(options: SearchOptions(mode: .scan, step: .hours(3), parallelism: 8))
            .search(q, from: start, to: end)

        #expect(serial.count == parallel.count)
        for (s, p) in zip(serial, parallel) {
            #expect(s.start.date == p.start.date)
            #expect(s.end.date == p.end.date)
            #expect(abs((s.closeness?.peak.score ?? 0) - (p.closeness?.peak.score ?? 0)) < 1e-9)
        }
    }

 /// Empirical race check (ThreadSanitizer is unavailable on this toolchain): many
 /// searches running concurrently, each itself a parallel scan, must all produce the
 /// exact same ranked result. Any data race in the lock-free per-task ephemeris
 /// contexts would surface here as nondeterministic counts/intervals/scores.
    @Test func concurrentSearchesAreDeterministic() async throws {
        let (start, end) = span
        let q = "moon in aries or sun in leo"
        let opts = SearchOptions(mode: .scan, step: .hours(3), parallelism: 8)

        let reference = try await QuerySearch(options: opts).search(q, from: start, to: end)

        let runs = await withTaskGroup(of: [SearchResult].self) { group -> [[SearchResult]] in
            for _ in 0..<16 {
                group.addTask { (try? await QuerySearch(options: opts).search(q, from: start, to: end)) ?? [] }
            }
            var all: [[SearchResult]] = []
            for await r in group { all.append(r) }
            return all
        }

        for run in runs {
            #expect(run.count == reference.count)
            for (a, b) in zip(run, reference) {
                #expect(a.start.date == b.start.date)
                #expect(a.end.date == b.end.date)
                #expect(abs((a.closeness?.peak.score ?? 0) - (b.closeness?.peak.score ?? 0)) < 1e-9)
            }
        }
    }

 /// KP charts are the heaviest per-step build; parallel must still equal serial.
    @Test func kpParallelEqualsSerial() async throws {
        let place = Places.defaultPlace
        let start = Moment(2024, 1, 1, 0, 0, 0, place)
        let end = Moment(2024, 1, 4, 0, 0, 0, place)
        let serial = try await QuerySearch(options: SearchOptions(mode: .scan, system: .kp, step: .hours(6), parallelism: 1))
            .search("moon signifies 1", from: start, to: end)
        let parallel = try await QuerySearch(options: SearchOptions(mode: .scan, system: .kp, step: .hours(6), parallelism: 6))
            .search("moon signifies 1", from: start, to: end)

        #expect(serial.count == parallel.count)
        for (s, p) in zip(serial, parallel) {
            #expect(s.start.date == p.start.date)
            #expect(s.end.date == p.end.date)
        }
    }

    @Test func coalescingProducesContiguousRanges() async throws {
        let (start, end) = span
        let results = try await QuerySearch(options: SearchOptions(mode: .scan, step: .hours(6)))
            .search("moon in aries", from: start, to: end)
        #expect(!results.isEmpty)
        for r in results { #expect(r.end.date >= r.start.date) }
 // Results are time-ordered and non-overlapping by default sort.
        for i in 1..<max(results.count, 1) where results.count > 1 {
            #expect(results[i].start.date >= results[i - 1].start.date)
        }
    }

    @Test func sortByPeakCloseness() async throws {
        let (start, end) = span
        let opts = SearchOptions(mode: .scan, step: .hours(6), sort: .byPeakCloseness)
        let results = try await QuerySearch(options: opts).search("moon in aries", from: start, to: end)
        #expect(!results.isEmpty)
        #expect(results.first?.rank == 1)
 // Peak closeness is monotonically non-increasing across the ranking.
        for i in 1..<max(results.count, 1) where results.count > 1 {
            let a = results[i - 1].closeness?.peak.score ?? 0
            let b = results[i].closeness?.peak.score ?? 0
            #expect(a >= b)
        }
    }

    @Test func comparisonFactEvaluates() async throws {
        let (start, end) = span
 // The Moon's longitude is always within [0, 360); a > -1 threshold always matches.
        let results = try await QuerySearch(options: SearchOptions(mode: .scan, step: .days(2)))
            .search("moon longitude > -1", from: start, to: end)
        #expect(!results.isEmpty)
    }

    @Test func aggregateParsesAndRuns() async throws {
        let (start, end) = span
        let results = try await QuerySearch(options: SearchOptions(mode: .scan, step: .days(2)))
            .search("any(benefics in 1)", from: start, to: end)
 // No crash + well-formed (may or may not match depending on the sky).
        #expect(results.allSatisfy { $0.end.date >= $0.start.date })
    }

    @Test func tracePresentWhenEnabled() async throws {
        let (start, end) = span
        let results = try await QuerySearch(options: SearchOptions(mode: .scan, step: .hours(6), traceLevel: .summary))
            .search("moon in aries", from: start, to: end)
        #expect(results.first?.trace != nil)

        let off = try await QuerySearch(options: SearchOptions(mode: .scan, step: .hours(6), traceLevel: .off))
            .search("moon in aries", from: start, to: end)
        #expect(off.first?.trace == nil)
    }

    @Test func reportRenders() async throws {
        let (start, end) = span
        let report = try await QuerySearch(options: SearchOptions(mode: .scan, step: .hours(6)))
            .report("moon in aries", from: start, to: end)
        let md = report.markdown()
        #expect(md.contains("moon in aries"))
        #expect(md.contains("Closeness"))
    }
}
