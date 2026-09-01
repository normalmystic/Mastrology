import Foundation
import Testing
@testable import Mastrology

@Suite("PP transit custom scenario")
struct PPTransitCustomScenarioTests {
    @Test func ex14CustomExplainProducesExpectedNarrativeAndReports() throws {
        let result = try explainResult()
        try assertEx14Finding(result)

        let report = PPTransitReport(result: result, options: options)
        let markdown = report.markdown()
        #expect(markdown.contains("Jupiter stationary transit"))
        #expect(markdown.contains("Contact With Sensitive Point"))
        #expect(markdown.contains("conjunction contact to natal Mars"))
        #expect(markdown.contains("Within-orb contact confirmed"))
        #expect(markdown.contains("Significance for fame"))

        let visualHTML = report.html(mode: .visual)
        #expect(visualHTML.contains("report--visual"))
        #expect(visualHTML.contains("<svg"))
        #expect(visualHTML.contains("T:Ju"))
        #expect(visualHTML.contains("N:Mar*"))

        let printHTML = report.html(mode: .print)
        #expect(printHTML.contains("report--print"))
        #expect(printHTML.contains("grayscale(100%)"))
        #expect(printHTML.contains("<svg"))
    }

    @Test func ex14CustomScanDiscoversStationaryJupiterContactWithJHoraDasamsa() throws {
        let start = Moment(1893, 9, 1, 0, 0, 0, calcuttaLMT)
        let end = Moment(1893, 10, 1, 0, 0, 0, calcuttaLMT)
        let scanOptions = PPTransitOptions(
            orb: Degree(3.2),
            includeStationaryAnchors: true,
            includeMutualAspectAnchors: false,
            includeEclipseAnchors: false
        )

        let result = PPTransitSystem(options: scanOptions).scan(
            title: "Custom Ex14 scan",
            birth: birth,
            from: start,
            to: end,
            eventType: .fame,
            varga: .dasamsaJHora
        )

        let jupiterAnchor = try #require(result.anchors.first { $0.kind == .stationary && $0.bodies == [.jupiter] })
        #expect(jupiterAnchor.rasiLongitudes[.jupiter] != nil)

        #expect(result.findings.contains { finding in
            finding.anchor.kind == .stationary
                && finding.anchor.bodies == [.jupiter]
                && finding.contacts.contains { contact in
                    contact.transitBody == .jupiter
                        && contact.natalPoint.label == "Mars"
                        && contact.contact.aspect == .conjunction
                }
        })
    }

    @Test func ex14RectificationCandidateScoresAtLeastAsWellAsNearbyTime() {
        let exact = birth
        let nearby = BirthInput(
            name: "Swami Vivekananda +20m",
            year: 1863,
            month: 1,
            day: 12,
            hour: 18,
            minute: 52,
            second: 50,
            place: calcuttaLMT
        )
        let event = RectificationEvent(
            title: "Sudden Limelight",
            eventMoment: eventMoment,
            eventType: .fame,
            varga: .dasamsaJHora
        )
        let rectificationOptions = PPTransitOptions(
            orb: Degree(3.2),
            includeStationaryAnchors: true,
            includeMutualAspectAnchors: false,
            includeEclipseAnchors: false
        )

        let results = PPTransitSystem(options: rectificationOptions).rectify(
            title: "Custom Ex14 rectification",
            candidates: [exact, nearby],
            events: [event]
        )

        let exactScore = results.first { $0.horoscope.name == "Swami Vivekananda" }?.findings.count ?? 0
        let nearbyScore = results.first { $0.horoscope.name == "Swami Vivekananda +20m" }?.findings.count ?? 0
        #expect(exactScore > 0)
        #expect(exactScore >= nearbyScore)
    }

    private var calcuttaLMT: Place {
        Place(
            "Calcutta",
            longitude: 88.5,
            latitude: 22.666667,
            timezoneOffsetHours: 5.9
        )
    }

    private var birth: BirthInput {
        BirthInput(
            name: "Swami Vivekananda",
            year: 1863,
            month: 1,
            day: 12,
            hour: 18,
            minute: 32,
            second: 50,
            place: calcuttaLMT
        )
    }

    private var eventMoment: Moment {
        Moment(1893, 9, 11, 12, 0, 0, calcuttaLMT)
    }

    private var anchorMoment: Moment {
        Moment(1893, 9, 19, 12, 0, 0, calcuttaLMT)
    }

    private var options: PPTransitOptions {
        PPTransitOptions(
            orb: Degree(3.2),
            includeStationaryAnchors: false,
            includeMutualAspectAnchors: false,
            includeEclipseAnchors: false
        )
    }

    private func explainResult() throws -> AnalysisResult {
        PPTransitSystem(options: options).explain(
            title: "Custom Scenario Ex14 - Sudden Limelight",
            birth: birth,
            eventMoment: eventMoment,
            eventType: .fame,
            varga: .dasamsaJHora,
            knownAnchors: [try knownAnchor()]
        )
    }

    private func knownAnchor() throws -> AnchorMoment {
        AnchorMoment(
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
    }

    private func assertEx14Finding(_ result: AnalysisResult) throws {
        let finding = try #require(result.findings.first)
        #expect(finding.anchor.kind == .stationary)
        #expect(finding.anchor.bodies == [.jupiter])
        #expect(finding.projections.first?.divisionalLongitude.formattedPVR() == "17Ge46")
        #expect(finding.contacts.contains { contact in
            contact.transitBody == .jupiter
                && contact.natalPoint.label == "Mars"
                && contact.natalPoint.longitude.formattedPVR() == "17Ge11"
                && contact.contact.aspect == .conjunction
                && contact.roleLabels.contains("yogakaraka")
        })
    }

    private func degree(_ raw: String) throws -> Degree {
        let text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        let minuteText = String(text.suffix(2))
        let signText = String(text.dropLast(2).suffix(2))
        let degreeText = String(text.dropLast(4))
        let sign = try #require(signNumber(signText), "Unknown sign abbreviation \(signText)")
        let degrees = try #require(Double(degreeText), "Bad degree in \(raw)")
        let minutes = try #require(Double(minuteText), "Bad minute in \(raw)")
        return Degree(Double(sign - 1) * 30.0 + degrees + minutes / 60.0)
    }

    private func signNumber(_ abbreviation: String) -> Int? {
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
