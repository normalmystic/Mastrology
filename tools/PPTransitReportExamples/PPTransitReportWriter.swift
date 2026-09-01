import Foundation
import Mastrology

enum PPTransitReportWriter {
    struct ReportEntry: Sendable {
        let stem: String
        let sampleID: String
        let eventLabel: String?
        let result: AnalysisResult
        let options: PPTransitOptions
    }

    @discardableResult
    static func writeAll(
        to folderURL: URL,
        progress: ((String) -> Void)? = nil
    ) throws -> [URL] {
        try FileManager.default.createDirectory(at: folderURL, withIntermediateDirectories: true)

        var written: [URL] = []
        var indexLines: [String] = [
            "# PP Transit Analysis Reports",
            "",
            "Generated from `PPTransitSamples.all` (41 PDF examples).",
            "Each report is emitted as Markdown, visual HTML (themed, interactive), and",
            "print HTML (grayscale, paginated).",
            "",
            "| Sample | Event | Markdown | Visual HTML | Print HTML |",
            "| --- | --- | --- | --- | --- |",
        ]

        for entry in try entries() {
            progress?(entry.stem)

            let markdownURL = folderURL.appendingPathComponent("\(entry.stem).md")
            let htmlURL = folderURL.appendingPathComponent("\(entry.stem).html")
            let printURL = folderURL.appendingPathComponent("\(entry.stem).print.html")
            let report = PPTransitReport(result: entry.result, options: entry.options)
            let textReport = report.textReport()

            // Each report gets its own image subfolder so Markdown-linked SVGs
            // (named from captions, e.g. navamsa-d-9-contact.svg) never collide
            // across reports that share a chart. HTML embeds SVGs inline.
            written.append(contentsOf: try textReport.writeMarkdown(to: markdownURL, imageDirectoryName: "images/\(entry.stem)"))
            written.append(try textReport.writeHTML(to: htmlURL, mode: .visual))
            written.append(try textReport.writeHTML(to: printURL, mode: .print))

            let eventColumn = entry.eventLabel ?? "—"
            indexLines.append(
                "| \(entry.sampleID) | \(eventColumn) | [\(entry.stem).md](\(entry.stem).md) | [\(entry.stem).html](\(entry.stem).html) | [\(entry.stem).print.html](\(entry.stem).print.html) |"
            )
        }

        let indexURL = folderURL.appendingPathComponent("index.md")
        try indexLines.joined(separator: "\n").write(to: indexURL, atomically: true, encoding: .utf8)
        written.append(indexURL)

        return written
    }

    static func entries() throws -> [ReportEntry] {
        try PPTransitSamples.all.flatMap { sample in
            try sample.events.enumerated().map { index, event in
                let options = options(for: event)
                let system = PPTransitSystem(options: options)
                let baseResult = system.explain(
                    title: reportTitle(sample: sample, event: event, eventIndex: index),
                    birth: sample.birth,
                    eventMoment: event.eventMoment,
                    eventType: event.eventType,
                    varga: event.anchors.first?.varga,
                    knownAnchors: try event.anchors.map(anchorMoment(from:))
                )
                let result = withRectification(baseResult, rectification: sample.rectification)
                return ReportEntry(
                    stem: fileStem(sample: sample, event: event, eventIndex: index),
                    sampleID: sample.id,
                    eventLabel: event.label,
                    result: result,
                    options: options
                )
            }
        }
    }

    private static func withRectification(
        _ result: AnalysisResult,
        rectification: RectificationExpectation?
    ) -> AnalysisResult {
        guard let rectification else { return result }
        let note = "Favoured lagna: \(rectification.favoredLagna) in \(rectification.chart.identifier). "
            + "Suggested window: \(rectification.window). \(rectification.rationale)"
        return AnalysisResult(
            title: result.title,
            horoscope: result.horoscope,
            eventMoment: result.eventMoment,
            eventType: result.eventType,
            chart: result.chart,
            anchors: result.anchors,
            findings: result.findings,
            observations: result.observations,
            rectificationNote: note
        )
    }

    private static func reportTitle(
        sample: PPTransitSample,
        event: PPTransitSampleEvent,
        eventIndex: Int
    ) -> String {
        if let label = event.label {
            return "\(sample.id) \(sample.title) — \(label)"
        }
        if sample.events.count > 1 {
            return "\(sample.id) \(sample.title) — Event \(eventIndex + 1)"
        }
        return "\(sample.id) \(sample.title)"
    }

    private static func fileStem(
        sample: PPTransitSample,
        event: PPTransitSampleEvent,
        eventIndex: Int
    ) -> String {
        let titleSlug = slug(sample.title)
        if let label = event.label {
            return "\(sample.id)-\(titleSlug)-\(slug(label))"
        }
        if sample.events.count > 1 {
            return "\(sample.id)-\(titleSlug)-event-\(eventIndex + 1)"
        }
        return "\(sample.id)-\(titleSlug)"
    }

    private static func slug(_ text: String) -> String {
        let lowered = text.lowercased()
        let allowed = lowered.map { character -> Character in
            if character.isLetter || character.isNumber {
                return character
            }
            if character == " " || character == "-" || character == "/" {
                return "-"
            }
            return "-"
        }
        return String(allowed)
            .replacingOccurrences(of: "--", with: "-")
            .trimmingCharacters(in: CharacterSet(charactersIn: "-"))
    }

    private static func options(for event: PPTransitSampleEvent) -> PPTransitOptions {
        let maxOverride = event.anchors
            .flatMap(\.contacts)
            .compactMap(\.orbOverride?.value)
            .max() ?? ParashariAspect.defaultOrb.value
        return PPTransitOptions(
            orb: Degree(max(maxOverride, ParashariAspect.defaultOrb.value)),
            includeStationaryAnchors: false,
            includeMutualAspectAnchors: false,
            includeEclipseAnchors: false
        )
    }

    private static func anchorMoment(from expected: ExpectedAnchor) throws -> AnchorMoment {
        var longitudes: [GrahaId: Degree] = [:]
        for (body, rawLongitude) in zip(expected.bodies, expected.rasiLongitudes) {
            longitudes[body] = try degree(rawLongitude)
        }
        var divisional: [GrahaId: Degree] = [:]
        for (body, rawLongitude) in zip(expected.bodies, expected.transitDivLongitudes) {
            divisional[body] = try degree(rawLongitude)
        }
        return AnchorMoment(
            kind: expected.kind,
            bodies: expected.bodies,
            foundUT: 0,
            foundMoment: expected.date,
            rasiLongitudes: longitudes,
            divisionalLongitudes: [expected.varga.identifier: divisional]
        )
    }

    private static func degree(_ raw: String) throws -> Degree {
        let text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        let minuteText = String(text.suffix(2))
        let signText = String(text.dropLast(2).suffix(2))
        let degreeText = String(text.dropLast(4))
        guard let sign = signNumber(signText) else {
            throw PPTransitReportWriterError.invalidSign(signText, in: raw)
        }
        guard let degrees = Double(degreeText) else {
            throw PPTransitReportWriterError.invalidDegree(raw)
        }
        guard let minutes = Double(minuteText) else {
            throw PPTransitReportWriterError.invalidMinute(raw)
        }
        return Degree(Double(sign - 1) * 30.0 + degrees + minutes / 60.0)
    }

    private static func signNumber(_ abbreviation: String) -> Int? {
        switch abbreviation {
        case "Ar": return 1
        case "Ta": return 2
        case "Ge": return 3
        case "Cn": return 4
        case "Le": return 5
        case "Vi": return 6
        case "Li": return 7
        case "Sc": return 8
        case "Sg": return 9
        case "Cp": return 10
        case "Aq": return 11
        case "Pi": return 12
        default: return nil
        }
    }
}

enum PPTransitReportWriterError: Error, CustomStringConvertible {
    case invalidSign(String, in: String)
    case invalidDegree(String)
    case invalidMinute(String)

    var description: String {
        switch self {
        case let .invalidSign(sign, raw):
            return "Unknown sign abbreviation \(sign) in \(raw)"
        case let .invalidDegree(raw):
            return "Bad degree in \(raw)"
        case let .invalidMinute(raw):
            return "Bad minute in \(raw)"
        }
    }
}
