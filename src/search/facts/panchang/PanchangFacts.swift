// Panchang predicates: tithi / karana / yoga (Moon-Sun derived) and the sunrise-relative
// horai / kala / weekday / daytime facts.

import Foundation

/// `tithi N`.
public struct TithiFact: SearchFact {
    public let number: Int
    public init(number: Int) { self.number = number }
    public var factKind: FactKind { .panchangTithi }
    public var description: String { "tithi \(number)" }
    public var requirements: ChartRequirements {
        ChartRequirements(bodies: [.sun, .moon], needsPanchang: true)
    }
    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        guard let t = ctx.tithi() else { return FactOutcome(matched: false, message: "", trace: FactTrace(predicate: "tithi", matched: false)) }
        let matched = t.number == number
        let trace = FactTrace(subject: "Tithi \(t.number)", predicate: "tithi",
            expected: "\(number)", observed: "\(t.number)", matched: matched,
            closeness: closeness(ctx), explanation: "tithi \(t.number) (\(String(format: "%.1f", t.percentageLeft))%% left)")
        return FactOutcome(matched: matched, message: matched ? "Tithi is \(t.number). " : "", trace: trace)
    }
    public func closeness(_ ctx: SearchContext) -> Closeness? {
        guard let t = ctx.tithi(), t.number == number else { return Closeness.binary(false) }
        let span = 12.0
        return Closeness.fromCenterDepth(offset: span - t.offset, span: span, unit: .panchangFraction,
                                         explanation: "tithi \(String(format: "%.1f", t.percentageLeft))%% left")
    }
    public func analyticPlan(_ ctx: SearchContext) -> AnalyticPlan? { .panchang(.tithi) }
}

/// `karana N`.
public struct KaranaFact: SearchFact {
    public let number: Int
    public init(number: Int) { self.number = number }
    public var factKind: FactKind { .panchangKarana }
    public var description: String { "karana \(number)" }
    public var requirements: ChartRequirements {
        ChartRequirements(bodies: [.sun, .moon], needsPanchang: true)
    }
    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        guard let k = ctx.karana() else { return FactOutcome(matched: false, message: "", trace: FactTrace(predicate: "karana", matched: false)) }
        let matched = k.number == number
        let trace = FactTrace(subject: "Karana \(k.number)", predicate: "karana",
            expected: "\(number)", observed: "\(k.number)", matched: matched,
            closeness: closeness(ctx), explanation: "karana \(k.number)")
        return FactOutcome(matched: matched, message: matched ? "Karana is \(k.number). " : "", trace: trace)
    }
    public func closeness(_ ctx: SearchContext) -> Closeness? {
        guard let k = ctx.karana(), k.number == number else { return Closeness.binary(false) }
        let span = 6.0
        return Closeness.fromCenterDepth(offset: span - k.offset, span: span, unit: .panchangFraction,
                                         explanation: "karana \(String(format: "%.1f", k.percentageLeft))%% left")
    }
    public func analyticPlan(_ ctx: SearchContext) -> AnalyticPlan? { .panchang(.karana) }
}

/// `yoga N`.
public struct YogaFact: SearchFact {
    public let number: Int
    public init(number: Int) { self.number = number }
    public var factKind: FactKind { .panchangYoga }
    public var description: String { "yoga \(number)" }
    public var requirements: ChartRequirements {
        ChartRequirements(bodies: [.sun, .moon], needsPanchang: true)
    }
    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        guard let y = ctx.yoga() else { return FactOutcome(matched: false, message: "", trace: FactTrace(predicate: "yoga", matched: false)) }
        let matched = y.number == number
        let trace = FactTrace(subject: "Yoga \(y.number)", predicate: "yoga",
            expected: "\(number)", observed: "\(y.number)", matched: matched,
            closeness: closeness(ctx), explanation: "yoga \(y.number)")
        return FactOutcome(matched: matched, message: matched ? "Yoga is \(y.number). " : "", trace: trace)
    }
    public func closeness(_ ctx: SearchContext) -> Closeness? {
        guard let y = ctx.yoga(), y.number == number else { return Closeness.binary(false) }
        let span = 360.0 / 27.0
        return Closeness.fromCenterDepth(offset: span - y.offset, span: span, unit: .panchangFraction,
                                         explanation: "yoga \(String(format: "%.1f", y.percentageLeft))%% left")
    }
    public func analyticPlan(_ ctx: SearchContext) -> AnalyticPlan? { .panchang(.yoga) }
}

/// `horai <planet>` — the planetary hour ruler.
public struct HoraiFact: SearchFact {
    public let lord: GrahaId
    public init(lord: GrahaId) { self.lord = lord }
    public var factKind: FactKind { .panchangHorai }
    public var description: String { "horai \(lord.rawValue)" }
    public var requirements: ChartRequirements { ChartRequirements(needsSunrise: true) }
    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        let actual = Horai(moment: ctx.moment, context: ctx.calcContext).horaiLord
        let matched = actual == lord
        let trace = FactTrace(subject: "Horai lord", predicate: "horai",
            expected: ctx.name(of: lord), observed: actual.map { ctx.name(of: $0) } ?? "—",
            matched: matched, closeness: Closeness.binary(matched),
            explanation: "horai lord is \(actual.map { ctx.name(of: $0) } ?? "unknown")")
        return FactOutcome(matched: matched, message: matched ? "Horai lord is \(ctx.name(of: lord)). " : "", trace: trace)
    }
}

/// `kala <planet>` — the kaala (eighth-of-day) ruler.
public struct KalaFact: SearchFact {
    public let lord: GrahaId
    public init(lord: GrahaId) { self.lord = lord }
    public var factKind: FactKind { .panchangKala }
    public var description: String { "kala \(lord.rawValue)" }
    public var requirements: ChartRequirements { ChartRequirements(needsSunrise: true) }
    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        let actual = Kaalam(moment: ctx.moment, context: ctx.calcContext).kalaLord
        let matched = actual == lord
        let trace = FactTrace(subject: "Kala lord", predicate: "kala",
            expected: ctx.name(of: lord), observed: actual.map { ctx.name(of: $0) } ?? "—",
            matched: matched, closeness: Closeness.binary(matched),
            explanation: "kala lord is \(actual.map { ctx.name(of: $0) } ?? "unknown")")
        return FactOutcome(matched: matched, message: matched ? "Kala lord is \(ctx.name(of: lord)). " : "", trace: trace)
    }
}

/// `day <weekday>`.
public struct WeekdayFact: SearchFact {
    public let weekdayRaw: Int
    public init(weekdayRaw: Int) { self.weekdayRaw = weekdayRaw }
    public var factKind: FactKind { .panchangDay }
    public var description: String { "day \(weekdayRaw)" }
    public var requirements: ChartRequirements { ChartRequirements(needsSunrise: true) }
    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        let wday = SunTime(moment: ctx.moment, context: ctx.calcContext).wday
        let matched = wday.rawValue == weekdayRaw
        let expected = Weekday(rawValue: weekdayRaw).map { "\($0)" } ?? "\(weekdayRaw)"
        let trace = FactTrace(subject: "Weekday", predicate: "day",
            expected: expected, observed: "\(wday)", matched: matched,
            closeness: Closeness.binary(matched), explanation: "weekday is \(wday)")
        return FactOutcome(matched: matched, message: matched ? "Day is \(wday). " : "", trace: trace)
    }
}

/// `daytime day | night`.
public struct DaytimeFact: SearchFact {
    public let isDay: Bool
    public init(isDay: Bool) { self.isDay = isDay }
    public var factKind: FactKind { .panchangDaytime }
    public var description: String { "daytime \(isDay ? "day" : "night")" }
    public var requirements: ChartRequirements { ChartRequirements(needsSunrise: true) }
    public func evaluate(_ ctx: SearchContext) -> FactOutcome {
        let actualDay = SunTime(moment: ctx.moment, context: ctx.calcContext).isDayTime()
        let matched = actualDay == isDay
        let trace = FactTrace(subject: "Day/night", predicate: "daytime",
            expected: isDay ? "day" : "night", observed: actualDay ? "day" : "night",
            matched: matched, closeness: Closeness.binary(matched),
            explanation: actualDay ? "it is daytime" : "it is nighttime")
        return FactOutcome(matched: matched, message: matched ? "It is \(isDay ? "day" : "night")time. " : "", trace: trace)
    }
}
