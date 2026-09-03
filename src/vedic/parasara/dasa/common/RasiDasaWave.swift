//
// The rasi (Jaimini) dasas all share the same skeleton: a 12-sign Mahā
// progression (sometimes followed by a complement cycle), a per-Mahā duration in
// dasa-years, and a parent-conditioned 12-sign child order that is reused at
// every deeper level via equal /12 splits. This file hosts the sign-set constants
// and recursive period builder so each concrete dasa only describes its seed,
// progression, durations, and child order.

import Foundation

/// Sign-set constants and helpers shared by the rasi dasas (JHora `const`/`utils`).
enum RasiDasaSupport {
    static let oddSigns: Set<Int> = [0, 2, 4, 6, 8, 10]
    static let evenSigns: Set<Int> = [1, 3, 5, 7, 9, 11]
    static let movableSigns: Set<Int> = [0, 3, 6, 9]
    static let fixedSigns: Set<Int> = [1, 4, 7, 10]
    static let dualSigns: Set<Int> = [2, 5, 8, 11]
    static let evenFootedSigns: Set<Int> = [3, 4, 5, 9, 10, 11]

    /// Kendra-first house offset sequence (0-based): 1st, 4th, 7th, 10th,
    /// then 2nd, 5th, 8th, 11th, then 3rd, 6th, 9th, 12th.
    /// Shared by AayuDasa, NaisargikaParasaraDasa, KendradhiDasa, SudasaDasa.
    static let kendraOffsets: [Int] = [0, 3, 6, 9, 1, 4, 7, 10, 2, 5, 8, 11]

    static let moonId = 1
    static let rahuId = 7
    static let ketuId = 8
    static let saturnId = 6

 /// const._house_owners_list — sign 0…11 → owning planet id (standard lords).
    static func standardHouseOwner(_ signIndex: Int) -> Int {
        VedicLookup.lord(ofSignIndex: signIndex).grahaIndex ?? 0
    }

 /// utils.count_rasis(from, to) = ((12 + dir*(to-from)) % 12) + 1.
    static func countRasis(_ from: Int, _ to: Int, direction: Int = 1) -> Int {
        ((12 + direction * (to - from)) % 12) + 1
    }
}

/// The recursive rasi-wave period builder. A dasa supplies its top-level Mahā
/// segments (sign + duration in dasa-years, already including any complement
/// cycle), the parent-conditioned child order, and the requested depth. Children
/// are equal /12 splits at every deeper level, mirroring JHora exactly.
enum RasiDasaWave {
 /// Build the leaf periods for `depth` (1 = Mahā only, 2 = +Antara, …).
    static func periods(
        topSegments: [(sign: Int, years: Double)],
        childOrder: (Int) -> [Int],
        depth: Int
    ) -> [DasaPeriod<ZodiacSign.Name>] {
        var rows: [DasaPeriod<ZodiacSign.Name>] = []
        var offset = 0.0

        func expand(_ stack: [Int], _ start: Double, _ years: Double, _ level: Int) -> Double {
            if level >= depth {
                rows.append(DasaPeriod(
                    lords: stack.map { ZodiacSign.Name(rawValue: $0 + 1) ?? .Unknown },
                    startOffset: start,
                    durationYears: years
                ))
                return start + years
            }
            let childYears = years / 12.0
            var cursor = start
            for child in childOrder(stack[stack.count - 1]) {
                cursor = expand(stack + [child], cursor, childYears, level + 1)
            }
            return cursor
        }

        for segment in topSegments {
            offset = expand([segment.sign], offset, segment.years, 1)
        }
        return rows
    }
}
