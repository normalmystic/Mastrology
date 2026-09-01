import Foundation

public struct StationaryAnchorFinder: Sendable {
    public let context: any Context

    public init(context: any Context) {
        self.context = context
    }

    public func next(body: GrahaId, from start: Moment) -> AnchorMoment? {
        guard body != .unknown, body != .lagna else { return nil }
        var scrubber = PlanetMotionScrubber(searchBody: body, context: context)
        let seed = context.siderealEphemeris.julianDayUT(start)
        let result = scrubber.moveNext(from: seed)
        let foundMoment = context.siderealEphemeris.momentFromJulianDay(result.foundUT, at: context.place)
        let longitude = EphemerisSearch.bodyState(context: context)(body, result.foundUT).longitude
        return AnchorMoment(
            kind: .stationary,
            bodies: [body],
            foundUT: result.foundUT,
            foundMoment: foundMoment,
            rasiLongitudes: [body: longitude],
            note: result.becomesDirect ? "becomes direct" : "becomes retrograde"
        )
    }
}

public enum CandidatePairPolicy: Sendable {
    case explicit([(GrahaId, GrahaId)])
    case all
    case prioritised(EventType?)

    public func pairs() -> [(GrahaId, GrahaId)] {
        switch self {
        case .explicit(let pairs):
            return pairs
        case .all:
            return Self.allPairs()
        case .prioritised:
            let slow: Set<GrahaId> = [.saturn, .jupiter, .rahu, .kethu]
            return Self.allPairs().sorted { lhs, rhs in
                let leftSlow = slow.contains(lhs.0) || slow.contains(lhs.1)
                let rightSlow = slow.contains(rhs.0) || slow.contains(rhs.1)
                if leftSlow != rightSlow { return leftSlow && !rightSlow }
                return "\(lhs.0.rawValue)-\(lhs.1.rawValue)" < "\(rhs.0.rawValue)-\(rhs.1.rawValue)"
            }
        }
    }

    private static func allPairs() -> [(GrahaId, GrahaId)] {
        let bodies: [GrahaId] = [.sun, .moon, .mars, .mercury, .jupiter, .venus, .saturn, .rahu, .kethu]
        var pairs: [(GrahaId, GrahaId)] = []
        for i in bodies.indices {
            for j in bodies.indices where j > i {
                pairs.append((bodies[i], bodies[j]))
            }
        }
        return pairs
    }
}

public struct MutualAspectAnchorFinder: Sendable {
    public let context: any Context
    public let pairPolicy: CandidatePairPolicy
    public let targetKinds: [AnchorKind]

    public init(
        context: any Context,
        pairPolicy: CandidatePairPolicy = .prioritised(nil),
        targetKinds: [AnchorKind] = [.conjunction, .trine120, .opposition180, .trine240]
    ) {
        self.context = context
        self.pairPolicy = pairPolicy
        self.targetKinds = targetKinds
    }

    public func anchors(from start: Moment, to end: Moment? = nil) -> [AnchorMoment] {
        let startUT = context.siderealEphemeris.julianDayUT(start)
        let endUT = end.map { context.siderealEphemeris.julianDayUT($0) }
        var anchors: [AnchorMoment] = []

        for pair in pairPolicy.pairs() {
            for kind in targetKinds {
                guard let target = kind.targetSeparation else { continue }
                var scrubber = MutualAspectScrubber(
                    bodyA: pair.0,
                    bodyB: pair.1,
                    targetSeparation: target,
                    context: context
                )
                let result = scrubber.moveNext(from: startUT)
                if let endUT, result.foundUT > endUT { continue }
                let foundMoment = context.siderealEphemeris.momentFromJulianDay(result.foundUT, at: context.place)
                anchors.append(AnchorMoment(
                    kind: kind,
                    bodies: [result.bodyA, result.bodyB],
                    foundUT: result.foundUT,
                    foundMoment: foundMoment,
                    rasiLongitudes: [
                        result.bodyA: result.bodyALongitude,
                        result.bodyB: result.bodyBLongitude,
                    ]
                ))
            }
        }

        return anchors.sorted { $0.foundUT < $1.foundUT }
    }
}

public struct EclipseAnchorFinder: Sendable {
    public let context: any Context
    public let eclipseType: TransitEclipseType

    public init(context: any Context, eclipseType: TransitEclipseType = .globalSolarEclipse) {
        self.context = context
        self.eclipseType = eclipseType
    }

    public func next(from start: Moment) -> AnchorMoment {
        var finder = EclipseFinder(eclipseType: eclipseType, context: context)
        let result = finder.moveNext(from: start)
        let moment = result.foundMoment ?? context.siderealEphemeris.momentFromJulianDay(result.foundUT, at: context.place)
        let kind: AnchorKind
        switch eclipseType {
        case .localSolarEclipse, .globalSolarEclipse:
            kind = .solarEclipse
        case .localLunarEclipse, .globalLunarEclipse:
            kind = .lunarEclipse
        }
        return AnchorMoment(
            kind: kind,
            bodies: kind == .solarEclipse ? [.sun, .moon] : [.moon],
            foundUT: result.foundUT,
            foundMoment: moment,
            note: result.data.name
        )
    }
}
