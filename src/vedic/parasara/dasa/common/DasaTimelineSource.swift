import Foundation

public protocol DasaTimelineSourceContext {
    var h: Horoscope { get }
    var definition: any DasaDefinition { get }
    func timelineEntries() throws -> [any DasaTimelineEntry]
}

public extension DasaTimelineSourceContext where Self: DasaDefinitionProvider {
    var definition: any DasaDefinition { Self.definitions[0] }
}

public extension DasaTimelineSourceContext {
    var dasaOptions: VedicCalculationOptions.DasaCalcOptions {
        (h.ctx.calcOptions as? VedicCalculationOptions)?.Dasa
            ?? VedicCalculationOptions.DasaCalcOptions()
    }
}

public protocol GrahaDasaTimelineSource: DasaTimelineSourceContext {
    func grahaPeriods() throws -> [GrahaDasaPeriod]
}

public protocol RasiDasaTimelineSource: DasaTimelineSourceContext {
    func rasiPeriods() throws -> [RasiDasaPeriod]
}

public protocol KarakaDasaTimelineSource: DasaTimelineSourceContext {
    func karakaPeriods() throws -> [TupleDasaPeriod]
}

public protocol NakshatraLordDasaTimelineSource: DasaTimelineSourceContext {
    func nakshatraPeriods() throws -> [NakshatraLordDasaPeriod]
}

public protocol NamedDasaTimelineSource: DasaTimelineSourceContext {
    func namedPeriods() throws -> [NamedDasaPeriod]
}

public protocol TupleDasaTimelineSource: DasaTimelineSourceContext {
    func tuplePeriods() throws -> [TupleDasaPeriod]
}

public protocol MixedDasaTimelineSource: DasaTimelineSourceContext {
    func mixedPeriods() throws -> [MixedDasaPeriod]
}

extension GrahaDasaTimelineSource {
    func grahaTimelineEntries() throws -> [any DasaTimelineEntry] {
        let options = dasaOptions
        return try grahaPeriods().map { period in
            GrahaDasaTimeEntry(
                parentDasa: definition.id,
                grahas: period.lords,
                startOffset: period.startOffset,
                durationYears: period.durationYears,
                level: period.level,
                sourceStart: dasaSourceStart(for: period, horoscope: h, options: options)
            )
        }
    }

    public func timelineEntries() throws -> [any DasaTimelineEntry] {
        try grahaTimelineEntries()
    }
}

extension RasiDasaTimelineSource {
    func rasiTimelineEntries() throws -> [any DasaTimelineEntry] {
        let options = dasaOptions
        return try rasiPeriods().map { period in
            RasiDasaTimeEntry(
                parentDasa: definition.id,
                signs: period.lords,
                startOffset: period.startOffset,
                durationYears: period.durationYears,
                level: period.level,
                sourceStart: dasaSourceStart(for: period, horoscope: h, options: options)
            )
        }
    }

    public func timelineEntries() throws -> [any DasaTimelineEntry] {
        try rasiTimelineEntries()
    }
}

extension KarakaDasaTimelineSource {
    public func timelineEntries() throws -> [any DasaTimelineEntry] {
        let options = dasaOptions
        return try karakaPeriods().map { period in
            TupleDasaTimeEntry(
                parentDasa: definition.id,
                tuples: period.lords,
                startOffset: period.startOffset,
                durationYears: period.durationYears,
                level: period.level,
                sourceStart: dasaSourceStart(for: period, horoscope: h, options: options)
            )
        }
    }
}

extension NakshatraLordDasaTimelineSource {
    public func timelineEntries() throws -> [any DasaTimelineEntry] {
        let options = dasaOptions
        return try nakshatraPeriods().map { period in
            NakshatraLordDasaTimeEntry(
                parentDasa: definition.id,
                nakshatras: period.lords,
                startOffset: period.startOffset,
                durationYears: period.durationYears,
                level: period.level,
                sourceStart: dasaSourceStart(for: period, horoscope: h, options: options)
            )
        }
    }
}

extension NamedDasaTimelineSource {
    public func timelineEntries() throws -> [any DasaTimelineEntry] {
        let options = dasaOptions
        return try namedPeriods().map { period in
            KarakaDasaTimeEntry(
                parentDasa: definition.id,
                karakas: period.lords,
                startOffset: period.startOffset,
                durationYears: period.durationYears,
                level: period.level,
                sourceStart: dasaSourceStart(for: period, horoscope: h, options: options)
            )
        }
    }
}

extension TupleDasaTimelineSource {
    public func timelineEntries() throws -> [any DasaTimelineEntry] {
        let options = dasaOptions
        return try tuplePeriods().map { period in
            TupleDasaTimeEntry(
                parentDasa: definition.id,
                tuples: period.lords,
                startOffset: period.startOffset,
                durationYears: period.durationYears,
                level: period.level,
                sourceStart: dasaSourceStart(for: period, horoscope: h, options: options)
            )
        }
    }
}

extension MixedDasaTimelineSource {
    public func timelineEntries() throws -> [any DasaTimelineEntry] {
        let options = dasaOptions
        return try mixedPeriods().map { period in
            MixedDasaTimeEntry(
                parentDasa: definition.id,
                lords: period.lords,
                startOffset: period.startOffset,
                durationYears: period.durationYears,
                level: period.level,
                sourceStart: dasaSourceStart(for: period, horoscope: h, options: options)
            )
        }
    }
}

extension DasaTimelineSourceContext where Self: PlanetDasa, Self: DasaDefinitionProvider {
    public func timelineEntries() throws -> [any DasaTimelineEntry] {
        MahaDasa(cycle: 0).map { $0.withParentDasa(definition.id) }
    }
}

extension DasaTimelineSourceContext where Self: RasiDasaBase, Self: DasaDefinitionProvider {
    public func timelineEntries() throws -> [any DasaTimelineEntry] {
        MahaDasa(cycle: 0).map { $0.withParentDasa(definition.id) }
    }
}

private func dasaSourceStart<Lord: Equatable & Sendable>(
    for period: DasaPeriod<Lord>,
    horoscope: Horoscope,
    options: VedicCalculationOptions.DasaCalcOptions
) -> String {
    let moment = AstroYearHelper(
        base: horoscope.moment,
        context: horoscope.ctx,
        type: options.yearDuration,
        savanaMethod: options.savanaYearMethod
    ).AddYears(period.startOffset)
    return String(format: "%04d-%02d-%02d %.6fh", moment.year, moment.month, moment.day, moment.doubleValue)
}
