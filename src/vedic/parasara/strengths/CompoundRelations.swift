
extension DetailedShadBala {
    func compoundRelationships() -> RelationshipMatrix {
        let hToP = houseToPlanetList()
        let pToH = planetToHouse(hToP: hToP)
        let tempFriends = temporaryRelationships(hToP: hToP, pToH: pToH, offsets: Self.temporaryFriendRasiPositions)
        let tempEnemies = temporaryRelationships(hToP: hToP, pToH: pToH, offsets: Self.temporaryEnemyRasiPositions)
        var values: [GrahaId: [GrahaId: Int]] = [:]
        for graha in GrahaId.classicalNine {
            var row: [GrahaId: Int] = [:]
            for other in GrahaId.classicalNine where other != graha {
                row[other] = Self.compoundRelationshipScore(
                    planet: graha,
                    other: other,
                    isTemporaryFriend: tempFriends[graha, default: []].contains(other),
                    isTemporaryEnemy: tempEnemies[graha, default: []].contains(other)
                )
            }
            values[graha] = row
        }
        return RelationshipMatrix(values: values, grahaOrder: GrahaId.classicalNine)
    }

    private static func compoundRelationshipScore(
        planet: GrahaId,
        other: GrahaId,
        isTemporaryFriend: Bool,
        isTemporaryEnemy: Bool
    ) -> Int {
        if friendlyPlanets[planet]?.contains(other) == true {
            if isTemporaryFriend { return 4 }
            if isTemporaryEnemy { return 2 }
        }

        if neutralPlanets[planet]?.contains(other) == true {
            if isTemporaryFriend { return 3 }
            if isTemporaryEnemy { return 1 }
        }

        if enemyPlanets[planet]?.contains(other) == true {
            if isTemporaryFriend { return 2 }
            if isTemporaryEnemy { return 0 }
        }

        return 0
    }

    func temporaryRelationships(
        hToP: [[GrahaId]],
        pToH: [GrahaId: Int],
        offsets: [Int]
    ) -> [GrahaId: Set<GrahaId>] {
        var result: [GrahaId: Set<GrahaId>] = [:]
        for graha in GrahaId.classicalNine {
            guard let house = pToH[graha] else { continue }
            var values: Set<GrahaId> = []
            for offset in offsets {
                for other in hToP[(house + offset) % 12] where other != graha && other.isGrahaUpToKetu {
                    values.insert(other)
                }
            }
            result[graha] = values
        }
        return result
    }

    func planetHouseAspects(hToP: [[GrahaId]]) -> [GrahaId: [Int]] {
        let pToH = planetToHouse(hToP: hToP)
        let asc = pToH[.lagna] ?? ascendantSign().zeroBased
        let rasiDrishti = Self.rasiDrishti()
        var result: [GrahaId: [Int]] = [:]
        for graha in GrahaId.classicalSeven {
            let house = pToH[graha] ?? 0
            let grahaRasis = (Self.grahaDrishti[graha] ?? []).map { ($0 + house - 1) % 12 }
            let grahaHouses = grahaRasis.map { ($0 - asc + 12) % 12 }
            let rasiHouses = (rasiDrishti[house] ?? []).map { ($0 - asc + 12) % 12 }
            result[graha] = Self.sortedUnique(grahaHouses + rasiHouses)
        }
        return result
    }

    func bhavaChartHouses() -> [GrahaId: (sign: Int, longitude: Double)] {
        var result: [GrahaId: (Int, Double)] = [:]
        guard let asc = rasiRows.first else { return result }
        let ascSign = asc.signNumber - 1
        let ascLong = asc.longitudeInSign
        let start = ascLong - 15.0
        let end = ascLong + 15.0
        if start < 0 {
            result[.lagna] = ((ascSign - 1 + 12) % 12, ascLong)
            for row in rasiRows.dropFirst() {
                var sign = row.signNumber - 1
                if row.longitudeInSign > end { sign = (sign + 1) % 12 }
                result[row.graha] = (sign, row.longitudeInSign)
            }
        } else {
            result[.lagna] = (ascSign, ascLong)
            for row in rasiRows.dropFirst() {
                var sign = row.signNumber - 1
                if row.longitudeInSign < start { sign = (sign - 1 + 12) % 12 }
                result[row.graha] = (sign, row.longitudeInSign)
            }
        }
        return result
    }

    func houseToPlanetList() -> [[GrahaId]] {
        var result: [[GrahaId]] = Array(repeating: [], count: 12)
        for row in rasiRows {
            let sign = row.signNumber - 1
            result[sign].append(row.graha)
        }
        return result
    }

    func planetToHouse(hToP: [[GrahaId]]) -> [GrahaId: Int] {
        var result: [GrahaId: Int] = [:]
        for (house, grahas) in hToP.enumerated() {
            for graha in grahas {
                result[graha] = house
            }
        }
        return result
    }

    private static func sortedUnique(_ values: [Int]) -> [Int] {
        Array(Set(values)).sorted()
    }
}
