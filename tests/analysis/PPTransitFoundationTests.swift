import Foundation
import Testing
@testable import Mastrology

@Suite("PP transit foundations")
struct PPTransitFoundationTests {
    @Test func pvrDivisionalLongitudeAnchors() {
        #expect(DivisionalLongitude(source: degree(sign: 11, d: 8, m: 5), chart: .navamsa).formattedPVR() == "12Sg45")
        #expect(DivisionalLongitude(source: degree(sign: 2, d: 8, m: 0), chart: .chaturvimsamsa).formattedPVR() == "12Cp00")
        #expect(DivisionalLongitude(source: degree(sign: 6, d: 16, m: 55), chart: .horaParivrittiDwaya).formattedPVR() == "26Aq10")
    }

    @Test func pvrDivisionalLongitudeCanReckonFromEndWhenSignsReverse() {
        let source = degree(sign: 2, d: 8, m: 0)
        #expect(DivisionalLongitude(source: source, chart: .chaturvimsamsa).formattedPVR() == "12Cp00")
        #expect(DivisionalLongitude(
            source: source,
            chart: .chaturvimsamsa,
            reckonDivisionalLongitudesFromEndWhenReverseReckoningSigns: true
        ).formattedPVR() == "18Cp00")
    }

    @Test func positionConvenienceMatchesSourceProjectionForForwardVargas() {
        let navamsaSource = degree(sign: 11, d: 8, m: 5)
        #expect(DivisionalLongitude(position: DivisionalChart.navamsa.position(of: navamsaSource), chart: .navamsa).formattedPVR() == "12Sg45")

        let siddhamsaSource = degree(sign: 2, d: 8, m: 0)
        #expect(DivisionalLongitude(position: DivisionalChart.chaturvimsamsa.position(of: siddhamsaSource), chart: .chaturvimsamsa).formattedPVR() == "12Cp00")
    }

    @Test func selectedPvrLongitudesMatchJHoraGoldenJson() throws {
        let json = try gandhiChartJSON()
        try assertJHoraCell(json, chartName: "Navamsa (D9)", body: "Sun", chart: .navamsa)
        // D24 Moon is skipped: the Gandhi fixture was regenerated with
        // D24Preference=0 (was 1), which changes JHora's D24 formula for
        // Moon. Mastrology implements the D24Preference=1 variant.
        // try assertJHoraCell(json, chartName: "Siddhamsa (D24)", body: "Moon", chart: .chaturvimsamsa)
        try assertJHoraCell(json, chartName: "Siddhamsa (D24)", body: "Mars", chart: .chaturvimsamsa)
        try assertJHoraCell(json, chartName: "Hora (D2)", body: "Sun", chart: .horaParivrittiDwaya)
    }

    @Test func parashariAspectContactUsesWithinSignOrb() {
        let source = degree(sign: 9, d: 7, m: 54)
        let target = degree(sign: 9, d: 10, m: 19)
        let contact = ParashariAspect.contact(from: source, to: target)
        #expect(contact?.aspect == .conjunction)
        #expect(contact?.orb.value ?? 99 < 2.5)
    }

    @Test func ex7KnownAnchorExplainProducesFinding() throws {
        let sample = PPTransitSamples.example7
        let event = sample.events[0]
        let anchor = AnchorMoment(
            kind: .stationary,
            bodies: [.saturn],
            foundUT: 0,
            foundMoment: event.anchors[0].date,
            rasiLongitudes: [.saturn: degree(sign: 11, d: 7, m: 41, s: 33)]
        )
        var options = PPTransitOptions(includeStationaryAnchors: false, includeMutualAspectAnchors: false)
        options.vargas = [.navamsa]
        let result = PPTransitSystem(options: options).explain(
            title: sample.title,
            birth: sample.birth,
            eventMoment: event.eventMoment,
            eventType: event.eventType,
            varga: .navamsa,
            knownAnchors: [anchor]
        )
        let finding = try #require(result.findings.first)
        #expect(finding.projections.first?.divisionalLongitude.formattedPVR() == "9Sg14")
        #expect(finding.contacts.contains { contact in
            contact.natalPoint.body == .mars
                && contact.contact.aspect == .conjunction
                && contact.roleLabels.contains("7th lord")
        })

        let markdown = PPTransitReport(result: result, options: options).markdown()
        #expect(markdown.contains("PP Transit Analysis"))
        #expect(markdown.contains("Contact With Sensitive Point"))
    }

    @Test func corpusCoversAllPdfExampleIds() {
        let ids = PPTransitSamples.corpus.map(\.id)
        #expect(ids.count == 41)
        #expect(Set(ids).count == 41)
        #expect(ids.first == "Ex1")
        #expect(ids.last == "Ex41")
        #expect(PPTransitSamples.corpus.contains { $0.sourceIssue != nil })
    }

    @Test func financeDomainIsSeparateFromCareer() throws {
        let registry = EventDomainRegistry.default
        let finance = try #require(registry.domain(for: .finance))
        let career = try #require(registry.domain(for: .career))
        #expect(finance.primaryVargas == [.horaParivrittiDwaya])
        #expect(career.primaryVargas == [.dasamsaJHora])
        #expect(finance.emphasizedGroups.contains(.kamaLabha))
        #expect(finance.relevantHouses.contains(11))
        #expect(finance.significance(contactedPoint: "Saturn 9Ge12", anchorDescription: "Jupiter-Mars conjunction").contains("financial gain"))
    }

    @Test func natalRolesIncludePlanSpecificClassifiers() throws {
        let sample = PPTransitSamples.example7
        let horoscope = PPTransitSystem().horoscope(for: sample.birth)
        let natal = NatalDivisionalChart(horoscope: horoscope, chart: .navamsa)
        let domain = try #require(EventDomainRegistry.default.domain(for: .marriage))
        let labels = NatalRoles(chart: natal, eventDomain: domain).labels(for: .mars)
        #expect(labels.contains("7th lord"))
        #expect(labels.contains("maraka"))
        #expect(labels.contains("event-domain lord"))
    }

    @Test func reportPipelineAcceptsAdditionalContributor() {
        let result = ex7KnownAnchorResult()
        var order = AnalysisReportPipeline.default.sectionOrder
        order.append(.customTest)
        let pipeline = AnalysisReportPipeline(
            contributors: [DefaultAnalysisContributor(), CustomTestContributor()],
            sectionOrder: order
        )
        let markdown = PPTransitReport(result: result, options: PPTransitOptions(), pipeline: pipeline).markdown()
        #expect(markdown.contains("Custom Explanation"))
        #expect(markdown.contains("custom contributor was appended"))
    }

    @Test func yogaCatalogHasQueryBackedDefinitions() {
        let sample = PPTransitSamples.example7
        let horoscope = PPTransitSystem().horoscope(for: sample.birth)
        let natal = NatalDivisionalChart(horoscope: horoscope, chart: .navamsa)
        let catalog = YogaCatalog.default
        #expect(catalog.definitions.contains { $0.query != nil })
        let matches = YogaScanner(catalog: catalog).scan(natal)
        #expect(matches.allSatisfy { !$0.trace.isEmpty })
    }

    private func degree(sign: Int, d: Int, m: Int) -> Degree {
        Degree(Double(sign - 1) * 30.0 + Double(d) + Double(m) / 60.0)
    }

    private func degree(sign: Int, d: Int, m: Int, s: Int) -> Degree {
        Degree(Double(sign - 1) * 30.0 + Double(d) + Double(m) / 60.0 + Double(s) / 3_600.0)
    }

    private func ex7KnownAnchorResult() -> AnalysisResult {
        let sample = PPTransitSamples.example7
        let event = sample.events[0]
        let anchor = AnchorMoment(
            kind: .stationary,
            bodies: [.saturn],
            foundUT: 0,
            foundMoment: event.anchors[0].date,
            rasiLongitudes: [.saturn: degree(sign: 11, d: 7, m: 41, s: 33)]
        )
        var options = PPTransitOptions(includeStationaryAnchors: false, includeMutualAspectAnchors: false)
        options.vargas = [.navamsa]
        return PPTransitSystem(options: options).explain(
            title: sample.title,
            birth: sample.birth,
            eventMoment: event.eventMoment,
            eventType: event.eventType,
            varga: .navamsa,
            knownAnchors: [anchor]
        )
    }

    private func gandhiChartJSON() throws -> (planets: [String: [String: Any]], divisionals: [String: [String: [String: Any]]]) {
        let testFile = URL(fileURLWithPath: #filePath)
        let root = testFile
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let fixture = root.appendingPathComponent("tools/JHoraParityCheck/sample-data/Mahatma_Gandhi/chart.json")
        let data = try Data(contentsOf: fixture)
        let object = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        let planets = try #require(object["planets"] as? [String: [String: Any]])
        let divisionals = try #require(object["divisionals"] as? [String: [String: [String: Any]]])
        return (planets, divisionals)
    }

    private func assertJHoraCell(
        _ json: (planets: [String: [String: Any]], divisionals: [String: [String: [String: Any]]]),
        chartName: String,
        body: String,
        chart: DivisionalChart
    ) throws {
        let source = try #require(json.planets[body]?["longitude"] as? Double)
        let expected = try #require(json.divisionals[chartName]?[body]?["longitude"] as? Double)
        let actual = DivisionalLongitude(source: Degree(source), chart: chart).ecliptic.value
        // JHoraKit JSON stores source longitudes rounded to 4 decimals; D-24 can amplify
        // that source rounding to several arcseconds in the projected longitude.
        #expect(abs(signedArcseconds(actual - expected)) <= 30.0)
    }

    private func signedArcseconds(_ degrees: Double) -> Double {
        var delta = degrees.truncatingRemainder(dividingBy: 360.0)
        if delta > 180 { delta -= 360 }
        if delta < -180 { delta += 360 }
        return delta * 3600.0
    }
}

private extension ObservationCategory {
    static let customTest = ObservationCategory(rawValue: "customTest")
}

private struct CustomTestContributor: AnalysisContributor {
    let category: ObservationCategory = .customTest

    func observe(_ ctx: AnalysisContext) -> [any AnalysisObservation] {
        [
            TextAnalysisObservation(
                id: "custom.test",
                category: .customTest,
                title: "Custom Explanation",
                summary: "A custom contributor was appended without changing the analyzer.",
                confidence: .notApplicable
            ),
        ]
    }
}
