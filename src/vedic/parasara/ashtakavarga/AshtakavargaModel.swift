import Foundation

// Typed domain models for Ashtakavarga bindu counts and matrices.
// These replace the primitive-array return types ([[Int]], [Int], [[Bool]])
// with self-documenting structs while preserving golden-parity via projection
// helpers (asArray, asMatrix).

// MARK: - Bindu Counts

public struct BinduCounts: Equatable, Sendable {
    public let counts: [Int]

    public init(_ array: [Int]) {
        self.counts = array
    }

    public var asArray: [Int] { counts }

    public subscript(_ sign: ZodiacSign.Name) -> Int {
        counts[sign.rawValue - 1]
    }

    public subscript(_ index: Int) -> Int {
        index < counts.count ? counts[index] : 0
    }

    public func reduce(_ initial: Int, _ next: (Int, Int) -> Int) -> Int {
        counts.reduce(initial, next)
    }

    public func enumerated() -> EnumeratedSequence<[Int]> {
        counts.enumerated()
    }

    public var count: Int { counts.count }

    public static func == (lhs: BinduCounts, rhs: [Int]) -> Bool {
        lhs.counts == rhs
    }

    public static func == (lhs: [Int], rhs: BinduCounts) -> Bool {
        lhs == rhs.counts
    }
}

// MARK: - Bindu Bools

public struct BinduBools: Equatable, Sendable {
    public let values: [Bool]

    public init(_ array: [Bool]) {
        self.values = array
    }

    public var asArray: [Bool] { values }

    public subscript(_ sign: ZodiacSign.Name) -> Bool {
        values[sign.rawValue - 1]
    }

    public subscript(_ index: Int) -> Bool {
        index < values.count ? values[index] : false
    }

    public var count: Int { values.count }
}

// MARK: - BAV (Bhinnashtakavarga)

public struct BAV: Equatable, Sendable {
    public let contributor: AshtakavargaBody
    public let counts: BinduCounts

    public init(contributor: AshtakavargaBody, counts: BinduCounts) {
        self.contributor = contributor
        self.counts = counts
    }

    public var asArray: [Int] { counts.asArray }

    public subscript(_ index: Int) -> Int {
        counts[index]
    }

    public subscript(_ sign: ZodiacSign.Name) -> Int {
        counts[sign]
    }

    public func reduce(_ initial: Int, _ next: (Int, Int) -> Int) -> Int {
        counts.reduce(initial, next)
    }

    public func enumerated() -> EnumeratedSequence<[Int]> {
        counts.enumerated()
    }

    public static func == (lhs: BAV, rhs: [Int]) -> Bool {
        lhs.counts == rhs
    }

    public static func == (lhs: [Int], rhs: BAV) -> Bool {
        lhs == rhs.counts
    }
}

// MARK: - SAV (Sarvashtakavarga)

public struct SAV: Equatable, Sendable {
    public let counts: BinduCounts

    public init(_ counts: BinduCounts) {
        self.counts = counts
    }

    public init(_ array: [Int]) {
        self.counts = BinduCounts(array)
    }

    public var asArray: [Int] { counts.asArray }

    public func reduce(_ initial: Int, _ next: (Int, Int) -> Int) -> Int {
        counts.reduce(initial, next)
    }

    public static func == (lhs: SAV, rhs: [Int]) -> Bool {
        lhs.counts == rhs
    }

    public static func == (lhs: [Int], rhs: SAV) -> Bool {
        lhs == rhs.counts
    }
}

// MARK: - PAV (Prastara Ashtakavarga)

public struct PAV: Equatable, Sendable {
    public let contributor: AshtakavargaBody
    public let rows: [AshtakavargaBody: BinduBools]

    public init(contributor: AshtakavargaBody, rows: [AshtakavargaBody: BinduBools]) {
        self.contributor = contributor
        self.rows = rows
    }

    public var asMatrix: [[Bool]] {
        Ashtakavarga.bodies.map { body in
            rows[body]?.asArray ?? Array(repeating: false, count: 12)
        }
    }

    public var count: Int { rows.count }
}

// MARK: - Sodhita BAV

public struct SodhitaBAV: Equatable, Sendable {
    public let rows: [BAV]

    public init(rows: [BAV]) {
        self.rows = rows
    }

    public var asMatrix: [[Int]] {
        rows.map(\.asArray)
    }

    public var count: Int { rows.count }

    public subscript(_ index: Int) -> [Int] {
        index < rows.count ? rows[index].asArray : []
    }

    public func allSatisfy(_ predicate: ([Int]) -> Bool) -> Bool {
        asMatrix.allSatisfy(predicate)
    }
}
