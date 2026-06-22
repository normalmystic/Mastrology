import Foundation

// Western-style degree aspects. Orb tables and directed detection follow the KP
// lookup; symmetric detection with a uniform orb is also available.

/// A detected geometric aspect between two bodies.
public struct DegreeAspect: Equatable, Hashable, Codable, Sendable {

    public let kind: Kind
 /// Degrees from exactness (positive = separating past the target angle).
    public let remainder: Double

 /// Aspect kind keyed by its target separation in degrees.
    public enum Kind: Int, CaseIterable, Codable, Sendable {
        case unknown = -1
 /// Conjunction checked at exactly 0° orb.
        case exact = -2
        case conjunction = 0
        case semiSextile = 30
        case semiQuintile = 36
        case semiSquare = 45

		/// A 60° alignment.
        case sextile = 60
        case quintile = 72
        case square = 90
        case tredecile = 108

		/// A 90° alignment.
        case trine = 120
        case sesquare = 135
        case biQuintile = 144
        case quincunx = 150

		/// An 180° alignment.
        case opposition = 180

        public var separation: Int { rawValue }

        public var isMajor: Bool { Self.major.contains(self) }

 /// All kinds with a positive target separation (excludes `unknown` and `exact`).
        public static var detectable: [Kind] {
            allCases.filter { $0.rawValue >= 0 }.sorted { $0.rawValue < $1.rawValue }
        }
 
       func distance(from separation: Double) -> Double {
            abs(separation - Double(rawValue))
        }

        var effectiveTargetSeparation: Int {
            self == .exact ? Kind.conjunction.rawValue : rawValue
        }

        func matches(directedSeparation: Int, orb: Int) -> Bool {
            let target = effectiveTargetSeparation
            return (directedSeparation <= (target + orb)) && (directedSeparation >= (target - orb))
        }

        func directedRemainder(from directedSeparation: Int) -> Double {
            round((Double(directedSeparation) - Double(effectiveTargetSeparation)) * 100) / 100
        }

		public static let all = detectable
        public static let major: [Kind] = [.conjunction, .semiSquare, .sextile, .square, .trine, .sesquare, .opposition]
        public static let minor: [Kind] = [.semiSextile, .semiQuintile, .quintile, .tredecile, .biQuintile, .quincunx]
        public static let affliction: [Kind] = [.semiSquare, .square, .sesquare, .opposition]

    }

    public static let all = Kind.all
    public static let major = Kind.major
    public static let minor = Kind.minor
    public static let affliction = Kind.affliction

 /// Permitted orb in whole degrees for `kind`, widened when a luminary is involved.
    public static func orb(for kind: Kind, luminaryInvolved: Bool) -> Int {
        switch kind {
        case .conjunction: return 8
        case .exact: return 0
        case .semiSextile: return luminaryInvolved ? 5 : 2
        case .semiQuintile: return luminaryInvolved ? 2 : 1
        case .semiSquare: return luminaryInvolved ? 5 : 4
        case .sextile: return 8
        case .quintile: return 2
        case .square: return luminaryInvolved ? 10 : 8
        case .trine: return luminaryInvolved ? 10 : 8
        case .tredecile: return 3
        case .sesquare: return luminaryInvolved ? 5 : 3
        case .biQuintile: return luminaryInvolved ? 3 : 2
        case .quincunx: return luminaryInvolved ? 5 : 3
        case .opposition: return luminaryInvolved ? 10 : 8
        case .unknown: return 0
        }
    }

 /// Directed aspect from `longitude1` toward `longitude2` for a specific `kind`,
 /// using KP orb tables. Returns `nil` when outside the permitted orb.
    public static func directed(
        from longitude1: Degree,
        to longitude2: Degree,
        kind: Kind,
        luminaryInvolved: Bool
    ) -> DegreeAspect? {
        let permittedOrb = orb(for: kind, luminaryInvolved: luminaryInvolved)

        let directedSeparation = Int(longitude1.sub(longitude2).value)
        guard kind.matches(directedSeparation: directedSeparation, orb: permittedOrb) else { return nil }
        return DegreeAspect(
            kind: kind,
            remainder: kind.directedRemainder(from: directedSeparation)
        )
    }

    public init(kind: Kind, remainder: Double) {
        self.kind = kind
        self.remainder = remainder
    }

    public func name(in context: DisplayContext) -> String {
        AspectNames.name(kind: kind, context: context)
    }

 /// Creates an optional `Aspect`. If there is no aspect within the orb, then this initializer will return `nil`.
 /// - Parameters:
 /// - pair: The two bodies to compare.
 /// - date: The date of the alignment.
 /// - orb: The number of degrees allowed for the aspect to differ from exactness.
    public init?<T, U>(siderealPair pair: BodyPair<T, U>, date: Date, orb: Double = 10.0) where T: CelestialBody, U: CelestialBody {
        let degreeA = pair.a.sidereal.longitude.value
        let degreeB = pair.b.sidereal.longitude.value
        self.init(a: degreeA, b: degreeB, orb: orb)
    }

    public init?(a: Degree, b: Degree, orb: Double) {
        self.init(a: a.value, b: b.value, orb: orb)
    }

    public init?(a: any CelestialBody, b: any CelestialBody, orb: Double) {
        self.init(a: a.sidereal.longitude.value, b: b.sidereal.longitude.value, orb: orb)
    }

 /// Creates an optional `Aspect` between two degrees using symmetric separation.
	/// - Parameters:
 /// - a: The first degree in the pair.
 /// - b: The second degree in the pair.
 /// - orb: The number of degrees allowed for the aspect to differ from exactness.
 /// If there is no aspect within the orb, then this initializer will return `nil`.
    public init?(a: Double, b: Double, orb: Double) {
        let separation = Self.symmetricSeparation(between: a, and: b)
        guard let kind = Kind.detectable
            .filter({ $0.distance(from: separation) <= orb })
            .min(by: { $0.distance(from: separation) < $1.distance(from: separation) })
        else { return nil }

        let remainder = round((separation - Double(kind.rawValue)) * 100) / 100
        self.init(kind: kind, remainder: remainder)
    }

    private static func symmetricSeparation(between a: Double, and b: Double) -> Double {
        let diff = abs(b - a)
        return diff >= 180 ? abs(diff - 360) : diff
    }
}
