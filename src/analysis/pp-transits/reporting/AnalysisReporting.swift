import Foundation

public struct ObservationCategory: RawRepresentable, Hashable, Sendable {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public static let inputs = Self(rawValue: "inputs")
    public static let natalSnapshot = Self(rawValue: "natalSnapshot")
    public static let anchor = Self(rawValue: "anchor")
    public static let projection = Self(rawValue: "projection")
    public static let contact = Self(rawValue: "contact")
    public static let role = Self(rawValue: "role")
    public static let yoga = Self(rawValue: "yoga")
    public static let significance = Self(rawValue: "significance")
    public static let narrative = Self(rawValue: "narrative")
    public static let conclusion = Self(rawValue: "conclusion")
    public static let rectification = Self(rawValue: "rectification")
}

public enum Confidence: String, Sendable, Comparable {
    case weak
    case likely
    case certain
    case notApplicable

    public static func < (lhs: Confidence, rhs: Confidence) -> Bool {
        lhs.rank < rhs.rank
    }

    private var rank: Int {
        switch self {
        case .weak: return 0
        case .likely: return 1
        case .certain: return 2
        case .notApplicable: return 3
        }
    }
}

public enum PPTransitReportStyle: String, Sendable {
    case narrative
    case compact
}

public struct ReportRenderContext: Sendable {
    public let style: PPTransitReportStyle

    public init(style: PPTransitReportStyle) {
        self.style = style
    }
}

public protocol AnalysisObservation: Sendable {
    var id: String { get }
    var category: ObservationCategory { get }
    var title: String { get }
    var summary: String { get }
    var confidence: Confidence { get }
    var tags: [String] { get }
    func emit(into report: inout TextReport, ctx: ReportRenderContext)
}

public struct TextAnalysisObservation: AnalysisObservation {
    public let id: String
    public let category: ObservationCategory
    public let title: String
    public let summary: String
    public let detail: String?
    public let confidence: Confidence
    public let tags: [String]
    public let preformatted: String?

    public init(
        id: String,
        category: ObservationCategory,
        title: String,
        summary: String,
        detail: String? = nil,
        confidence: Confidence = .likely,
        tags: [String] = [],
        preformatted: String? = nil
    ) {
        self.id = id
        self.category = category
        self.title = title
        self.summary = summary
        self.detail = detail
        self.confidence = confidence
        self.tags = tags
        self.preformatted = preformatted
    }

    public func emit(into report: inout TextReport, ctx: ReportRenderContext) {
        report.addSection(title)
        report.add(summary)
        if ctx.style == .narrative, let detail {
            report.add(detail)
        }
        if let preformatted {
            report.addPreformatted(preformatted)
        }
    }
}

public struct AnalysisContext: Sendable {
    public let result: AnalysisResult
    public let options: PPTransitOptions

    public init(result: AnalysisResult, options: PPTransitOptions) {
        self.result = result
        self.options = options
    }
}

public protocol AnalysisContributor: Sendable {
    var category: ObservationCategory { get }
    func observe(_ ctx: AnalysisContext) -> [any AnalysisObservation]
}

public struct AnalysisReportPipeline: Sendable {
    public var contributors: [any AnalysisContributor]
    public var sectionOrder: [ObservationCategory]
    public var style: PPTransitReportStyle
    public var theme: ReportTheme
    /// Whether the narrative composer embeds visual blocks (summary card,
    /// timeline, contact diagram, signature card). Ignored by the compact style.
    public var visuals: Bool

    public static let `default` = AnalysisReportPipeline(
        contributors: [DefaultAnalysisContributor()],
        sectionOrder: [
            .narrative, .inputs, .natalSnapshot, .anchor, .projection,
            .contact, .role, .yoga, .significance, .conclusion, .rectification,
        ],
        style: .narrative,
        theme: .vedic
    )

    public init(
        contributors: [any AnalysisContributor],
        sectionOrder: [ObservationCategory],
        style: PPTransitReportStyle = .narrative,
        theme: ReportTheme = .vedic,
        visuals: Bool = true
    ) {
        self.contributors = contributors
        self.sectionOrder = sectionOrder
        self.style = style
        self.theme = theme
        self.visuals = visuals
    }

    public func makeReport(_ ctx: AnalysisContext) -> TextReport {
        if style == .narrative {
            let produced = contributors.flatMap { $0.observe(ctx) }
            let additional = produced.filter { observation in
                !["narrative.overview", "conclusion.summary", "conclusion.none"].contains(observation.id)
            }
            return NarrativeAnalysisReportComposer(theme: theme, visuals: visuals).makeReport(ctx, additional: additional)
        }

        var report = TextReport(title: "\(ctx.result.title) - PP Transit Analysis", theme: theme)
        let produced = contributors.flatMap { $0.observe(ctx) }
        let observations = ordered(ctx.result.observations + produced)
        let renderContext = ReportRenderContext(style: style)
        for observation in observations {
            observation.emit(into: &report, ctx: renderContext)
        }
        return report
    }

    private func ordered(_ observations: [any AnalysisObservation]) -> [any AnalysisObservation] {
        observations.sorted { lhs, rhs in
            let left = sectionOrder.firstIndex(of: lhs.category) ?? Int.max
            let right = sectionOrder.firstIndex(of: rhs.category) ?? Int.max
            if left != right { return left < right }
            if lhs.confidence != rhs.confidence { return lhs.confidence > rhs.confidence }
            return lhs.title < rhs.title
        }
    }
}

private struct NarrativeAnalysisReportComposer {
    let theme: ReportTheme
    var visuals: Bool = true

    func makeReport(_ ctx: AnalysisContext, additional: [any AnalysisObservation]) -> TextReport {
        var report = TextReport(title: "\(ctx.result.title) - PP Transit Analysis", theme: theme)

        report.add(modeLine(ctx))
        if visuals {
            report.add(PPTransitVisuals.summaryCard(ctx))
        }
        report.addSection("Overview")
        report.add(overview(ctx))

        report.addSection("The natal foundation")
        report.add(natalFoundation(ctx))

        if ctx.result.findings.isEmpty {
            report.addSection("The anchor moment")
            report.add(noFindingAnchorParagraph(ctx))
            emitRectification(ctx, into: &report)
            report.addSection("Conclusion")
            report.add(noFindingConclusion(ctx))
            emitAdditional(additional, into: &report)
            return report
        }

        let findings = ctx.result.findings
        if visuals, let rollup = PPTransitVisuals.triggerRollup(findings) {
            report.addSection("Triggers at a glance")
            report.add(rollup)
        }

        for (index, finding) in findings.enumerated() {
            if findings.count > 1 {
                report.addTitle("Trigger \(index + 1)")
            }
            report.addSection("The anchor moment")
            report.add(anchorMoment(finding, ctx: ctx))
            if visuals {
                report.addSVG(
                    PPTransitVisuals.anchorTimelineSVG(
                        birthDate: ctx.result.horoscope.moment.formattedDate(),
                        anchorDate: finding.anchor.foundMoment.formattedDate(),
                        eventDate: ctx.result.eventMoment?.formattedDate(),
                        gap: ctx.result.eventMoment.map {
                            PPTransitVisuals.dateDistance(from: finding.anchor.foundMoment, to: $0)
                        }
                    ),
                    caption: "Birth \u{2192} Anchor \u{2192} Event"
                )
            }

            report.addSection("Projecting into the chart of \(eventNoun(ctx))")
            report.add(projectionExplanation(finding))

            report.addSection("Contact With Sensitive Point")
            report.add(contactExplanation(finding))
            if visuals {
                report.addSVG(
                    PPTransitVisuals.contactDiagramSVG(finding),
                    caption: "\(PPTransitVisuals.chartLabel(finding.chart)) contact"
                )
            }

            report.addSection("What the contacted point means")
            report.add(contactMeaning(finding, ctx: ctx))

            if !finding.yogaMatches.isEmpty {
                report.addSection(yogaSectionTitle(finding))
                report.add(yogaExplanation(finding))
                if let trace = yogaTrace(finding) {
                    report.add("The yoga is checked by the query-backed yoga catalog. The audit trace is included below for reproducibility.")
                    report.addPreformatted(trace)
                }
            }

            if let significance = finding.significance {
                report.addSection("Significance for \(eventNoun(ctx))")
                report.add(significance)
            }
        }

        emitRectification(ctx, into: &report)

        report.addSection("Conclusion")
        report.add(conclusion(ctx))
        if visuals {
            report.add(PPTransitVisuals.signatureCard(ctx, signature: signature(ctx)))
        } else {
            report.add("Signature: \(signature(ctx))")
        }
        emitAdditional(additional, into: &report)
        return report
    }

    private func emitRectification(_ ctx: AnalysisContext, into report: inout TextReport) {
        guard let note = ctx.result.rectificationNote, !note.isEmpty else { return }
        report.addSection("Birth-time rectification")
        if visuals {
            report.add(PPTransitVisuals.rectificationCard(note))
        } else {
            report.add(note)
        }
    }

    private func modeLine(_ ctx: AnalysisContext) -> String {
        let principle = ctx.result.anchors.first?.kind.principleName ?? "PP Transit"
        return "Explain mode - \(principle) - \(chartLabel(ctx.result.chart.chart)) - Pushya-paksha ayanamsa"
    }

    private func overview(_ ctx: AnalysisContext) -> String {
        let native = ctx.result.horoscope.name.isEmpty ? "the native" : ctx.result.horoscope.name
        let event = eventNoun(ctx)
        let birth = ctx.result.horoscope.moment
        let eventDate = ctx.result.eventMoment?.formattedDate() ?? "the recorded event date"
        let anchorDate = ctx.result.anchors.first?.foundMoment.formattedDate()
        let anchorSentence = anchorDate.map { " The operative anchor considered here falls on \($0)." } ?? ""
        return "This analysis examines \(event) recorded on \(eventDate) for \(native), born on \(birth.formattedDate()) at \(birth.formattedTime()) in \(birth.place.name) (\(birth.place.formattedCoordinates())). Because \(event) is being judged in \(chartLabel(ctx.result.chart.chart)), the investigation is carried out in that divisional chart under Pushya-paksha ayanamsa. Rather than reading only the event date itself, the method looks for an anchor moment in the surrounding period, fixes the transiting body or bodies at that moment, projects them into the event varga, and tests whether they touch sensitive natal points.\(anchorSentence)"
    }

    private func natalFoundation(_ ctx: AnalysisContext) -> String {
        let chart = ctx.result.chart
        let points = chart.sensitivePoints()
        let rolePoints = points
            .filter { !$0.roles.isEmpty || $0.body != nil }
            .prefix(5)
            .map { pointDescription($0, chart: chart.chart) }
        let atmakarakaText = chart.atmakaraka.map { " The atmakaraka carried by this chart is \(NatalDivisionalChart.displayName($0))." } ?? ""
        let roleText = rolePoints.isEmpty
            ? "The engine carries Lagna, the nine grahas, and any supplied arudha points as sensitive natal points."
            : "The points carried forward include \(rolePoints.joined(separator: "; "))."
        return "In \(chartLabel(chart.chart)), the natal foundation is built by projecting Lagna and the standard grahas into the divisional chart, then attaching lordship, karaka, maraka, yogakaraka, and event-domain labels where they apply.\(atmakarakaText) \(roleText) These are the longitudes against which the anchor projections are judged."
    }

    private func noFindingAnchorParagraph(_ ctx: AnalysisContext) -> String {
        let anchors = ctx.result.anchors.map { "\($0.description) on \($0.foundMoment.formattedDate())" }
        let anchorText = anchors.isEmpty ? "No anchor was supplied to the report." : "The supplied anchors were \(anchors.joined(separator: "; "))."
        return "\(anchorText) In the current implementation, none of these anchors produced a within-orb contact to the modeled sensitive points in \(chartLabel(ctx.result.chart.chart)). The sample remains runnable, but a positive PDF-style reading needs the missing sensitive-point rule to be added before the report can narrate the trigger as confirmed."
    }

    private func anchorMoment(_ finding: Finding, ctx: AnalysisContext) -> String {
        let bodies = finding.anchor.bodies.map(NatalDivisionalChart.displayName).joined(separator: " and ")
        let rasiText = finding.anchor.bodies.compactMap { body -> String? in
            guard let longitude = finding.anchor.rasiLongitudes[body] else { return nil }
            return "\(NatalDivisionalChart.displayName(body)) at \(formattedZodiac(longitude))"
        }.joined(separator: ", ")
        let rasiClause = rasiText.isEmpty ? "" : " In the rasi positions, this gives \(rasiText)."
        let verb = finding.anchor.bodies.count == 1 ? "is" : "are"
        let distance = ctx.result.eventMoment.map { ", \(dateDistance(from: finding.anchor.foundMoment, to: $0))" } ?? ""
        return "The anchor moment is \(finding.anchor.description) on \(finding.anchor.foundMoment.formattedDate())\(distance), used here as the transit trigger for \(eventNoun(ctx)). \(bodies) \(verb) therefore read as acting at a precise transit condition, not as a vague background influence.\(rasiClause)"
    }

    private func projectionExplanation(_ finding: Finding) -> String {
        let projectionText = finding.projections.map { projection in
            "\(NatalDivisionalChart.displayName(projection.body)) is carried from \(formattedZodiac(projection.rasiLongitude)) in the physical zodiac to \(projection.divisionalLongitude.formattedPVR()) in \(chartLabel(finding.chart))"
        }.joined(separator: "; ")
        return "Once the anchor is fixed, each transit body is carried into the event varga using the PVR/JHora-style divisional longitude projection. \(projectionText). These projected longitudes are the actual working positions used for the contact test."
    }

    private func contactExplanation(_ finding: Finding) -> String {
        let sentences = finding.contacts.map { contact in
            let body = NatalDivisionalChart.displayName(contact.transitBody)
            return "\(body) at its projected position forms a \(contact.contact.aspect.displayName) contact to natal \(contact.natalPoint.label) at \(contact.natalPoint.longitude.formattedPVR()), with an orb of \(contact.contact.orb.formattedDMS())"
        }
        let joined = sentences.joined(separator: ". ")
        return "The projected positions now converge on the sensitive natal point or points. \(joined). This is the decisive bridge between the transit anchor and the natal promise in the divisional chart."
    }

    private func contactMeaning(_ finding: Finding, ctx: AnalysisContext) -> String {
        let meanings = uniqueContacts(finding.contacts).map { contact in
            let roles = contact.roleLabels.isEmpty ? contact.natalPoint.roles : contact.roleLabels
            let roleText = roles.isEmpty ? "a tracked natal sensitive point" : roles.joined(separator: ", ")
            return "\(contact.natalPoint.label) is not incidental here: in \(chartLabel(finding.chart)) it is \(roleText)"
        }
        return "\(meanings.joined(separator: ". ")). Since the event under judgment is \(eventNoun(ctx)), this role information tells us why the contact is being treated as event-bearing rather than merely decorative."
    }

    private func yogaSectionTitle(_ finding: Finding) -> String {
        finding.yogaMatches.contains { $0.definition.name.localizedCaseInsensitiveContains("Raja") }
            ? "The Raja Yoga"
            : "Yoga context"
    }

    private func yogaExplanation(_ finding: Finding) -> String {
        let uniqueMatches = uniqueYogaMatches(finding.yogaMatches)
        let yogaNames = uniqueMatches.map(\.definition.name).joined(separator: ", ")
        let definitions = uniqueMatches.map { match in
            "\(match.definition.name) is relevant because \(match.definition.definition)"
        }.joined(separator: " ")
        let actorText = finding.anchor.bodies.map(NatalDivisionalChart.displayName).joined(separator: " and ")
        return "The yoga layer asks whether the bodies and sensitive points activated by the anchor are also supported by natal combinations. In this run the catalog identifies \(yogaNames). \(definitions) The transit anchor brings \(actorText) into active relation, so the yoga is not left as a static natal promise; it is tied to the timing signal."
    }

    private func yogaTrace(_ finding: Finding) -> String? {
        let trace = finding.yogaMatches.flatMap(\.trace).joined(separator: "\n")
        return trace.isEmpty ? nil : trace
    }

    private func conclusion(_ ctx: AnalysisContext) -> String {
        let summaries = ctx.result.findings.map(\.summary).joined(separator: " ")
        let significance = ctx.result.findings.compactMap(\.significance).first
        let significanceText = significance.map { " Read against the event domain, \($0)" } ?? ""
        return "\(summaries)\(significanceText) The anchor, divisional projection, contact, natal role, and yoga context therefore point in the same direction for \(eventNoun(ctx))."
    }

    private func noFindingConclusion(_ ctx: AnalysisContext) -> String {
        "The report could not yet produce a confirmed PP-transit trigger for \(eventNoun(ctx)) from the modeled sensitive points. The fixture data is still present for regression testing, and the generated report identifies where the analysis model needs more event-specific point coverage."
    }

    private func signature(_ ctx: AnalysisContext) -> String {
        guard let finding = ctx.result.findings.first else {
            return "[\(ctx.result.chart.chart.identifier)] no within-orb modeled contact -> \(eventNoun(ctx)) not confirmed by current analyzer"
        }
        let actors = finding.anchor.bodies.map(NatalDivisionalChart.displayName).joined(separator: " + ")
        let contact = finding.contacts.first
        let contactText = contact.map {
            "\($0.contact.aspect.displayName) on natal \($0.natalPoint.label)"
        } ?? "modeled contact"
        let yoga = finding.yogaMatches.first?.definition.name ?? "event-domain relevance"
        return "[\(ctx.result.chart.chart.identifier)] \(actors) \(finding.anchor.kind.displayName) -> \(contactText) -> \(yoga) -> \(eventNoun(ctx))"
    }

    private func emitAdditional(_ observations: [any AnalysisObservation], into report: inout TextReport) {
        guard !observations.isEmpty else { return }
        report.addSection("Additional Explanations")
        let renderContext = ReportRenderContext(style: .narrative)
        for observation in observations {
            observation.emit(into: &report, ctx: renderContext)
        }
    }

    private func pointDescription(_ point: SensitivePoint, chart: DivisionalChart) -> String {
        let roles = point.roles.isEmpty ? "tracked point" : point.roles.joined(separator: ", ")
        return "\(point.label) \(point.longitude.formattedPVR()) (\(roles))"
    }

    private func chartLabel(_ chart: DivisionalChart) -> String {
        "\(chart.identifier) (D-\(chart.divisions))"
    }

    private func eventNoun(_ ctx: AnalysisContext) -> String {
        ctx.result.eventType?.rawValue.replacingOccurrences(of: "-", with: " ") ?? "the event"
    }

    private func formattedZodiac(_ degree: Degree) -> String {
        let sign = degree.toZodiacSignNumber()
        let degreesInSign = degree.value - degree.toZodiacSignBase()
        let roundedMinutes = Int((degreesInSign * 60.0).rounded())
        let d = roundedMinutes / 60
        let m = roundedMinutes % 60
        return String(format: "%d%@%02d", d, DivisionalLongitude.signAbbreviation(sign), m)
    }

    private func uniqueContacts(_ contacts: [ContactFinding]) -> [ContactFinding] {
        var seen: Set<String> = []
        var result: [ContactFinding] = []
        for contact in contacts where seen.insert(contact.natalPoint.id).inserted {
            result.append(contact)
        }
        return result
    }

    private func uniqueYogaMatches(_ matches: [YogaMatch]) -> [YogaMatch] {
        var seen: Set<String> = []
        var result: [YogaMatch] = []
        for match in matches where seen.insert(match.definition.name).inserted {
            result.append(match)
        }
        return result
    }

    private func dateDistance(from anchor: Moment, to event: Moment) -> String {
        let days = Int((event.date.timeIntervalSince(anchor.date) / 86_400.0).rounded())
        let magnitude = abs(days)
        let direction = days >= 0 ? "before the event" : "after the event"
        if magnitude <= 21 {
            return "\(magnitude) days \(direction)"
        }
        let weeks = Int((Double(magnitude) / 7.0).rounded())
        if weeks < 12 {
            return "about \(weeks) weeks \(direction)"
        }
        let months = Int((Double(magnitude) / 30.0).rounded())
        return "about \(months) months \(direction)"
    }

}

extension AnchorKind {
    var principleName: String {
        switch self {
        case .stationary:
            "Principle 1 (Stationary Transit)"
        case .conjunction, .trine120, .opposition180, .trine240:
            "Principle 2 (Mutual Trine / 7th Transit)"
        case .solarEclipse, .lunarEclipse:
            "Eclipse Anchor"
        }
    }
}

public struct DefaultAnalysisContributor: AnalysisContributor {
    public let category: ObservationCategory = .narrative

    public init() {}

    public func observe(_ ctx: AnalysisContext) -> [any AnalysisObservation] {
        guard !ctx.result.findings.isEmpty else {
            return [
                TextAnalysisObservation(
                    id: "conclusion.none",
                    category: .conclusion,
                    title: "Conclusion",
                    summary: "No qualifying PP-transit contact was found in the requested window.",
                    confidence: .weak
                ),
            ]
        }

        return [
            TextAnalysisObservation(
                id: "narrative.overview",
                category: .narrative,
                title: "Overview",
                summary: "This report follows the Pushya-paksha transit technique: identify an anchor, project the transiting body or bodies into the event varga, and test the projected longitudes against sensitive natal points.",
                confidence: .notApplicable
            ),
            TextAnalysisObservation(
                id: "conclusion.summary",
                category: .conclusion,
                title: "Conclusion",
                summary: ctx.result.findings.first?.summary ?? "The analysis produced qualifying contacts.",
                confidence: .likely
            ),
        ]
    }
}

public struct PPTransitReport: Sendable {
    public let context: AnalysisContext
    public let pipeline: AnalysisReportPipeline

    public init(result: AnalysisResult, options: PPTransitOptions, pipeline: AnalysisReportPipeline? = nil) {
        self.context = AnalysisContext(result: result, options: options)
        self.pipeline = pipeline ?? options.reportPipeline
    }

    public func textReport() -> TextReport {
        pipeline.makeReport(context)
    }

    public func markdown() -> String {
        textReport().markdown()
    }

    public func html(mode: HTMLReportMode = .visual) -> String {
        textReport().html(mode: mode)
    }
}
