import Foundation

public struct TransitProjection: Sendable {
    public let body: GrahaId
    public let rasiLongitude: Degree
    public let divisionalLongitude: DivisionalLongitude

    public init(body: GrahaId, rasiLongitude: Degree, divisionalLongitude: DivisionalLongitude) {
        self.body = body
        self.rasiLongitude = rasiLongitude
        self.divisionalLongitude = divisionalLongitude
    }
}

public struct ContactFinding: Sendable {
    public let transitBody: GrahaId
    public let natalPoint: SensitivePoint
    public let contact: ParashariContact
    public let roleLabels: [String]

    public init(
        transitBody: GrahaId,
        natalPoint: SensitivePoint,
        contact: ParashariContact,
        roleLabels: [String]
    ) {
        self.transitBody = transitBody
        self.natalPoint = natalPoint
        self.contact = contact
        self.roleLabels = roleLabels
    }
}

public struct Finding: Identifiable, Sendable {
    public let id: String
    public let anchor: AnchorMoment
    public let chart: DivisionalChart
    public let projections: [TransitProjection]
    public let contacts: [ContactFinding]
    public let yogaMatches: [YogaMatch]
    public let significance: String?

    public init(
        anchor: AnchorMoment,
        chart: DivisionalChart,
        projections: [TransitProjection],
        contacts: [ContactFinding],
        yogaMatches: [YogaMatch] = [],
        significance: String? = nil
    ) {
        self.anchor = anchor
        self.chart = chart
        self.projections = projections
        self.contacts = contacts
        self.yogaMatches = yogaMatches
        self.significance = significance
        self.id = "\(anchor.id)-\(chart.identifier)-\(contacts.map(\.natalPoint.id).joined(separator: "-"))"
    }

    public var summary: String {
        guard let first = contacts.first else {
            return "\(anchor.description) produced no within-orb contact in \(chart.identifier)."
        }
        let transit = NatalDivisionalChart.displayName(first.transitBody)
        return "\(anchor.description) projects \(transit) onto \(first.natalPoint.label) by \(first.contact.aspect.displayName), orb \(first.contact.orb.formattedDMS())."
    }
}

public struct AnalysisResult: Sendable {
    public let title: String
    public let horoscope: Horoscope
    public let eventMoment: Moment?
    public let eventType: EventType?
    public let chart: NatalDivisionalChart
    public let anchors: [AnchorMoment]
    public let findings: [Finding]
    public let observations: [any AnalysisObservation]
    /// Optional human-readable birth-time rectification guidance surfaced in the
    /// report. Kept as a plain string so the result stays decoupled from sample
    /// fixture types.
    public let rectificationNote: String?

    public init(
        title: String,
        horoscope: Horoscope,
        eventMoment: Moment? = nil,
        eventType: EventType?,
        chart: NatalDivisionalChart,
        anchors: [AnchorMoment],
        findings: [Finding],
        observations: [any AnalysisObservation] = [],
        rectificationNote: String? = nil
    ) {
        self.title = title
        self.horoscope = horoscope
        self.eventMoment = eventMoment
        self.eventType = eventType
        self.chart = chart
        self.anchors = anchors
        self.findings = findings
        self.observations = observations
        self.rectificationNote = rectificationNote
    }
}
