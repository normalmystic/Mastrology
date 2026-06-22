/// Shared nakshatra-yoni scoring data used by both matchmaking surfaces.
///
/// `Kuta` exposes the individual porutham factor, while `Ashtakoota` uses the
/// same animal index and score table inside its aggregate score.
enum MatchmakingYoniTables {
    static let animalIndexByStar = [0, 1, 2, 3, 3, 4, 5, 2, 5, 6, 6, 7, 8, 9, 8, 9, 10, 10, 4, 11, 12, 11, 13, 0, 13, 7, 1]

    static let scoreTable = [
        [4, 2, 2, 3, 2, 2, 2, 1, 0, 1, 1, 3, 2, 1],
        [2, 4, 3, 3, 2, 2, 2, 2, 3, 1, 2, 3, 2, 0],
        [2, 3, 4, 2, 1, 2, 1, 3, 3, 1, 2, 0, 3, 1],
        [3, 3, 2, 4, 2, 1, 1, 1, 1, 2, 2, 2, 0, 2],
        [2, 2, 1, 2, 4, 2, 1, 2, 2, 1, 0, 2, 1, 1],
        [2, 2, 2, 1, 2, 4, 0, 2, 2, 1, 3, 3, 2, 1],
        [2, 2, 1, 1, 1, 0, 4, 2, 2, 2, 2, 2, 1, 2],
        [1, 2, 3, 1, 2, 2, 2, 4, 3, 0, 3, 2, 2, 1],
        [0, 3, 3, 1, 2, 2, 2, 3, 4, 1, 2, 2, 2, 1],
        [1, 1, 1, 2, 1, 1, 2, 0, 1, 4, 1, 1, 2, 1],
        [1, 2, 2, 2, 0, 3, 2, 3, 2, 1, 4, 2, 2, 1],
        [3, 3, 0, 2, 2, 3, 2, 2, 2, 1, 2, 4, 3, 2],
        [2, 2, 3, 0, 1, 2, 1, 2, 2, 2, 2, 3, 4, 2],
        [1, 0, 1, 2, 1, 1, 2, 1, 1, 1, 1, 2, 2, 4],
    ]

    static let southEnemyPairs = [
        (0, 8), (1, 13), (2, 11), (3, 12), (3, 6), (4, 10), (5, 6), (6, 3),
        (6, 5), (7, 9), (8, 0), (9, 7), (10, 4), (11, 2), (12, 3), (13, 1),
    ]

    static func animalIndex(forStar star: Int) -> Int {
        animalIndexByStar[star - 1]
    }

    static func score(maleStar: Int, femaleStar: Int) -> Int {
        scoreTable[animalIndex(forStar: femaleStar)][animalIndex(forStar: maleStar)]
    }

    static func score(male: Nakshatra27.Name, female: Nakshatra27.Name) -> Int {
        score(maleStar: male.rawValue, femaleStar: female.rawValue)
    }

    static func isSouthEnemy(maleStar: Int, femaleStar: Int) -> Bool {
        let pair = (animalIndex(forStar: femaleStar), animalIndex(forStar: maleStar))
        return southEnemyPairs.contains { $0 == pair }
    }
}
