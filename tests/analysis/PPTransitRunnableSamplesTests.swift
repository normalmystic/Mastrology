import Foundation
import Testing
@testable import Mastrology

@Suite("PP transit runnable PDF samples")
struct PPTransitRunnableSamplesTests {
    @Test func allPdfExamplesAreRunnableSamples() throws {
        let samples = PPTransitSamples.all
        #expect(samples.count == 41)
        #expect(samples.map(\.id) == (1...41).map { "Ex\($0)" })

        for sample in samples {
            #expect(!sample.events.isEmpty, "\(sample.id) has no events")
            for event in sample.events {
                #expect(!event.anchors.isEmpty, "\(sample.id) \(event.label ?? "") has no anchors")
                try assertFixtureGeometry(sample: sample, event: event)
                let result = try run(sample: sample, event: event)
                #expect(result.anchors.count == event.anchors.count, "\(sample.id) \(event.label ?? "") did not preserve known anchors")
                if requiresAnalyzerFinding(sample.id) {
                    #expect(!result.findings.isEmpty, "\(sample.id) \(event.label ?? "") produced no analyzer findings")
                    try assertAnalyzerProjections(sample: sample, event: event, result: result)
                }
                #expect(PPTransitReport(result: result, options: options(for: event)).markdown().contains("PP Transit Analysis"))
            }
            if sample.id == "Ex39" || sample.id == "Ex40" || sample.id == "Ex41" {
                let rectification = try #require(sample.rectification, "\(sample.id) is a rectification example but has no expectation")
                #expect(!rectification.favoredLagna.isEmpty)
                #expect(!rectification.window.isEmpty)
                #expect(!rectification.rationale.isEmpty)
            }
        }
    }

    @Test func rectificationSamplesCarryPdfWindows() throws {
        let byId = Dictionary(uniqueKeysWithValues: PPTransitSamples.all.map { ($0.id, $0) })
        #expect(try #require(byId["Ex39"]?.rectification).window == "after 7:25:20 am")
        #expect(try #require(byId["Ex40"]?.rectification).window == "between 10:47:20 pm and 10:50:20 pm")
        #expect(try #require(byId["Ex41"]?.rectification).window == "before 5:09:42 am")
    }

    private func run(sample: PPTransitSample, event: PPTransitSampleEvent) throws -> AnalysisResult {
        PPTransitSystem(options: options(for: event)).explain(
            title: "\(sample.id) \(sample.title)",
            birth: sample.birth,
            eventMoment: event.eventMoment,
            eventType: event.eventType,
            varga: event.anchors.first?.varga,
            knownAnchors: try event.anchors.map(anchorMoment(from:))
        )
    }

    private func options(for event: PPTransitSampleEvent) -> PPTransitOptions {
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

    private func anchorMoment(from expected: ExpectedAnchor) throws -> AnchorMoment {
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

    private func assertFixtureGeometry(sample: PPTransitSample, event: PPTransitSampleEvent) throws {
        for anchor in event.anchors {
            #expect(anchor.bodies.count == anchor.rasiLongitudes.count, "\(sample.id) \(event.label ?? "") body/rasi count mismatch")
            #expect(anchor.bodies.count == anchor.transitDivLongitudes.count, "\(sample.id) \(event.label ?? "") body/divisional count mismatch")
            for expectedContact in anchor.contacts {
                let transitIndex = try #require(anchor.bodies.firstIndex(of: expectedContact.transitBody), "\(sample.id) missing transit body \(expectedContact.transitBody)")
                let transit = try degree(anchor.transitDivLongitudes[transitIndex])
                let natal = try degree(expectedContact.natalDivLongitude)
                let actualAspect = try #require(ParashariAspect.aspectKind(from: transit, to: natal), "\(sample.id) no aspect for \(expectedContact.transitBody) -> \(expectedContact.natalPoint)")
                #expect(actualAspect == expectedContact.aspect, "\(sample.id) expected \(expectedContact.aspect) for \(expectedContact.transitBody) -> \(expectedContact.natalPoint), got \(actualAspect)")
                let allowedOrb = expectedContact.orbOverride ?? ParashariAspect.defaultOrb
                let orb = ParashariAspect.degreesInSignOrb(transit, natal)
                #expect(orb.value <= allowedOrb.value + 0.02, "\(sample.id) orb \(orb.value) exceeds \(allowedOrb.value) for \(expectedContact.transitBody) -> \(expectedContact.natalPoint)")
                #expect(!expectedContact.natalRole.isEmpty, "\(sample.id) missing natal role text")
            }
        }
    }

    private func assertAnalyzerProjections(sample: PPTransitSample, event: PPTransitSampleEvent, result: AnalysisResult) throws {
        for expectedAnchor in event.anchors {
            let matching = result.findings.filter { $0.anchor.kind == expectedAnchor.kind && $0.anchor.bodies == expectedAnchor.bodies }
            let finding = try #require(matching.first, "\(sample.id) \(event.label ?? "") missing finding for \(expectedAnchor.kind) \(expectedAnchor.bodies)")
            let actual = finding.projections.map { $0.divisionalLongitude.formattedPVR() }
            #expect(actual == expectedAnchor.transitDivLongitudes, "\(sample.id) analyzer projections \(actual) != \(expectedAnchor.transitDivLongitudes)")
        }
    }

    private func requiresAnalyzerFinding(_ sampleId: String) -> Bool {
        ["Ex7", "Ex17", "Ex34"].contains(sampleId)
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
