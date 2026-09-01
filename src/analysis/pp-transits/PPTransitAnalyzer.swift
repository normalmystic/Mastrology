import Foundation

public struct PPTransitAnalyzer: Sendable {
    public let options: PPTransitOptions

    public init(options: PPTransitOptions = PPTransitOptions()) {
        self.options = options
    }

    public func analyze(
        title: String,
        horoscope: Horoscope,
        eventMoment: Moment? = nil,
        chart: DivisionalChart,
        anchors: [AnchorMoment],
        eventType: EventType? = nil
    ) -> AnalysisResult {
        let natal = NatalDivisionalChart(
            horoscope: horoscope,
            chart: chart,
            reckonDivisionalLongitudesFromEndWhenReverseReckoningSigns: options.reckonDivisionalLongitudesFromEndWhenReverseReckoningSigns
        )
        let domain = eventType.flatMap { options.eventDomains.domain(for: $0) }
        let roles = NatalRoles(chart: natal, eventDomain: domain)
        let yogaScanner = YogaScanner(catalog: options.yogaCatalog)
        let points = natal.sensitivePoints()

        var findings: [Finding] = []
        var observations: [any AnalysisObservation] = [
            TextAnalysisObservation(
                id: "inputs",
                category: .inputs,
                title: "Inputs",
                summary: "Chart \(chart.identifier), ayanamsa Pushya-paksha, event type \(eventType?.rawValue ?? "unspecified").",
                confidence: .certain
            ),
            TextAnalysisObservation(
                id: "natal.snapshot",
                category: .natalSnapshot,
                title: "Natal Foundation",
                summary: "The analyzer projected Lagna and the nine grahas into \(chart.identifier) and prepared \(points.count) sensitive points.",
                confidence: .certain
            ),
        ]

        for anchor in anchors {
            let projections = projectionsForAnchor(anchor, chart: chart)
            var contacts: [ContactFinding] = []

            for projection in projections {
                for point in points {
                    guard let contact = ParashariAspect.contact(
                        from: projection.divisionalLongitude.ecliptic,
                        to: point.longitude.ecliptic,
                        orb: options.orb
                    ) else { continue }
                    contacts.append(ContactFinding(
                        transitBody: projection.body,
                        natalPoint: point,
                        contact: contact,
                        roleLabels: point.body.map { roles.labels(for: $0) } ?? point.roles
                    ))
                }
            }

            guard !contacts.isEmpty else { continue }

            var yogaMatches: [YogaMatch] = []
            if anchor.bodies.count >= 2 {
                yogaMatches += yogaScanner.rajaYogaMatch(between: anchor.bodies[0], and: anchor.bodies[1], in: natal).map { [$0] } ?? []
            }
            yogaMatches += Array(yogaScanner.scan(natal).prefix(3))

            let significance = contacts.first.map { contact in
                options.eventDomains.significance(
                    for: eventType ?? .body,
                    contactedPoint: roles.description(for: contact.natalPoint),
                    anchorDescription: anchor.description
                )
            }

            let finding = Finding(
                anchor: anchor,
                chart: chart,
                projections: projections,
                contacts: contacts,
                yogaMatches: yogaMatches,
                significance: significance
            )
            findings.append(finding)
            observations.append(contentsOf: self.observations(for: finding))
        }

        return AnalysisResult(
            title: title,
            horoscope: horoscope,
            eventMoment: eventMoment,
            eventType: eventType,
            chart: natal,
            anchors: anchors,
            findings: findings,
            observations: observations
        )
    }

    private func projectionsForAnchor(_ anchor: AnchorMoment, chart: DivisionalChart) -> [TransitProjection] {
        anchor.bodies.compactMap { body in
            guard let rasi = anchor.rasiLongitudes[body] else { return nil }
            if let projected = divisionalOverride(for: body, in: chart, anchor: anchor) {
                return TransitProjection(
                    body: body,
                    rasiLongitude: rasi,
                    divisionalLongitude: DivisionalLongitude(
                        chart: chart,
                        sign: projected.toZodiacSignNumber(),
                        degreesInSign: projected.value - projected.toZodiacSignBase()
                    )
                )
            }
            return TransitProjection(
                body: body,
                rasiLongitude: rasi,
                divisionalLongitude: DivisionalLongitude(
                    source: rasi,
                    chart: chart,
                    reckonDivisionalLongitudesFromEndWhenReverseReckoningSigns: options.reckonDivisionalLongitudesFromEndWhenReverseReckoningSigns
                )
            )
        }
    }

    private func divisionalOverride(for body: GrahaId, in chart: DivisionalChart, anchor: AnchorMoment) -> Degree? {
        let keys = [chart.identifier, chart.kind.rawValue]
        for key in keys {
            if let projected = anchor.divisionalLongitudes[key]?[body] {
                return projected
            }
        }
        return nil
    }

    private func observations(for finding: Finding) -> [any AnalysisObservation] {
        var observations: [any AnalysisObservation] = [
            TextAnalysisObservation(
                id: "anchor.\(finding.id)",
                category: .anchor,
                title: "Anchor Moment",
                summary: finding.anchor.description,
                detail: finding.anchor.note,
                confidence: .certain
            ),
            TextAnalysisObservation(
                id: "projection.\(finding.id)",
                category: .projection,
                title: "Divisional Projection",
                summary: finding.projections.map {
                    "\(NatalDivisionalChart.displayName($0.body)) -> \($0.divisionalLongitude.formattedPVR())"
                }.joined(separator: "; "),
                confidence: .certain
            ),
        ]

        for contact in finding.contacts {
            observations.append(TextAnalysisObservation(
                id: "contact.\(finding.id).\(contact.transitBody.rawValue).\(contact.natalPoint.id)",
                category: .contact,
                title: "Contact With Sensitive Point",
                summary: "\(NatalDivisionalChart.displayName(contact.transitBody)) \(contact.contact.aspect.displayName) \(contact.natalPoint.label) at \(contact.natalPoint.longitude.formattedPVR()) (orb \(contact.contact.orb.formattedDMS())).",
                detail: contact.roleLabels.isEmpty ? nil : "Natal role: \(contact.roleLabels.joined(separator: ", ")).",
                confidence: .likely
            ))
            if !contact.roleLabels.isEmpty {
                observations.append(TextAnalysisObservation(
                    id: "role.\(finding.id).\(contact.natalPoint.id)",
                    category: .role,
                    title: "Natal Role",
                    summary: "\(contact.natalPoint.label) carries: \(contact.roleLabels.joined(separator: ", ")).",
                    confidence: .certain
                ))
            }
        }

        if !finding.yogaMatches.isEmpty {
            observations.append(TextAnalysisObservation(
                id: "yoga.\(finding.id)",
                category: .yoga,
                title: "Yoga Context",
                summary: finding.yogaMatches.map { $0.definition.name }.joined(separator: ", "),
                detail: finding.yogaMatches.map { "\($0.definition.name): \($0.definition.definition)" }.joined(separator: "\n"),
                confidence: .likely,
                preformatted: finding.yogaMatches.flatMap(\.trace).joined(separator: "\n")
            ))
        }

        if let significance = finding.significance {
            observations.append(TextAnalysisObservation(
                id: "significance.\(finding.id)",
                category: .significance,
                title: "Event Significance",
                summary: significance,
                confidence: .likely
            ))
        }

        return observations
    }
}
