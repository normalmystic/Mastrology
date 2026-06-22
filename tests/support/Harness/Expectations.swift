// from JHora: tests/test_helper.py::test_example / compare_lists_within_tolerance
// / compare_longitudes_within_tolerance
//
// The JHora assertion helpers, re-expressed as Swift Testing expectations.
// These are the accuracy backbone: tests transcribe the book/JHora
// "expected" values verbatim and feed the Swift engine's output as "actual".

import Testing
import Foundation

// MARK: - Exact match

/// Asserts `expected == actual` exactly. // from JHora test_example
func expectExample<Value: Equatable>(
    _ description: String,
    _ expected: Value,
    _ actual: Value,
    sourceLocation: SourceLocation = #_sourceLocation
) {
    #expect(expected == actual, "\(description) — expected \(expected), got \(actual)", sourceLocation: sourceLocation)
}

// MARK: - Numeric tolerance

/// Asserts each element matches within `tolerance`. // from JHora compare_lists_within_tolerance
func expectWithinTolerance(
    _ description: String,
    _ expected: [Double],
    _ actual: [Double],
    tolerance: Double = 1.0,
    sourceLocation: SourceLocation = #_sourceLocation
) {
    guard expected.count == actual.count else {
        Issue.record(
            "\(description) — length mismatch: expected \(expected.count), got \(actual.count)",
            sourceLocation: sourceLocation
        )
        return
    }
    for (index, (e, a)) in zip(expected, actual).enumerated() {
        #expect(
            abs(e - a) <= tolerance,
            "\(description) [\(index)] — expected \(e) ± \(tolerance), got \(a)",
            sourceLocation: sourceLocation
        )
    }
}

/// Scalar convenience over ``expectWithinTolerance(_:_:_:tolerance:sourceLocation:)``.
func expectWithinTolerance(
    _ description: String,
    _ expected: Double,
    _ actual: Double,
    tolerance: Double = 1.0,
    sourceLocation: SourceLocation = #_sourceLocation
) {
    expectWithinTolerance(description, [expected], [actual], tolerance: tolerance, sourceLocation: sourceLocation)
}

// MARK: - Longitude tolerance (circular)

/// Asserts each longitude matches within `tolerance` degrees, comparing on the
/// circle so 359.9° and 0.1° are 0.2° apart. Accepts numbers or sign strings
/// such as `"6 Li 27'42\""`. // from JHora compare_longitudes_within_tolerance
func expectLongitude(
    _ description: String,
    _ expected: [LongitudeLiteral],
    _ actual: [LongitudeLiteral],
    tolerance: Double = 1.0,
    sourceLocation: SourceLocation = #_sourceLocation
) {
    guard expected.count == actual.count else {
        Issue.record(
            "\(description) — length mismatch: expected \(expected.count), got \(actual.count)",
            sourceLocation: sourceLocation
        )
        return
    }
    for (index, (e, a)) in zip(expected, actual).enumerated() {
        do {
            let expectedDegrees = try LongitudeLiteral.parse(e)
            let actualDegrees = try LongitudeLiteral.parse(a)
            let diff = LongitudeLiteral.circularDifference(expectedDegrees, actualDegrees)
            #expect(
                diff <= tolerance,
                "\(description) [\(index)] — expected \(e) ± \(tolerance)°, got \(a) (Δ \(diff)°)",
                sourceLocation: sourceLocation
            )
        } catch {
            Issue.record("\(description) [\(index)] — \(error)", sourceLocation: sourceLocation)
        }
    }
}

/// Scalar convenience over ``expectLongitude(_:_:_:tolerance:sourceLocation:)``.
func expectLongitude(
    _ description: String,
    _ expected: LongitudeLiteral,
    _ actual: LongitudeLiteral,
    tolerance: Double = 1.0,
    sourceLocation: SourceLocation = #_sourceLocation
) {
    expectLongitude(description, [expected], [actual], tolerance: tolerance, sourceLocation: sourceLocation)
}
