
extension DetailedShadBala {
    func compoundRelationships() -> [[Int]] {
        let hToP = houseToPlanetList()
        let pToH = planetToHouse(hToP: hToP)
        let tempFriends = temporaryRelationships(hToP: hToP, pToH: pToH, offsets: Self.temporaryFriendRasiPositions)
        let tempEnemies = temporaryRelationships(hToP: hToP, pToH: pToH, offsets: Self.temporaryEnemyRasiPositions)
        var result = Array(repeating: Array(repeating: 0, count: 9), count: 9)
        for planet in Self.aspectGrahas {
            for other in Self.aspectGrahas {
                guard planet != other else { continue }
                result[planet][other] = Self.compoundRelationshipScore(
                    planet: planet,
                    other: other,
                    isTemporaryFriend: tempFriends[planet, default: []].contains(other),
                    isTemporaryEnemy: tempEnemies[planet, default: []].contains(other)
                )
            }
        }
        return result
    }

    private static func compoundRelationshipScore(
        planet: Int,
        other: Int,
        isTemporaryFriend: Bool,
        isTemporaryEnemy: Bool
    ) -> Int {
        if friendlyPlanets[planet].contains(other) {
            if isTemporaryFriend { return 4 }
            if isTemporaryEnemy { return 2 }
        }

        if neutralPlanets[planet].contains(other) {
            if isTemporaryFriend { return 3 }
            if isTemporaryEnemy { return 1 }
        }

        if enemyPlanets[planet].contains(other) {
            if isTemporaryFriend { return 2 }
            if isTemporaryEnemy { return 0 }
        }

        return 0
    }

    func temporaryRelationships(
        hToP: [String],
        pToH: [String: Int],
        offsets: [Int]
    ) -> [Int: Set<Int>] {
        var result: [Int: Set<Int>] = [:]
        for planet in Self.aspectGrahas {
            guard let graha = DasaLordValue.graha(fromIndex: planet),
                  let house = pToH[DasaLordValue.grahaWireValue(graha)]
            else { continue }
            var values: Set<Int> = []
            for offset in offsets {
                for other in Self.planetTokens(in: hToP[(house + offset) % 12]) where other != planet {
                    values.insert(other)
                }
            }
            result[planet] = values
        }
        return result
    }

    func planetHouseAspects(hToP: [String]) -> [[Int]] {
        let pToH = planetToHouse(hToP: hToP)
        let asc = pToH["L"] ?? ascendantSign()
        let rasiDrishti = Self.rasiDrishti()
        return Self.sunToSaturn.map { planet in
            let house = DasaLordValue.graha(fromIndex: planet)
                .map { pToH[DasaLordValue.grahaWireValue($0)] ?? 0 }
                ?? 0
            let grahaRasis = Self.grahaDrishti[planet].map { ($0 + house - 1) % 12 }
            let grahaHouses = grahaRasis.map { ($0 - asc + 12) % 12 }
            let rasiHouses = (rasiDrishti[house] ?? []).map { ($0 - asc + 12) % 12 }
            return Self.sortedUnique(grahaHouses + rasiHouses)
        }
    }

    func bhavaChartHouses() -> [String: (sign: Int, longitude: Double)] {
        var result: [String: (Int, Double)] = [:]
        guard let asc = rasiRows.first else { return result }
        let ascSign = asc.sign - 1
        let ascLong = asc.longitudeInSign
        let start = ascLong - 15.0
        let end = ascLong + 15.0
        if start < 0 {
            result["L"] = ((ascSign - 1 + 12) % 12, ascLong)
            for row in rasiRows.dropFirst() {
                var sign = row.sign - 1
                if row.longitudeInSign > end { sign = (sign + 1) % 12 }
                result[row.id] = (sign, row.longitudeInSign)
            }
        } else {
            result["L"] = (ascSign, ascLong)
            for row in rasiRows.dropFirst() {
                var sign = row.sign - 1
                if row.longitudeInSign < start { sign = (sign - 1 + 12) % 12 }
                result[row.id] = (sign, row.longitudeInSign)
            }
        }
        return result
    }

    func houseToPlanetList() -> [String] {
        var result = Array(repeating: "", count: 12)
        for row in rasiRows {
            let sign = row.sign - 1
            result[sign] = Self.appendToken(row.id, to: result[sign])
        }
        return result
    }

    func planetToHouse(hToP: [String]) -> [String: Int] {
        var result: [String: Int] = [:]
        for (house, contents) in hToP.enumerated() {
            for token in Self.tokens(in: contents) {
                result[token] = house
            }
        }
        return result
    }

    private static func appendToken(_ token: String, to contents: String) -> String {
        contents.isEmpty ? token : "\(contents)/\(token)"
    }

    private static func tokens(in contents: String) -> [String] {
        contents.split(separator: "/").map(String.init)
    }

    private static func planetTokens(in contents: String) -> [Int] {
        tokens(in: contents)
            .compactMap(DasaLordValue.graha(fromWireValue:))
            .compactMap(DasaLordValue.grahaIndex)
    }

    private static func sortedUnique(_ values: [Int]) -> [Int] {
        Array(Set(values)).sorted()
    }
}
