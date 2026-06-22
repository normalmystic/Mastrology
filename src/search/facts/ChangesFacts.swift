// 'Changes' boundary predicates: a value crosses a boundary within the step window.
// A change is true at a moment when the value differs from the value one probe-window
// earlier (i.e. a boundary fell in the preceding interval). Analytic mode pinpoints the
// exact instant via the transit trackers; scan mode detects the crossing per step.

import Foundation

/// The default look-back window (seconds) used to detect a boundary crossing in scan mode.
public let defaultChangeWindow: Double = 3600

public enum PlanetChangeKind: String, Sendable {
    case sign
    case star
    case pada
}

/// `<planet> changes sign | star | pada`.
public struct PlanetChangesFact: SearchFact {
    public let body: GrahaId
    public let kind: PlanetChangeKind
    public let windowSeconds: Double

    public init(body: GrahaId, kind: PlanetChangeKind, windowSeconds: Double = defaultChangeWindow) {
        self.body = body
        self.kind = kind
        self.windowSeconds = windowSeconds
    }

    public var kindKey: String { "changes.planet.\(kind.rawValue)" }
    public var description: String { "\(body.rawValue) changes \(kind.rawValue)" }
    public var requirements: ChartRequirements { ChartRequirements(bodies: [body], needsSpeeds: true) }

    private func bucket(_ deg: Degree) -> Int? {
        switch kind {
        case .sign: return Int(deg.value / 30.0)
        case .star: return deg.toNakshatra27().Number
        case .pada: return deg.toNakshatra27Pada()
        }
    }

    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        guard let now = ctx.siderealLongitude(of: body, offsetSeconds: 0),
              let prev = ctx.siderealLongitude(of: body, offsetSeconds: -windowSeconds),
              let bNow = bucket(now), let bPrev = bucket(prev) else {
            return FactOutcome(matched: false, message: "", trace: FactTrace(predicate: "changes \(kind.rawValue)", matched: false))
        }
        let matched = bNow != bPrev
        let trace = FactTrace(subject: ctx.describe(body), predicate: "changes \(kind.rawValue)",
            expected: "\(kind.rawValue) boundary crossed", observed: matched ? "\(bPrev) → \(bNow)" : "no change",
            matched: matched, closeness: Closeness.binary(matched),
            explanation: matched ? "\(ctx.name(of: body)) crossed a \(kind.rawValue) boundary" : "\(ctx.name(of: body)) \(kind.rawValue) unchanged")
        return FactOutcome(matched: matched, message: matched ? "\(ctx.name(of: body)) changes \(kind.rawValue). " : "", trace: trace)
    }

    public func analyticPlan(_ ctx: SearchContext) -> AnalyticPlan? {
        if kind == .star, body == .moon { return .panchang(.nakshatra) }
        return nil
    }
}

public enum PanchangChangeKind: String, Sendable {
    case tithi
    case karana
    case yoga
}

/// `tithi | karana | yoga changes`.
public struct PanchangChangesFact: SearchFact {
    public let kind: PanchangChangeKind
    public let windowSeconds: Double

    public init(kind: PanchangChangeKind, windowSeconds: Double = defaultChangeWindow) {
        self.kind = kind
        self.windowSeconds = windowSeconds
    }

    public var kindKey: String { "changes.panchang.\(kind.rawValue)" }
    public var description: String { "\(kind.rawValue) changes" }
    public var requirements: ChartRequirements { ChartRequirements(bodies: [.sun, .moon], needsPanchang: true) }

    private func value(_ ctx: SearchContext, offset: Double) -> Int? {
        guard let sun = ctx.siderealLongitude(of: .sun, offsetSeconds: offset),
              let moon = ctx.siderealLongitude(of: .moon, offsetSeconds: offset) else { return nil }
        switch kind {
        case .tithi: return Tithi(sun: sun, moon: moon).number
        case .karana: return Karana(sun: sun, moon: moon).number
        case .yoga: return PanchangYoga(sun: sun, moon: moon).number
        }
    }

    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        guard let now = value(ctx, offset: 0), let prev = value(ctx, offset: -windowSeconds) else {
            return FactOutcome(matched: false, message: "", trace: FactTrace(predicate: "\(kind.rawValue) changes", matched: false))
        }
        let matched = now != prev
        let trace = FactTrace(subject: kind.rawValue.capitalized, predicate: "\(kind.rawValue) changes",
            expected: "\(kind.rawValue) boundary crossed", observed: matched ? "\(prev) → \(now)" : "no change",
            matched: matched, closeness: Closeness.binary(matched),
            explanation: matched ? "\(kind.rawValue) changed \(prev) → \(now)" : "\(kind.rawValue) unchanged")
        return FactOutcome(matched: matched, message: matched ? "\(kind.rawValue.capitalized) changes. " : "", trace: trace)
    }

    public func analyticPlan(_ ctx: SearchContext) -> AnalyticPlan? {
        switch kind {
        case .tithi: return .panchang(.tithi)
        case .karana: return .panchang(.karana)
        case .yoga: return .panchang(.yoga)
        }
    }
}

public enum DayDivisionChangeKind: String, Sendable {
    case horai
    case kala
}

/// `horai | kala changes` — sunrise-relative day-division boundary (sub-day scan; no analytic tracker).
public struct DayDivisionChangesFact: SearchFact {
    public let kind: DayDivisionChangeKind
    public let windowSeconds: Double

    public init(kind: DayDivisionChangeKind, windowSeconds: Double = defaultChangeWindow) {
        self.kind = kind
        self.windowSeconds = windowSeconds
    }

    public var kindKey: String { "changes.daydivision.\(kind.rawValue)" }
    public var description: String { "\(kind.rawValue) changes" }
    public var requirements: ChartRequirements { ChartRequirements(needsSunrise: true) }

    private func lord(_ ctx: SearchContext, offset: Double) -> GrahaId? {
        let probe = ctx.moment.addSeconds(offset)
        switch kind {
        case .horai: return Horai(moment: probe, context: ctx.calcContext).horaiLord
        case .kala: return Kaalam(moment: probe, context: ctx.calcContext).kalaLord
        }
    }

    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        guard let now = lord(ctx, offset: 0), let prev = lord(ctx, offset: -windowSeconds) else {
            return FactOutcome(matched: false, message: "", trace: FactTrace(predicate: "\(kind.rawValue) changes", matched: false))
        }
        let matched = now != prev
        let trace = FactTrace(subject: "\(kind.rawValue.capitalized) lord", predicate: "\(kind.rawValue) changes",
            expected: "\(kind.rawValue) ruler changed",
            observed: matched ? "\(ctx.name(of: prev)) → \(ctx.name(of: now))" : "no change",
            matched: matched, closeness: Closeness.binary(matched),
            explanation: matched ? "\(kind.rawValue) ruler changed" : "\(kind.rawValue) ruler unchanged")
        return FactOutcome(matched: matched, message: matched ? "\(kind.rawValue.capitalized) changes. " : "", trace: trace)
    }
}
