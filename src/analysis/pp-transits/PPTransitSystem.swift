import Foundation

public struct BirthInput: Sendable {
    public let name: String
    public let moment: Moment

    public init(name: String = "", moment: Moment) {
        self.name = name
        self.moment = moment
    }

    public init(
        name: String = "",
        year: Int,
        month: Int,
        day: Int,
        hour: Int,
        minute: Int,
        second: Int = 0,
        place: Place
    ) {
        self.init(name: name, moment: Moment(year, month, day, hour, minute, second, place))
    }
}

public struct PPTransitOptions: Sendable {
    public var orb: Degree
    public var anchorWindowDays: Int
    public var vargas: [DivisionalChart]
    public var ayanamsa: AyanamshaType
    public var includeStationaryAnchors: Bool
    public var includeMutualAspectAnchors: Bool
    public var includeEclipseAnchors: Bool
    public var pairPolicy: CandidatePairPolicy
    public var reckonDivisionalLongitudesFromEndWhenReverseReckoningSigns: Bool
    public var yogaCatalog: YogaCatalog
    public var eventDomains: EventDomainRegistry
    public var reportPipeline: AnalysisReportPipeline

    public init(
        orb: Degree = ParashariAspect.defaultOrb,
        anchorWindowDays: Int = 60,
        vargas: [DivisionalChart] = [],
        ayanamsa: AyanamshaType = .pushyaPaksha,
        includeStationaryAnchors: Bool = true,
        includeMutualAspectAnchors: Bool = true,
        includeEclipseAnchors: Bool = false,
        pairPolicy: CandidatePairPolicy = .prioritised(nil),
        reckonDivisionalLongitudesFromEndWhenReverseReckoningSigns: Bool = true,
        yogaCatalog: YogaCatalog = .default,
        eventDomains: EventDomainRegistry = .default,
        reportPipeline: AnalysisReportPipeline = .default
    ) {
        self.orb = orb
        self.anchorWindowDays = anchorWindowDays
        self.vargas = vargas
        self.ayanamsa = ayanamsa
        self.includeStationaryAnchors = includeStationaryAnchors
        self.includeMutualAspectAnchors = includeMutualAspectAnchors
        self.includeEclipseAnchors = includeEclipseAnchors
        self.pairPolicy = pairPolicy
        self.reckonDivisionalLongitudesFromEndWhenReverseReckoningSigns = reckonDivisionalLongitudesFromEndWhenReverseReckoningSigns
        self.yogaCatalog = yogaCatalog
        self.eventDomains = eventDomains
        self.reportPipeline = reportPipeline
    }
}

public struct RectificationEvent: Sendable {
    public let title: String
    public let eventMoment: Moment
    public let eventType: EventType
    public let varga: DivisionalChart?

    public init(title: String, eventMoment: Moment, eventType: EventType, varga: DivisionalChart? = nil) {
        self.title = title
        self.eventMoment = eventMoment
        self.eventType = eventType
        self.varga = varga
    }
}

public struct PPTransitSystem: Sendable {
    public var options: PPTransitOptions

    public init(options: PPTransitOptions = PPTransitOptions()) {
        self.options = options
    }

    public func horoscope(for birth: BirthInput) -> Horoscope {
        let calcOptions = VedicCalculationOptions()
        calcOptions.ayanamsaType = options.ayanamsa
        calcOptions.calcBehavior = .jhora
        calcOptions.Varga = .jhoraAuthorRecommended
        calcOptions.Varga.reckonDivisionalLongitudesFromEndWhenReverseReckoningSigns =
            options.reckonDivisionalLongitudesFromEndWhenReverseReckoningSigns
        let context = VedicContext(options: calcOptions, place: birth.moment.place)
        var horoscope = VedicCalc(context: context).generate(for: birth.moment)
        horoscope.name = birth.name
        return horoscope
    }

    public func explain(
        title: String,
        birth: BirthInput,
        eventMoment: Moment,
        eventType: EventType,
        varga: DivisionalChart? = nil,
        knownAnchors: [AnchorMoment]? = nil
    ) -> AnalysisResult {
        let horoscope = horoscope(for: birth)
        let chart = varga ?? primaryVarga(for: eventType)
        let anchors = knownAnchors ?? anchors(near: eventMoment, context: horoscope.ctx, eventType: eventType)
        return PPTransitAnalyzer(options: options).analyze(
            title: title,
            horoscope: horoscope,
            eventMoment: eventMoment,
            chart: chart,
            anchors: anchors,
            eventType: eventType
        )
    }

    public func scan(
        title: String,
        birth: BirthInput,
        from start: Moment,
        to end: Moment,
        eventType: EventType,
        varga: DivisionalChart? = nil
    ) -> AnalysisResult {
        let horoscope = horoscope(for: birth)
        let chart = varga ?? primaryVarga(for: eventType)
        let anchors = anchors(from: start, to: end, context: horoscope.ctx, eventType: eventType)
        return PPTransitAnalyzer(options: options).analyze(
            title: title,
            horoscope: horoscope,
            eventMoment: start,
            chart: chart,
            anchors: anchors,
            eventType: eventType
        )
    }

    public func rectify(
        title: String,
        candidates: [BirthInput],
        events: [RectificationEvent]
    ) -> [AnalysisResult] {
        candidates.map { candidate in
            let findings = events.flatMap { event -> [Finding] in
                explain(
                    title: "\(title) - \(candidate.name) - \(event.title)",
                    birth: candidate,
                    eventMoment: event.eventMoment,
                    eventType: event.eventType,
                    varga: event.varga
                ).findings
            }
            let horoscope = horoscope(for: candidate)
            let chart = NatalDivisionalChart(horoscope: horoscope, chart: events.first?.varga ?? .rasi)
            return AnalysisResult(
                title: "\(title) - \(candidate.name)",
                horoscope: horoscope,
                eventMoment: events.first?.eventMoment,
                eventType: events.first?.eventType,
                chart: chart,
                anchors: findings.map(\.anchor),
                findings: findings,
                observations: [
                    TextAnalysisObservation(
                        id: "rectification.score.\(candidate.name)",
                        category: .rectification,
                        title: "Rectification Score",
                        summary: "\(findings.count) qualifying event signatures for \(candidate.name).",
                        confidence: findings.isEmpty ? .weak : .likely
                    ),
                ]
            )
        }
    }

    public func report(for result: AnalysisResult) -> PPTransitReport {
        PPTransitReport(result: result, options: options)
    }

    private func primaryVarga(for eventType: EventType) -> DivisionalChart {
        options.vargas.first ?? options.eventDomains.vargas(for: eventType).first ?? .rasi
    }

    private func anchors(near event: Moment, context: any Context, eventType: EventType) -> [AnchorMoment] {
        let start = event.addDays(-options.anchorWindowDays)
        let end = event.addDays(options.anchorWindowDays)
        return anchors(from: start, to: end, context: context, eventType: eventType)
    }

    private func anchors(from start: Moment, to end: Moment, context: any Context, eventType: EventType) -> [AnchorMoment] {
        var result: [AnchorMoment] = []

        if options.includeStationaryAnchors {
            let finder = StationaryAnchorFinder(context: context)
            for body in [GrahaId.mercury, .venus, .mars, .jupiter, .saturn] {
                if let anchor = finder.next(body: body, from: start), anchor.foundUT <= context.siderealEphemeris.julianDayUT(end) {
                    result.append(anchor)
                }
            }
        }

        if options.includeMutualAspectAnchors {
            let finder = MutualAspectAnchorFinder(
                context: context,
                pairPolicy: options.pairPolicy,
                targetKinds: [.conjunction, .trine120, .opposition180, .trine240]
            )
            result.append(contentsOf: finder.anchors(from: start, to: end))
        }

        if options.includeEclipseAnchors {
            for type in [TransitEclipseType.globalSolarEclipse, .globalLunarEclipse] {
                let anchor = EclipseAnchorFinder(context: context, eclipseType: type).next(from: start)
                if anchor.foundUT <= context.siderealEphemeris.julianDayUT(end) {
                    result.append(anchor)
                }
            }
        }

        return result.sorted { $0.foundUT < $1.foundUT }
    }
}
