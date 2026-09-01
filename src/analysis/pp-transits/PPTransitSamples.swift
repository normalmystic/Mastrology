import Foundation

public struct PPTransitSample: Identifiable, Sendable {
    public let id: String
    public let title: String
    public let birth: BirthInput
    public let events: [PPTransitSampleEvent]
    public let sourceIssue: String?
    public let rectification: RectificationExpectation?

    public init(
        id: String,
        title: String,
        birth: BirthInput,
        events: [PPTransitSampleEvent],
        sourceIssue: String? = nil,
        rectification: RectificationExpectation? = nil
    ) {
        self.id = id
        self.title = title
        self.birth = birth
        self.events = events
        self.sourceIssue = sourceIssue
        self.rectification = rectification
    }
}

public struct RectificationExpectation: Sendable {
    public let favoredLagna: String
    public let chart: DivisionalChart
    public let window: String
    public let rationale: String

    public init(favoredLagna: String, chart: DivisionalChart, window: String, rationale: String) {
        self.favoredLagna = favoredLagna
        self.chart = chart
        self.window = window
        self.rationale = rationale
    }
}

public struct PPTransitSampleEvent: Sendable {
    public let label: String?
    public let eventMoment: Moment
    public let eventType: EventType
    public let principle: AnchorPrinciple
    public let anchors: [ExpectedAnchor]
    public let conclusion: String

    public init(
        label: String? = nil,
        eventMoment: Moment,
        eventType: EventType,
        principle: AnchorPrinciple,
        anchors: [ExpectedAnchor],
        conclusion: String
    ) {
        self.label = label
        self.eventMoment = eventMoment
        self.eventType = eventType
        self.principle = principle
        self.anchors = anchors
        self.conclusion = conclusion
    }
}

public enum AnchorPrinciple: String, Sendable {
    case stationary
    case mutualAspect
    case eclipse
}

public struct ExpectedAnchor: Sendable {
    public let date: Moment
    public let kind: AnchorKind
    public let bodies: [GrahaId]
    public let rasiLongitudes: [String]
    public let varga: DivisionalChart
    public let transitDivLongitudes: [String]
    public let contacts: [ExpectedContact]

    public init(
        date: Moment,
        kind: AnchorKind,
        bodies: [GrahaId],
        rasiLongitudes: [String],
        varga: DivisionalChart,
        transitDivLongitudes: [String],
        contacts: [ExpectedContact]
    ) {
        self.date = date
        self.kind = kind
        self.bodies = bodies
        self.rasiLongitudes = rasiLongitudes
        self.varga = varga
        self.transitDivLongitudes = transitDivLongitudes
        self.contacts = contacts
    }
}

public struct ExpectedContact: Sendable {
    public let transitBody: GrahaId
    public let natalPoint: String
    public let natalDivLongitude: String
    public let aspect: ParashariAspectKind
    public let natalRole: String
    public let orbOverride: Degree?

    public init(
        transitBody: GrahaId,
        natalPoint: String,
        natalDivLongitude: String,
        aspect: ParashariAspectKind,
        natalRole: String,
        orbOverride: Degree? = nil
    ) {
        self.transitBody = transitBody
        self.natalPoint = natalPoint
        self.natalDivLongitude = natalDivLongitude
        self.aspect = aspect
        self.natalRole = natalRole
        self.orbOverride = orbOverride
    }
}

public struct PPTransitExampleSpec: Identifiable, Sendable {
    public let id: String
    public let title: String
    public let principle: AnchorPrinciple
    public let eventType: EventType
    public let varga: DivisionalChart
    public let expectedSignature: String
    public let sourceIssue: String?

    public init(
        id: String,
        title: String,
        principle: AnchorPrinciple,
        eventType: EventType,
        varga: DivisionalChart,
        expectedSignature: String,
        sourceIssue: String? = nil
    ) {
        self.id = id
        self.title = title
        self.principle = principle
        self.eventType = eventType
        self.varga = varga
        self.expectedSignature = expectedSignature
        self.sourceIssue = sourceIssue
    }
}

public extension PPTransitSample {
    var exampleSpec: PPTransitExampleSpec {
        let firstEvent = events[0]
        let varga = firstEvent.anchors.first?.varga ?? .rasi
        let signature = events.map(\.conclusion).joined(separator: " ")
        return PPTransitExampleSpec(
            id: id,
            title: title,
            principle: firstEvent.principle,
            eventType: firstEvent.eventType,
            varga: varga,
            expectedSignature: signature,
            sourceIssue: sourceIssue
        )
    }
}

public enum PPTransitSamples {
    public static var all: [PPTransitSample] { allPDFExamples }

    public static var corpus: [PPTransitExampleSpec] {
        all.map(\.exampleSpec)
    }
}
