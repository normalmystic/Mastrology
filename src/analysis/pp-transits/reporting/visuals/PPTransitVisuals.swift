import Foundation

/// Reusable, grayscale-safe visual building blocks for PP transit reports.
///
/// Everything here is emitted through the standard `TextReport` block API
/// (`DataSection`, `DataTable`, and `SVGDocument` strings), so the same report
/// renders correctly as Markdown, visual HTML, and print HTML. The crux of print
/// support is that the print theme applies `filter: grayscale(100%)` to every
/// chart: each SVG below differentiates meaning by text label, marker shape, and
/// dashed vs solid stroke — never by colour alone.
public enum PPTransitVisuals {
    // MARK: - Summary card

    /// A scannable key/value header summarising the whole reading.
    public static func summaryCard(_ ctx: AnalysisContext) -> DataSection {
        let result = ctx.result
        var section = DataSection(title: "At a glance")

        section.add("Event", capitalizedFirst(eventNoun(ctx)))
        section.add("Native", result.horoscope.name.isEmpty ? "the native" : result.horoscope.name)

        let birth = result.horoscope.moment
        section.add("Birth", "\(birth.formattedDate()) \(birth.formattedTime()), \(birth.place.name)")
        section.add("Chart", chartLabel(result.chart.chart))

        if let anchor = result.findings.first?.anchor ?? result.anchors.first {
            section.add("Principle", anchor.kind.principleName)
            section.add("Anchor", "\(anchor.description) on \(anchor.foundMoment.formattedDate())")
            if let event = result.eventMoment {
                section.add("Anchor \u{2192} event", dateDistance(from: anchor.foundMoment, to: event))
            }
        }

        if let contact = result.findings.first?.contacts.first {
            section.add(
                "Primary contact",
                "\(NatalDivisionalChart.displayName(contact.transitBody)) "
                    + "\(contact.contact.aspect.displayName) natal \(contact.natalPoint.label) "
                    + "(orb \(contact.contact.orb.formattedDMS()))"
            )
        }

        section.add(
            "Outcome",
            result.findings.isEmpty
                ? "No within-orb contact modeled yet"
                : "Within-orb contact confirmed"
        )

        return section
    }

    // MARK: - Multi-trigger roll-up

    /// A compact one-row-per-finding table shown when a report carries more than
    /// one trigger, so the reader can scan all triggers before the prose.
    public static func triggerRollup(_ findings: [Finding]) -> DataTable? {
        guard findings.count > 1 else { return nil }
        var table = DataTable(
            columns: [
                DataTable.Column("#", width: 3, alignment: .right),
                DataTable.Column("Anchor", width: 30),
                DataTable.Column("Date", width: 14),
                DataTable.Column("Contact", width: 26),
                DataTable.Column("Aspect", width: 14),
            ],
            reportCaption: "Triggers in this reading"
        )
        for (index, finding) in findings.enumerated() {
            let contact = finding.contacts.first
            let contactText = contact.map { "natal \($0.natalPoint.label)" } ?? "no modeled contact"
            let aspectText = contact?.contact.aspect.displayName ?? "—"
            table.addRow([
                "\(index + 1)",
                finding.anchor.description,
                finding.anchor.foundMoment.formattedDate(),
                contactText,
                aspectText,
            ])
        }
        return table
    }

    // MARK: - Anchor → event timeline

    /// A three-stop schematic (Birth → Anchor → Event) with dates and the
    /// anchor-to-event gap. Differentiated by marker shape, not colour.
    public static func anchorTimelineSVG(
        birthDate: String,
        anchorDate: String,
        eventDate: String?,
        gap: String?
    ) -> String {
        let width = 720
        let height = 140
        var svg = SVGDocument(width: width, height: height)

        let baselineY = 74.0
        let leftX = 80.0
        let rightX = 640.0
        let midX = (leftX + rightX) / 2.0

        svg.line(x1: leftX, y1: baselineY, x2: rightX, y2: baselineY, stroke: "black", strokeWidth: 2)

        // Birth — open circle.
        svg.circle(cx: leftX, cy: baselineY, radius: 8, stroke: "black", fill: "white", strokeWidth: 2)
        svg.text("Birth", x: leftX, y: 42, anchor: "middle", fontSize: 13)
        svg.text(birthDate, x: leftX, y: 104, anchor: "middle", fontSize: 11)

        // Anchor — filled circle (the trigger).
        svg.circle(cx: midX, cy: baselineY, radius: 8, stroke: "black", fill: "black", strokeWidth: 2)
        svg.text("Anchor", x: midX, y: 42, anchor: "middle", fontSize: 13)
        svg.text(anchorDate, x: midX, y: 104, anchor: "middle", fontSize: 11)

        if let eventDate {
            // Event — open square.
            svg.rectangle(x: rightX - 8, y: baselineY - 8, width: 16, height: 16, stroke: "black", fill: "white", strokeWidth: 2)
            svg.text("Event", x: rightX, y: 42, anchor: "middle", fontSize: 13)
            svg.text(eventDate, x: rightX, y: 104, anchor: "middle", fontSize: 11)

            if let gap {
                let gapX = (midX + rightX) / 2.0
                svg.line(x1: midX, y1: baselineY, x2: rightX, y2: baselineY, stroke: "black", strokeWidth: 2, dash: [5, 4])
                svg.text(gap, x: gapX, y: 60, anchor: "middle", fontSize: 11)
            }
        }

        return svg.rendered()
    }

    // MARK: - Divisional contact diagram

    /// A South-Indian sign grid showing transit projections (`T:`), the contacted
    /// natal points (`N:` + `*`), and dashed aspect lines between them. All marks
    /// are black; meaning is carried by prefix, marker, and dash pattern.
    public static func contactDiagramSVG(_ finding: Finding) -> String {
        let cell = 86.0
        let origin = 20.0
        let side = cell * 4.0
        let total = Int(side + origin * 2.0)
        var svg = SVGDocument(width: total, height: total)

        // Border sign cells + empty centre.
        for sign in 1...12 {
            let (col, row) = Self.southIndianCell(sign)
            let x = origin + Double(col) * cell
            let y = origin + Double(row) * cell
            svg.rectangle(x: x, y: y, width: cell, height: cell, stroke: "black", fill: "white", strokeWidth: 1)
            svg.text(
                DivisionalLongitude.signAbbreviation(sign),
                x: x + 5,
                y: y + 14,
                anchor: "start",
                fontSize: 10
            )
        }
        // Empty centre block (cols 1-2, rows 1-2).
        svg.rectangle(x: origin + cell, y: origin + cell, width: cell * 2, height: cell * 2, stroke: "black", fill: "white", strokeWidth: 1)
        svg.text(finding.chart.identifier, x: origin + side / 2.0, y: origin + side / 2.0, anchor: "middle", fontSize: 16)

        // Group occupants by sign.
        var transitsBySign: [Int: [String]] = [:]
        for projection in finding.projections {
            let abbreviation = String(NatalDivisionalChart.displayName(projection.body).prefix(2))
            transitsBySign[projection.divisionalLongitude.sign, default: []].append("T:\(abbreviation)")
        }
        var natalsBySign: [Int: [String]] = [:]
        for contact in uniqueContacts(finding.contacts) {
            let label = String(contact.natalPoint.label.prefix(3))
            natalsBySign[contact.natalPoint.longitude.sign, default: []].append("N:\(label)*")
        }

        // Dashed aspect lines between transit sign and contacted natal sign.
        for contact in finding.contacts {
            guard let projection = finding.projections.first(where: { $0.body == contact.transitBody }) else { continue }
            let from = Self.cellCenter(projection.divisionalLongitude.sign, cell: cell, origin: origin)
            let to = Self.cellCenter(contact.natalPoint.longitude.sign, cell: cell, origin: origin)
            guard from != to else { continue }
            svg.line(x1: from.x, y1: from.y, x2: to.x, y2: to.y, stroke: "black", strokeWidth: 1, dash: [4, 3])
        }

        // Occupant labels.
        for sign in 1...12 {
            let labels = (transitsBySign[sign] ?? []) + (natalsBySign[sign] ?? [])
            guard !labels.isEmpty else { continue }
            let center = Self.cellCenter(sign, cell: cell, origin: origin)
            svg.multilineText(labels.joined(separator: "\n"), x: center.x, y: center.y + 6, anchor: "middle", fontSize: 11)
        }

        return svg.rendered()
    }

    // MARK: - Signature card

    /// The one-line signature broken into a labelled card, distinct from prose.
    public static func signatureCard(_ ctx: AnalysisContext, signature: String) -> DataSection {
        var section = DataSection(title: "Signature")
        let result = ctx.result
        section.add("Chart", result.chart.chart.identifier)

        if let finding = result.findings.first {
            let actors = finding.anchor.bodies.map(NatalDivisionalChart.displayName).joined(separator: " + ")
            section.add("Trigger", "\(actors) \(finding.anchor.kind.displayName)")
            if let contact = finding.contacts.first {
                section.add("Contact", "\(contact.contact.aspect.displayName) on natal \(contact.natalPoint.label)")
            }
            if let yoga = finding.yogaMatches.first?.definition.name {
                section.add("Yoga", yoga)
            }
        }

        section.add("Outcome", capitalizedFirst(eventNoun(ctx)))
        section.addDivider()
        section.add("Signature", signature)
        return section
    }

    // MARK: - Rectification card

    /// Renders the rectification guidance carried on the result, when present.
    /// The title is left blank because the composer already emits a section
    /// heading for this block.
    public static func rectificationCard(_ note: String) -> DataSection {
        var section = DataSection()
        section.add("Guidance", note)
        return section
    }

    // MARK: - Layout helpers

    private static func southIndianCell(_ sign: Int) -> (col: Int, row: Int) {
        switch DivisionalLongitude.normalizedSign(sign) {
        case 12: return (0, 0)
        case 1: return (1, 0)
        case 2: return (2, 0)
        case 3: return (3, 0)
        case 4: return (3, 1)
        case 5: return (3, 2)
        case 6: return (3, 3)
        case 7: return (2, 3)
        case 8: return (1, 3)
        case 9: return (0, 3)
        case 10: return (0, 2)
        default: return (0, 1) // Aquarius (11)
        }
    }

    private static func cellCenter(_ sign: Int, cell: Double, origin: Double) -> (x: Double, y: Double) {
        let (col, row) = southIndianCell(sign)
        return (origin + Double(col) * cell + cell / 2.0, origin + Double(row) * cell + cell / 2.0)
    }

    private static func uniqueContacts(_ contacts: [ContactFinding]) -> [ContactFinding] {
        var seen: Set<String> = []
        var result: [ContactFinding] = []
        for contact in contacts where seen.insert(contact.natalPoint.id).inserted {
            result.append(contact)
        }
        return result
    }

    // MARK: - Text helpers

    static func chartLabel(_ chart: DivisionalChart) -> String {
        "\(chart.identifier) (D-\(chart.divisions))"
    }

    static func eventNoun(_ ctx: AnalysisContext) -> String {
        ctx.result.eventType?.rawValue.replacingOccurrences(of: "-", with: " ") ?? "the event"
    }

    static func capitalizedFirst(_ value: String) -> String {
        guard let first = value.first else { return value }
        return first.uppercased() + value.dropFirst()
    }

    static func dateDistance(from anchor: Moment, to event: Moment) -> String {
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
