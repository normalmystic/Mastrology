import Foundation

public enum ParashariAspectKind: String, CaseIterable, Sendable {
    case conjunction
    case full
    case threeQuarter
    case half
    case quarter

    public var strength: Double {
        switch self {
        case .conjunction, .full: return 1.0
        case .threeQuarter: return 0.75
        case .half: return 0.5
        case .quarter: return 0.25
        }
    }

    public var displayName: String {
        switch self {
        case .conjunction: return "conjunction"
        case .full: return "full aspect"
        case .threeQuarter: return "3/4 aspect"
        case .half: return "half aspect"
        case .quarter: return "quarter aspect"
        }
    }
}

public struct ParashariContact: Sendable {
    public let aspect: ParashariAspectKind
    public let orb: Degree
    public let source: Degree
    public let target: Degree

    public init(aspect: ParashariAspectKind, orb: Degree, source: Degree, target: Degree) {
        self.aspect = aspect
        self.orb = orb
        self.source = source
        self.target = target
    }

    public var isWithinDefaultOrb: Bool {
        orb.value <= ParashariAspect.defaultOrb.value
    }
}

public enum ParashariAspect {
    public static let defaultOrb = Degree(3.0)

    public static func aspectKind(from source: Degree, to target: Degree) -> ParashariAspectKind? {
        aspectKind(fromSign: source.toZodiacSignNumber(), toSign: target.toZodiacSignNumber())
    }

    public static func aspectKind(fromSign sourceSign: Int, toSign targetSign: Int) -> ParashariAspectKind? {
        let distance = inclusiveSignDistance(from: sourceSign, to: targetSign)
        switch distance {
        case 1: return .conjunction
        case 7: return .full
        case 4, 8: return .threeQuarter
        case 5, 9: return .half
        case 3, 10: return .quarter
        default: return nil
        }
    }

    public static func contact(
        from source: Degree,
        to target: Degree,
        orb allowedOrb: Degree = defaultOrb
    ) -> ParashariContact? {
        guard let aspect = aspectKind(from: source, to: target) else { return nil }
        let orb = degreesInSignOrb(source, target)
        guard orb.value <= allowedOrb.value else { return nil }
        return ParashariContact(aspect: aspect, orb: orb, source: source, target: target)
    }

    public static func degreesInSignOrb(_ lhs: Degree, _ rhs: Degree) -> Degree {
        let left = lhs.value - lhs.toZodiacSignBase()
        let right = rhs.value - rhs.toZodiacSignBase()
        return Degree(abs(left - right))
    }

    public static func inclusiveSignDistance(from sourceSign: Int, to targetSign: Int) -> Int {
        let source = DivisionalLongitude.normalizedSign(sourceSign)
        let target = DivisionalLongitude.normalizedSign(targetSign)
        var distance = target - source + 1
        if distance <= 0 { distance += 12 }
        return distance
    }
}
