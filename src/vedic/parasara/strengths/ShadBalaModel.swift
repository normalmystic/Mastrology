import Foundation

// Typed domain models for ShadBala and related strength calculations.
// These replace the primitive-array return types ([[Double]], [Int: Double], etc.)
// with self-documenting structs while preserving golden-parity via projection
// helpers (asMatrix, asDoubleArray, asObject, asIntMatrix).

// MARK: - Sthana Bala

public struct SthanaBalaComponents: Sendable, Equatable {
    public let uccha: Double
    public let sapthavargaja: Double
    public let ojaYugma: Double
    public let kendra: Double
    public let drekkana: Double
    public let total: Double

    public init(uccha: Double, sapthavargaja: Double, ojaYugma: Double,
                kendra: Double, drekkana: Double, total: Double) {
        self.uccha = uccha
        self.sapthavargaja = sapthavargaja
        self.ojaYugma = ojaYugma
        self.kendra = kendra
        self.drekkana = drekkana
        self.total = total
    }
}

// MARK: - Kaala Bala

public struct KaalaBalaComponents: Sendable, Equatable {
    public let nathonnatha: Double
    public let paksha: Double
    public let tribhaga: Double
    public let abda: Double
    public let masa: Double
    public let vara: Double
    public let hora: Double
    public let ayana: Double?
    public let yuddha: Double?
    public let total: Double

    public init(nathonnatha: Double, paksha: Double, tribhaga: Double,
                abda: Double, masa: Double, vara: Double, hora: Double,
                ayana: Double?, yuddha: Double?, total: Double) {
        self.nathonnatha = nathonnatha
        self.paksha = paksha
        self.tribhaga = tribhaga
        self.abda = abda
        self.masa = masa
        self.vara = vara
        self.hora = hora
        self.ayana = ayana
        self.yuddha = yuddha
        self.total = total
    }
}

// MARK: - Graha ShadBala

public struct GrahaShadBala: Sendable, Equatable {
    public let graha: GrahaId
    public let sthana: SthanaBalaComponents
    public let kaala: KaalaBalaComponents
    public let dig: Double
    public let cheshta: Double
    public let naisargika: Double
    public let drik: Double
    public let totalVirupas: Double
    public let rupas: Double
    public let requiredRupas: Double
    public let requiredRatio: Double

    public init(graha: GrahaId, sthana: SthanaBalaComponents, kaala: KaalaBalaComponents,
                dig: Double, cheshta: Double, naisargika: Double, drik: Double,
                totalVirupas: Double, rupas: Double, requiredRupas: Double, requiredRatio: Double) {
        self.graha = graha
        self.sthana = sthana
        self.kaala = kaala
        self.dig = dig
        self.cheshta = cheshta
        self.naisargika = naisargika
        self.drik = drik
        self.totalVirupas = totalVirupas
        self.rupas = rupas
        self.requiredRupas = requiredRupas
        self.requiredRatio = requiredRatio
    }
}

// MARK: - ShadBala Result

public struct ShadBalaResult: Sendable, Equatable {
    public let entries: [GrahaShadBala]

    public init(entries: [GrahaShadBala]) {
        self.entries = entries
    }

    public subscript(_ graha: GrahaId) -> GrahaShadBala? {
        entries.first { $0.graha == graha }
    }

    /// Golden-parity projection: 9 rows × 7 columns matching the original `[[Double]]` format.
    /// Rows: sthana, kaala, dig, cheshta, naisargika, drik, totalVirupas, rupas, requiredRatio.
    public var asMatrix: [[Double]] {
        [
            entries.map(\.sthana.total),
            entries.map(\.kaala.total),
            entries.map(\.dig),
            entries.map(\.cheshta),
            entries.map(\.naisargika),
            entries.map(\.drik),
            entries.map(\.totalVirupas),
            entries.map(\.rupas),
            entries.map(\.requiredRatio),
        ]
    }
}

// MARK: - Bhava Bala

public struct HouseBhavaBala: Sendable, Equatable {
    public let house: ZodiacHouse
    public let adhipathi: Double
    public let dig: Double
    public let drik: Double
    public let totalVirupas: Double
    public let rupas: Double
    public let requiredRatio: Double

    public init(house: ZodiacHouse, adhipathi: Double, dig: Double, drik: Double,
                totalVirupas: Double, rupas: Double, requiredRatio: Double) {
        self.house = house
        self.adhipathi = adhipathi
        self.dig = dig
        self.drik = drik
        self.totalVirupas = totalVirupas
        self.rupas = rupas
        self.requiredRatio = requiredRatio
    }
}

public struct BhavaBalaResult: Sendable, Equatable {
    public let houses: [HouseBhavaBala]

    public init(houses: [HouseBhavaBala]) {
        self.houses = houses
    }

    public subscript(_ houseNo: Int) -> HouseBhavaBala? {
        houses.first { $0.house.houseNo == houseNo }
    }

    /// Golden-parity projection: 3 rows × 12 columns matching the original `[[Double]]` format.
    /// Rows: totalVirupas, rupas, requiredRatio.
    public var asMatrix: [[Double]] {
        [
            houses.map(\.totalVirupas),
            houses.map(\.rupas),
            houses.map(\.requiredRatio),
        ]
    }
}

// MARK: - Bhava Drishti Bala

public struct BhavaDrishtiBalaResult: Sendable, Equatable {
    public let perHouse: [Int: Double]

    public init(perHouse: [Int: Double]) {
        self.perHouse = perHouse
    }

    /// Golden-parity projection: 12-element array (house 1…12 order).
    public var asDoubleArray: [Double] {
        (1...12).map { perHouse[$0] ?? 0 }
    }
}

// MARK: - Bhaava Madhyas

public struct BhaavaMadhyas: Sendable, Equatable {
    public let houseSystem: HouseSystem
    public let midpoints: [Degree]

    public init(houseSystem: HouseSystem, midpoints: [Degree]) {
        self.houseSystem = houseSystem
        self.midpoints = midpoints
    }

    /// Golden-parity projection: 12-element array of raw longitude values.
    public var asDoubleArray: [Double] {
        midpoints.map(\.value)
    }
}

// MARK: - Aspect Relationship Table

public struct AspectRelationshipTable: Sendable, Equatable {
    public let values: [GrahaId: [GrahaId: Double]]
    public let pvr: Bool
    private let grahaOrder: [GrahaId]

    public init(values: [GrahaId: [GrahaId: Double]], pvr: Bool, grahaOrder: [GrahaId]) {
        self.values = values
        self.pvr = pvr
        self.grahaOrder = grahaOrder
    }

    public subscript(_ aspecting: GrahaId, _ aspected: GrahaId) -> Double {
        values[aspecting]?[aspected] ?? 0
    }

    /// Golden-parity projection for the non-PVR table: 9×9 matrix of Double values.
    public var asMatrix: [[Double]] {
        grahaOrder.map { aspecting in
            grahaOrder.map { aspected in
                self[aspecting, aspected]
            }
        }
    }

    /// Golden-parity projection for the PVR table: 9×9 matrix of Int values.
    public var asIntMatrix: [[Int]] {
        grahaOrder.map { aspecting in
            grahaOrder.map { aspected in
                Int(self[aspecting, aspected])
            }
        }
    }
}

// MARK: - Pancha Vargeeya Bala

public struct PanchaVargeeyaComponents: Sendable, Equatable {
    public let kshetra: Double
    public let uccha: Double
    public let hadda: Double
    public let drekkana: Double
    public let navamsa: Double
    public let total: Double

    public init(kshetra: Double, uccha: Double, hadda: Double,
                drekkana: Double, navamsa: Double, total: Double) {
        self.kshetra = kshetra
        self.uccha = uccha
        self.hadda = hadda
        self.drekkana = drekkana
        self.navamsa = navamsa
        self.total = total
    }
}

public struct PanchaVargeeyaBalaResult: Sendable, Equatable {
    public let perGraha: [GrahaId: PanchaVargeeyaComponents]

    public init(perGraha: [GrahaId: PanchaVargeeyaComponents]) {
        self.perGraha = perGraha
    }

    public subscript(_ graha: GrahaId) -> PanchaVargeeyaComponents? {
        perGraha[graha]
    }

    /// Golden-parity projection: [Int: Double] keyed by planet index (0…6).
    public var asObject: [Int: Double] {
        Dictionary(uniqueKeysWithValues: perGraha.compactMap { graha, comps in
            guard let index = graha.grahaIndex else { return nil }
            return (index, comps.total)
        })
    }
}

// MARK: - Dwadhasa Vargeeya Bala

public struct DwadhasaVargeeyaBalaResult: Sendable, Equatable {
    public let perGraha: [GrahaId: Int]

    public init(perGraha: [GrahaId: Int]) {
        self.perGraha = perGraha
    }

    public subscript(_ graha: GrahaId) -> Int? {
        perGraha[graha]
    }

    /// Golden-parity projection: [Int: Int] keyed by planet index (0…6).
    public var asObject: [Int: Int] {
        Dictionary(uniqueKeysWithValues: perGraha.compactMap { graha, count in
            guard let index = graha.grahaIndex else { return nil }
            return (index, count)
        })
    }
}

// MARK: - Harsha Bala

public struct HarshaBalaResult: Sendable, Equatable {
    public let perGraha: [GrahaId: Double]

    public init(perGraha: [GrahaId: Double]) {
        self.perGraha = perGraha
    }

    public subscript(_ graha: GrahaId) -> Double? {
        perGraha[graha]
    }

    /// Golden-parity projection: [Int: Double] keyed by planet index (0…6).
    public var asObject: [Int: Double] {
        Dictionary(uniqueKeysWithValues: perGraha.compactMap { graha, score in
            guard let index = graha.grahaIndex else { return nil }
            return (index, score)
        })
    }
}

// MARK: - Sapthavargaja Bala

public struct SapthavargajaBalaResult: Sendable, Equatable {
    public let perGraha: [GrahaId: Double]

    public init(perGraha: [GrahaId: Double]) {
        self.perGraha = perGraha
    }

    public subscript(_ graha: GrahaId) -> Double? {
        perGraha[graha]
    }

    /// Golden-parity projection: [Int: Double] keyed by planet index (0…6).
    public var asObject: [Int: Double] {
        Dictionary(uniqueKeysWithValues: perGraha.compactMap { graha, score in
            guard let index = graha.grahaIndex else { return nil }
            return (index, score)
        })
    }
}
