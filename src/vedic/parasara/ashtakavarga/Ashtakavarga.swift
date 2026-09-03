//
// Bhinnashtakavarga (BAV), Sarvashtakavarga (SAV) and Rao's lagna-reckoned
// SAV. Decoupled from the chart: it takes each ashtakavarga body's sign (1…12)
// so it can be exercised directly against reference charts.

import Foundation

/// Ashtakavarga bindu computation for a complete set of body sign placements.
public struct Ashtakavarga {
 /// Sign (1 = Aries … 12 = Pisces) of each ashtakavarga body, indexed by
    private let signs: [Int]
    private let occupiedSigns: Set<Int>

 /// Bodies that contribute to ashtakavarga, in standard order.
    public static let bodies = AshtakavargaBody.allCases

    public enum ValidationError: Error, Equatable, Sendable {
        case missingSigns([AshtakavargaBody])
        case invalidSign(body: AshtakavargaBody, sign: Int)
    }

    public struct Pindas: Equatable, Sendable {
        public let rasi: [AshtakavargaBody: Int]
        public let graha: [AshtakavargaBody: Int]
        public let shodhya: [AshtakavargaBody: Int]
    }

    public init(signs: [AshtakavargaBody: Int], occupiedSigns: Set<Int>? = nil) throws {
        var orderedSigns: [Int] = []
        var missing: [AshtakavargaBody] = []

        for body in Self.bodies {
            guard let sign = signs[body] else {
                missing.append(body)
                continue
            }
            guard (1...12).contains(sign) else {
                throw ValidationError.invalidSign(body: body, sign: sign)
            }
            orderedSigns.append(sign)
        }

        guard missing.isEmpty else {
            throw ValidationError.missingSigns(missing)
        }

        self.signs = orderedSigns
        self.occupiedSigns = Set((occupiedSigns ?? Set(orderedSigns)).map { $0 - 1 })
    }

    private func sign(of body: AshtakavargaBody) -> Int {
        signs[body.rawValue]
    }

 /// The signs (1…12) that receive a bindu from `contributor` reckoned from
 /// `reference`'s position.
    public func bindus(from contributor: AshtakavargaBody, reckonedBy reference: AshtakavargaBody) -> [Int] {
        let referenceSign = sign(of: reference)
        return AshtakavargaTables.offsets(contributor: contributor, reference: reference)
            .map { Varga.add(referenceSign, $0) }
    }

 /// Bhinnashtakavarga (BAV) of `contributor`: bindus per sign (12 entries).
    public func bav(of contributor: AshtakavargaBody) -> BAV {
        var result = Array(repeating: 0, count: 12)
        for reference in Self.bodies {
            for signNumber in bindus(from: contributor, reckonedBy: reference) {
                result[signNumber - 1] += 1
            }
        }
        return BAV(contributor: contributor, counts: BinduCounts(result))
    }

 /// Prastara Ashtakavarga (PAV) of `contributor`: one row per reference body,
 /// each containing 12 booleans for Aries ... Pisces.
    public func prastara(of contributor: AshtakavargaBody) -> PAV {
        var rows: [AshtakavargaBody: BinduBools] = [:]
        for reference in Self.bodies {
            var row = Array(repeating: false, count: 12)
            for signNumber in bindus(from: contributor, reckonedBy: reference) {
                row[signNumber - 1] = true
            }
            rows[reference] = BinduBools(row)
        }
        return PAV(contributor: contributor, rows: rows)
    }

 /// Sarvashtakavarga: sum of the seven planets' BAV (Lagna excluded).
    public func sav() -> SAV {
        var result = Array(repeating: 0, count: 12)
        for body in Self.bodies where body != .lagna {
            for (i, count) in bav(of: body).counts.enumerated() {
                result[i] += count
            }
        }
        return SAV(BinduCounts(result))
    }

 /// Rao's SAV, reckoned from the lagna sign.
    public func savRao() -> SAV {
        var result = Array(repeating: 0, count: 12)
        let lagnaSign = sign(of: .lagna)
        for body in Self.bodies {
            let bav = bav(of: body)
            let bodySign = sign(of: body)
            for i in 0..<12 {
                let zi = i + 1
                let houses = Varga.numHousesBetween(bodySign, zi)
                let rasi = Varga.add(lagnaSign, houses)
                result[rasi - 1] += bav[i]
            }
        }
        return SAV(BinduCounts(result))
    }

    public func bavRows() -> SodhitaBAV {
        SodhitaBAV(rows: Self.planetBodies.map { bav(of: $0) })
    }

    public func trikonaSodhana() -> SodhitaBAV {
        Self.trikonaSodhana(bavRows())
    }

    public func ekadhipatyaSodhana() -> SodhitaBAV {
        Self.ekadhipatyaSodhana(trikonaSodhana(), occupiedSigns: occupiedSigns)
    }

    public func shodhitaAshtakavarga() -> SodhitaBAV {
        ekadhipatyaSodhana()
    }

    public func pindas() -> Pindas {
        let sodhita = shodhitaAshtakavarga()
        var rasi: [AshtakavargaBody: Int] = [:]
        var graha: [AshtakavargaBody: Int] = [:]
        var shodhya: [AshtakavargaBody: Int] = [:]

        for (planetIndex, body) in Self.planetBodies.enumerated() {
            let row = sodhita[planetIndex]
            let rasiPinda = zip(row, Self.rasimanaMultipliers).map(*).reduce(0, +)
            let grahaPinda = Self.planetBodies.enumerated().map { grahaIndex, grahaBody in
                row[sign(of: grahaBody) - 1] * Self.grahamanaMultipliers[grahaIndex]
            }.reduce(0, +)
            rasi[body] = rasiPinda
            graha[body] = grahaPinda
            shodhya[body] = rasiPinda + grahaPinda
        }
        return Pindas(rasi: rasi, graha: graha, shodhya: shodhya)
    }

 // MARK: - Display rows

 /// A display row with the same correct 12-sign values returned by
 /// ``bav(of:)`` / ``sav()``.
    public struct DisplayRow: Equatable {
        public let signs: [Int] // 12 entries, Aries ... Pisces

        init(bindus: [Int]) {
            self.signs = bindus
        }
    }

    public func bavDisplayRow(of contributor: AshtakavargaBody) -> DisplayRow {
        DisplayRow(bindus: bav(of: contributor).asArray)
    }

    public func savDisplayRow() -> DisplayRow {
        DisplayRow(bindus: sav().asArray)
    }

    private static func trikonaSodhana(_ sodhita: SodhitaBAV) -> SodhitaBAV {
        var bav = sodhita.asMatrix
        for planet in bav.indices {
            for base in 0..<4 {
                let trines = [base, base + 4, base + 8]
                let values = trines.map { bav[planet][$0] }
                if values.contains(0) {
                    continue
                } else if Set(values).count == 1 {
                    for sign in trines { bav[planet][sign] = 0 }
                } else if let minimum = values.min() {
                    for sign in trines { bav[planet][sign] -= minimum }
                }
            }
        }
        return SodhitaBAV(rows: zip(Self.planetBodies, bav).map { BAV(contributor: $0, counts: BinduCounts($1)) })
    }

    private static func ekadhipatyaSodhana(_ sodhita: SodhitaBAV, occupiedSigns: Set<Int>) -> SodhitaBAV {
        var bav = sodhita.asMatrix
        for planet in 2...6 {
            let signs = ekadhipatyaOwnedSigns[planet]
            let first = signs.0
            let second = signs.1
            let firstOccupied = occupiedSigns.contains(first)
            let secondOccupied = occupiedSigns.contains(second)
            if bav[planet][first] == 0 || bav[planet][second] == 0 || (firstOccupied && secondOccupied) {
                continue
            }
            if !firstOccupied && !secondOccupied {
                if bav[planet][first] == bav[planet][second] {
                    bav[planet][first] = 0
                    bav[planet][second] = 0
                } else {
                    let minimum = min(bav[planet][first], bav[planet][second])
                    bav[planet][first] = minimum
                    bav[planet][second] = minimum
                }
            } else if firstOccupied {
                bav[planet][second] = bav[planet][second] < bav[planet][first] ? 0 : bav[planet][first]
            } else {
                bav[planet][first] = bav[planet][first] < bav[planet][second] ? 0 : bav[planet][second]
            }
        }
        return SodhitaBAV(rows: zip(Self.planetBodies, bav).map { BAV(contributor: $0, counts: BinduCounts($1)) })
    }

    private static let planetBodies: [AshtakavargaBody] = [.sun, .moon, .mars, .mercury, .jupiter, .venus, .saturn]
    private static let ekadhipatyaOwnedSigns: [(Int, Int)] = [
        (4, 3), (4, 3), (0, 7), (2, 5), (8, 11), (1, 6), (9, 10),
    ]
    private static let rasimanaMultipliers = [7, 10, 8, 4, 10, 6, 7, 8, 9, 5, 11, 12]
    private static let grahamanaMultipliers = [5, 5, 8, 5, 10, 7, 5]
}
