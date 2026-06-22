//
// The eight bhinnashtakavarga benefic-point tables. For contributor `m` reckoned
// from reference body `n`, `offsets(m, n)` lists the house offsets (1…12) that
// receive a bindu. recorded; row sums reproduce the classical
// per-planet BAV totals (Sun 48, Moon 49, …, total SAV 337).

import Foundation

/// The eight ashtakavarga bodies, in the standard (EKStandard) order used to
/// index the bindu tables.
public enum AshtakavargaBody: Int, CaseIterable, Sendable {
    case sun = 0, moon, mars, mercury, jupiter, venus, saturn, lagna
}

enum AshtakavargaTables {
 /// House offsets (1…12 from the reference sign) that receive a bindu.
    typealias Offsets = [Int]
 /// One row per reference body, indexed by ``AshtakavargaBody/rawValue``.
    typealias ReferenceTable = [Offsets]
 /// One table per contributor body, indexed by ``AshtakavargaBody/rawValue``.
    typealias ContributorTables = [ReferenceTable]

 /// Classical BAV totals when every body occupies Aries — pins table fidelity.
    static let classicalBavTotals: [AshtakavargaBody: Int] = [
        .sun: 48, .moon: 49, .mars: 39, .mercury: 54,
        .jupiter: 56, .venus: 52, .saturn: 39, .lagna: 49,
    ]

    static func offsets(
        contributor: AshtakavargaBody,
        reference: AshtakavargaBody
    ) -> Offsets {
        binduOffsets[contributor.rawValue][reference.rawValue]
    }

    static let binduOffsets: ContributorTables = [
        sun, moon, mars, mercury, jupiter, venus, saturn, lagna,
    ]

    private static let sun: ReferenceTable = [
        [1, 2, 4, 7, 8, 9, 10, 11],
        [3, 6, 10, 11],
        [1, 2, 4, 7, 8, 9, 10, 11],
        [3, 5, 6, 9, 10, 11, 12],
        [5, 6, 9, 11],
        [6, 7, 12],
        [1, 2, 4, 7, 8, 9, 10, 11],
        [3, 4, 6, 10, 11, 12],
    ]

    private static let moon: ReferenceTable = [
        [3, 6, 7, 8, 10, 11],
        [1, 3, 6, 7, 9, 10, 11],
        [2, 3, 5, 6, 10, 11],
        [1, 3, 4, 5, 7, 8, 10, 11],
        [1, 2, 4, 7, 8, 10, 11],
        [3, 4, 5, 7, 9, 10, 11],
        [3, 5, 6, 11],
        [3, 6, 10, 11],
    ]

    private static let mars: ReferenceTable = [
        [3, 5, 6, 10, 11],
        [3, 6, 11],
        [1, 2, 4, 7, 8, 10, 11],
        [3, 5, 6, 11],
        [6, 10, 11, 12],
        [6, 8, 11, 12],
        [1, 4, 7, 8, 9, 10, 11],
        [1, 3, 6, 10, 11],
    ]

    private static let mercury: ReferenceTable = [
        [5, 6, 9, 11, 12],
        [2, 4, 6, 8, 10, 11],
        [1, 2, 4, 7, 8, 9, 10, 11],
        [1, 3, 5, 6, 9, 10, 11, 12],
        [6, 8, 11, 12],
        [1, 2, 3, 4, 5, 8, 9, 11],
        [1, 2, 4, 7, 8, 9, 10, 11],
        [1, 2, 4, 6, 8, 10, 11],
    ]

    private static let jupiter: ReferenceTable = [
        [1, 2, 3, 4, 7, 8, 9, 10, 11],
        [2, 5, 7, 9, 11],
        [1, 2, 4, 7, 8, 10, 11],
        [1, 2, 4, 5, 6, 9, 10, 11],
        [1, 2, 3, 4, 7, 8, 10, 11],
        [2, 5, 6, 9, 10, 11],
        [3, 5, 6, 12],
        [1, 2, 4, 5, 6, 7, 9, 10, 11],
    ]

    private static let venus: ReferenceTable = [
        [8, 11, 12],
        [1, 2, 3, 4, 5, 8, 9, 11, 12],
        [3, 4, 6, 9, 11, 12],
        [3, 5, 6, 9, 11],
        [5, 8, 9, 10, 11],
        [1, 2, 3, 4, 5, 8, 9, 10, 11],
        [3, 4, 5, 8, 9, 10, 11],
        [1, 2, 3, 4, 5, 8, 9, 11],
    ]

    private static let saturn: ReferenceTable = [
        [1, 2, 4, 7, 8, 10, 11],
        [3, 6, 11],
        [3, 5, 6, 10, 11, 12],
        [6, 8, 9, 10, 11, 12],
        [5, 6, 11, 12],
        [6, 11, 12],
        [3, 5, 6, 11],
        [1, 3, 4, 6, 10, 11],
    ]

    private static let lagna: ReferenceTable = [
        [3, 4, 6, 10, 11, 12],
        [3, 6, 10, 11, 12],
        [1, 3, 6, 10, 11],
        [1, 2, 4, 6, 8, 10, 11],
        [1, 2, 4, 5, 6, 7, 9, 10, 11],
        [1, 2, 3, 4, 5, 8, 9],
        [1, 3, 4, 6, 10, 11],
        [3, 6, 10, 11],
    ]
}
