/// JHora-style Rajju groups for Ashtakoota scoring.
///
/// JHora's `compatibility.py` has `neck_aaroga_rajju = [413, 22]`.
/// `413` is not a valid 1...27 nakshatra number; it is corrected here to
/// `[4, 13, 22]`, matching the neck group and the 9-step aaroga progression.
/// The south Rajju algorithm itself is otherwise kept as JHora defines it;
/// this table only corrects the impossible source literal.
enum AshtakootaRajjuTables {
    static let head: Set<Int> = [5, 14, 23]
    static let neck: Set<Int> = [4, 6, 13, 15, 22, 24]
    static let stomach: Set<Int> = [3, 7, 12, 16, 21, 25]
    static let waist: Set<Int> = [2, 8, 11, 17, 20, 26]
    static let foot: Set<Int> = [1, 9, 10, 18, 19, 27]

    static let neckAaroga: Set<Int> = [4, 13, 22]
    static let stomachAaroga: Set<Int> = [3, 12, 21]
    static let waistAaroga: Set<Int> = [2, 11, 20]
    static let footAaroga: Set<Int> = [1, 10, 19]

    static var limbGroups: [Set<Int>] {
        [head, neck, stomach, waist, foot]
    }

    static var nonHeadGroups: [Set<Int>] {
        [neck, stomach, waist, foot]
    }

    static var aarogaGroups: [Set<Int>] {
        [neckAaroga, stomachAaroga, waistAaroga, footAaroga]
    }

    static var avarogaGroups: [Set<Int>] {
        zip(nonHeadGroups, aarogaGroups).map { group, aaroga in
            group.subtracting(aaroga)
        }
    }

    static var aarogaStars: Set<Int> {
        aarogaGroups.reduce(into: Set<Int>()) { result, group in
            result.formUnion(group)
        }
    }

    static func isAaroga(_ star: Int) -> Bool {
        aarogaStars.contains(star)
    }

    static func sameLimb(_ boyStar: Int, _ girlStar: Int) -> Bool {
        limbGroups.contains { group in
            group.contains(boyStar) && group.contains(girlStar)
        }
    }
}
