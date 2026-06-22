import Testing
@testable import Mastrology

@Suite("Traditional dasas through DasaSystem")
struct DasaSystemTraditionalTests {
    private static func chart() -> VedicChart {
        VedicChart(VedicCalc().generate(for: Moment(1979, 3, 9, 12, 55, 0, Places.defaultPlace)))
    }

    private static let traditionalOnlyIds: [DasaId] = [
        .narayanaSama,
        .nirayaanaShoola,
        .naisargikaRasi,
        .su,
        .naisargikaGrahaSP,
        .moola,
        .karakaKendradiGraha,
        .vimsottariAdvanced,
    ]

    private static let newNamesakeIds: [DasaId] = DasaId.addedNewly

    @Test("Every traditional-only dasa is reachable through DasaSystem")
    func everyTraditionalOnlyDasaIsReachable() throws {
        let chart = Self.chart()
        for id in Self.traditionalOnlyIds {
            let timeline = try chart.dasa(id)
            #expect(timeline.id == id)
            #expect(!timeline.entries.isEmpty, "\(id.id) produced no entries through DasaSystem")
            #expect(timeline.entries.allSatisfy { $0.parentDasa == id })
        }
    }

    @Test("DasaSystem output matches direct traditional construction")
    func dasaSystemMatchesDirectTraditionalConstruction() throws {
        let chart = Self.chart()
        let h = chart.horoscope

        try expectTimeline(chart.dasa(.narayanaSama), matches: NarayanaSamaDasa(h).MahaDasa())
        try expectTimeline(chart.dasa(.nirayaanaShoola), matches: NirayaanaShoolaDasa(h).MahaDasa())
        try expectTimeline(chart.dasa(.naisargikaRasi), matches: NaisargikaRasiDasa(h).MahaDasa())
        try expectTimeline(chart.dasa(.su), matches: SuDasa(h).MahaDasa())
        try expectTimeline(chart.dasa(.naisargikaGrahaSP), matches: NaisargikaGrahaDasaSP(h).MahaDasa())
        try expectTimeline(chart.dasa(.moola), matches: MoolaDasa(h).MahaDasa())
        try expectTimeline(chart.dasa(.karakaKendradiGraha), matches: KarakaKendradiGrahaDasa(h).MahaDasa())
        try expectTimeline(chart.dasa(.vimsottariAdvanced), matches: VimsottariDasaAdvanced(h).MahaDasa())
    }

    @Test("Traditional-only dasas emit the established period counts")
    func traditionalOnlyDasaPeriodCounts() throws {
        let chart = Self.chart()
        #expect(try chart.dasa(.narayanaSama).entries.count == 12)
        #expect(try chart.dasa(.nirayaanaShoola).entries.count == 12)
        #expect(try chart.dasa(.naisargikaRasi).entries.count == 12)
        #expect(try chart.dasa(.su).entries.count == 24)
        #expect(try chart.dasa(.naisargikaGrahaSP).entries.count == 27)
    }

    @Test("Traditional namesake engines are reachable through DasaSystem and match direct construction")
    func portedNamesakesAreReachableAndMatchDirectConstruction() throws {
        let chart = Self.chart()
        let h = chart.horoscope

        for id in Self.newNamesakeIds {
            let timeline = try chart.dasa(id)
            #expect(timeline.id == id)
            #expect(!timeline.entries.isEmpty, "\(id.id) produced no entries through DasaSystem")
            #expect(timeline.entries.allSatisfy { $0.parentDasa == id })
        }

        try expectTimeline(chart.dasa(.narayanaNew), matches: NarayanaDasaNew(h).MahaDasa())
        try expectTimeline(chart.dasa(.charaNew), matches: CharaDasa(h).MahaDasa())
        try expectTimeline(chart.dasa(.drigNew), matches: DrigDasa(h).MahaDasa())
        try expectTimeline(chart.dasa(.shoolaNew), matches: ShoolaDasa(h).MahaDasa())
        try expectTimeline(chart.dasa(.mandookaNew), matches: MandookaDasa(h).MahaDasa())
        try expectTimeline(chart.dasa(.navamsaNew), matches: NavamsaDasa(h).MahaDasa())
        try expectTimeline(chart.dasa(.trikonaNew), matches: TrikonaDasa(h).MahaDasa())
        try expectTimeline(chart.dasa(.lagnaKendradiNew), matches: LagnaKendradiDasa(h).MahaDasa())
        try expectTimeline(chart.dasa(.kalachakraNew), matches: KalachakraDasa(h).MahaDasa())
        try expectTimeline(chart.dasa(.sudarshanaChakraNew), matches: SudarshanaChakraDasa(h).MahaDasa())
        try expectTimeline(chart.dasa(.naisargikaGrahaNew), matches: NaisargikaGrahaDasaNew(h).MahaDasa())
    }

    private func expectTimeline(_ timeline: DasaTimeline, matches expected: [DasaEntry]) throws {
        #expect(timeline.entries.count == expected.count)
        for (actual, expected) in zip(timeline.entries, expected) {
            #expect(actual.lords == expected.lords)
            #expect(actual.startOffset == expected.startOffset)
            #expect(actual.durationYears == expected.durationYears)
            #expect(actual.level == expected.level)
        }
    }
}
