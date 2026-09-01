import Foundation
import Mastrology

private enum ScenarioError: Error, CustomStringConvertible {
    case missingFinding
    case missingExpectedContact
    case missingScannedJupiterAnchor
    case missingExpectedNarrative(String)
    case invalidLongitude(String)

    var description: String {
        switch self {
        case .missingFinding:
            "Expected Ex14-style custom scenario to produce at least one finding."
        case .missingExpectedContact:
            "Expected Stationary Jupiter in D-10 to contact natal Mars by conjunction."
        case .missingScannedJupiterAnchor:
            "Expected scan mode to discover a Stationary Jupiter anchor in the Ex14 window."
        case .missingExpectedNarrative(let text):
            "Generated report did not contain expected narrative text: \(text)"
        case .invalidLongitude(let raw):
            "Could not parse longitude string: \(raw)"
        }
    }
}

private var defaultOutputURL: URL {
    URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent() // tools/PPTransitCustomScenario
        .deletingLastPathComponent() // tools
        .deletingLastPathComponent() // repo root
        .appendingPathComponent("outputs", isDirectory: true)
        .appendingPathComponent("analysis-reports", isDirectory: true)
        .appendingPathComponent("custom-scenario-ex14", isDirectory: true)
}

private let stem = "custom-scenario-ex14-sudden-limelight"
private let scanStem = "custom-scenario-ex14-sudden-limelight-scan"

private let calcuttaLMT = Place(
    "Calcutta",
    longitude: 88.5,
    latitude: 22.666667,
    timezoneOffsetHours: 5.9
)

private let birth = BirthInput(
    name: "Swami Vivekananda",
    year: 1863,
    month: 1,
    day: 12,
    hour: 18,
    minute: 32,
    second: 50,
    place: calcuttaLMT
)

private let eventMoment = Moment(1893, 9, 11, 12, 0, 0, calcuttaLMT)
private let anchorMoment = Moment(1893, 9, 19, 12, 0, 0, calcuttaLMT)

private let knownAnchor = AnchorMoment(
    kind: .stationary,
    bodies: [.jupiter],
    foundUT: 0,
    foundMoment: anchorMoment,
    rasiLongitudes: [
        .jupiter: try degree("10Ta13"),
    ],
    divisionalLongitudes: [
        DivisionalChart.dasamsaJHora.identifier: [
            .jupiter: try degree("17Ge46"),
        ],
    ],
    note: "Custom scenario based on Ex14 Sudden Limelight fixture."
)

private let options = PPTransitOptions(
    // Ex14 intentionally needs a relaxed orb: the fixture notes the computed
    // contact is slightly looser than the default 3 degrees.
    orb: Degree(3.2),
    includeStationaryAnchors: false,
    includeMutualAspectAnchors: false,
    includeEclipseAnchors: false
)

private let scanOptions = PPTransitOptions(
    orb: Degree(3.2),
    includeStationaryAnchors: true,
    includeMutualAspectAnchors: false,
    includeEclipseAnchors: false
)

private struct ScenarioRun {
    let written: [URL]
    let comparison: ScanComparison
}

private struct ScanComparison {
    let exactMatch: Bool
    let lines: [String]
}

@MainActor
private func run() throws -> ScenarioRun {
    let explainResult = explain()
    let scanResult = scan()

    try validate(explainResult)
    try validateScan(scanResult)

    let explainReport = PPTransitReport(result: explainResult, options: options).textReport()
    let explainMarkdown = explainReport.markdown()
    try validate(markdown: explainMarkdown)

    let scanReport = PPTransitReport(result: scanResult, options: scanOptions).textReport()
    let comparison = compareScanToExplain(scanResult)

    try FileManager.default.createDirectory(at: defaultOutputURL, withIntermediateDirectories: true)

    let markdownURL = defaultOutputURL.appendingPathComponent("\(stem).md")
    let visualURL = defaultOutputURL.appendingPathComponent("\(stem).html")
    let printURL = defaultOutputURL.appendingPathComponent("\(stem).print.html")
    let scanMarkdownURL = defaultOutputURL.appendingPathComponent("\(scanStem).md")
    let scanVisualURL = defaultOutputURL.appendingPathComponent("\(scanStem).html")
    let scanPrintURL = defaultOutputURL.appendingPathComponent("\(scanStem).print.html")

    var written: [URL] = []
    written.append(contentsOf: try explainReport.writeMarkdown(
        to: markdownURL,
        imageDirectoryName: "images/\(stem)"
    ))
    written.append(try explainReport.writeHTML(to: visualURL, mode: .visual))
    written.append(try explainReport.writeHTML(to: printURL, mode: .print))
    written.append(markdownURL)

    written.append(contentsOf: try scanReport.writeMarkdown(
        to: scanMarkdownURL,
        imageDirectoryName: "images/\(scanStem)"
    ))
    written.append(try scanReport.writeHTML(to: scanVisualURL, mode: .visual))
    written.append(try scanReport.writeHTML(to: scanPrintURL, mode: .print))
    written.append(scanMarkdownURL)

    return ScenarioRun(written: written, comparison: comparison)
}

private func explain() -> AnalysisResult {
    PPTransitSystem(options: options).explain(
        title: "Custom Scenario Ex14 - Sudden Limelight",
        birth: birth,
        eventMoment: eventMoment,
        eventType: .fame,
        varga: .dasamsaJHora,
        knownAnchors: [knownAnchor]
    )
}

private func scan() -> AnalysisResult {
    PPTransitSystem(options: scanOptions).scan(
        title: "Custom Scenario Ex14 - Sudden Limelight Scan",
        birth: birth,
        from: Moment(1893, 9, 1, 0, 0, 0, calcuttaLMT),
        to: Moment(1893, 10, 1, 0, 0, 0, calcuttaLMT),
        eventType: .fame,
        varga: .dasamsaJHora
    )
}

private func validate(_ result: AnalysisResult) throws {
    guard let finding = result.findings.first else {
        throw ScenarioError.missingFinding
    }
    let hasExpectedContact = finding.contacts.contains { contact in
        contact.transitBody == .jupiter
            && contact.natalPoint.label == "Mars"
            && contact.contact.aspect == .conjunction
            && contact.roleLabels.contains("yogakaraka")
    }
    guard hasExpectedContact else {
        throw ScenarioError.missingExpectedContact
    }
}

private func validateScan(_ result: AnalysisResult) throws {
    guard result.anchors.contains(where: { $0.kind == .stationary && $0.bodies == [.jupiter] }) else {
        throw ScenarioError.missingScannedJupiterAnchor
    }
}

private func compareScanToExplain(_ scanResult: AnalysisResult) -> ScanComparison {
    let exactMatch = hasExpectedJupiterMarsContact(scanResult)
    let scannedAnchor = scanResult.anchors.first { $0.kind == .stationary && $0.bodies == [.jupiter] }
    let scannedRasi = scannedAnchor?.rasiLongitudes[.jupiter]
    let scannedProjection = scannedRasi.map {
        DivisionalLongitude(
            source: $0,
            chart: .dasamsaJHora,
            reckonDivisionalLongitudesFromEndWhenReverseReckoningSigns: scanOptions.reckonDivisionalLongitudesFromEndWhenReverseReckoningSigns
        ).formattedPVR()
    } ?? "n/a"
    let scannedRasiText = scannedRasi.map(formattedZodiac) ?? "n/a"

    let lines = [
        "Scan discovered Stationary Jupiter: \(scannedAnchor == nil ? "no" : "yes")",
        "Scan Jupiter rasi longitude: \(scannedRasiText)",
        "Scan computed D-10 projection: \(scannedProjection)",
        "Known-anchor explain D-10 override: 17Ge46",
        "Exact explain contact reproduced by scan: \(exactMatch ? "yes" : "no")",
        exactMatch
            ? "Scan produced the same Jupiter -> natal Mars conjunction as the known-anchor explain run."
            : "Scan did not reproduce the exact Ex14 explain contact because automatic scan uses computed rasi -> D-10 projection, while the explain example supplies the Ex14/JHora D-10 override.",
    ]
    return ScanComparison(exactMatch: exactMatch, lines: lines)
}

private func hasExpectedJupiterMarsContact(_ result: AnalysisResult) -> Bool {
    result.findings.contains { finding in
        finding.anchor.kind == .stationary
            && finding.anchor.bodies == [.jupiter]
            && finding.contacts.contains { contact in
                contact.transitBody == .jupiter
                    && contact.natalPoint.label == "Mars"
                    && contact.contact.aspect == .conjunction
                    && contact.roleLabels.contains("yogakaraka")
            }
    }
}

private func validate(markdown: String) throws {
    let expectedSnippets = [
        "Jupiter stationary transit",
        "Contact With Sensitive Point",
        "conjunction contact to natal Mars",
        "fame",
        "Within-orb contact confirmed",
    ]
    for snippet in expectedSnippets where !markdown.contains(snippet) {
        throw ScenarioError.missingExpectedNarrative(snippet)
    }
}

private func degree(_ raw: String) throws -> Degree {
    let text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    let minuteText = String(text.suffix(2))
    let signText = String(text.dropLast(2).suffix(2))
    let degreeText = String(text.dropLast(4))
    guard let sign = signNumber(signText),
          let degrees = Double(degreeText),
          let minutes = Double(minuteText)
    else {
        throw ScenarioError.invalidLongitude(raw)
    }
    return Degree(Double(sign - 1) * 30.0 + degrees + minutes / 60.0)
}

private func formattedZodiac(_ degree: Degree) -> String {
    let sign = degree.toZodiacSignNumber()
    let degreesInSign = degree.value - degree.toZodiacSignBase()
    let roundedMinutes = Int((degreesInSign * 60.0).rounded())
    let d = roundedMinutes / 60
    let m = roundedMinutes % 60
    return String(format: "%d%@%02d", d, DivisionalLongitude.signAbbreviation(sign), m)
}

private func signNumber(_ abbreviation: String) -> Int? {
    switch abbreviation {
    case "Ar": 1
    case "Ta": 2
    case "Ge": 3
    case "Cn": 4
    case "Le": 5
    case "Vi": 6
    case "Li": 7
    case "Sc": 8
    case "Sg": 9
    case "Cp": 10
    case "Aq": 11
    case "Pi": 12
    default: nil
    }
}

do {
    let run = try run()
    print("Custom Ex14 scenario produced the expected Stationary Jupiter -> D-10 Mars contact.")
    print("")
    print("Scan comparison:")
    for line in run.comparison.lines {
        print("- \(line)")
    }
    print("")
    print("Wrote \(run.written.count) files to \(defaultOutputURL.path):")
    for url in run.written {
        print("- \(url.lastPathComponent)")
    }
} catch {
    FileHandle.standardError.write(Data("Custom Ex14 scenario failed: \(error)\n".utf8))
    Foundation.exit(1)
}
