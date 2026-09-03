import Testing
@testable import Mastrology

@Suite("Tajaka helpers")
struct TajakaTests {
    @Test("Muntha uses years from ascendant")
    func munthaSign() {
        #expect(Tajaka.munthaSign(ascendantSign: 1, yearsFromBirth: 0) == 1)
        #expect(Tajaka.munthaSign(ascendantSign: 1, yearsFromBirth: 2) == 3)
        #expect(Tajaka.munthaSign(ascendantSign: 12, yearsFromBirth: 1) == 1)
    }

    @Test("Tajaka sign aspects match golden offsets")
    func signAspects() {
        #expect(Tajaka.beneficAspectSigns(from: 1) == [5, 9, 3, 11])
        #expect(Tajaka.maleficAspectSigns(from: 1) == [4, 10, 1, 7])
        #expect(Tajaka.neutralAspectSigns(from: 1) == [2, 12])
        #expect(Tajaka.aspectKind(from: 1, to: 5) == .benefic)
        #expect(Tajaka.aspectKind(from: 1, to: 4) == .malefic)
        #expect(Tajaka.aspectKind(from: 1, to: 2) == .neutral)
        #expect(Tajaka.aspectKind(from: 1, to: 6) == .none)
    }

    @Test("Tajaka pravesh charts expose row placements")
    func praveshCharts() throws {
        let context = VedicContext()
        let birth = Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace)

        let annual = try Tajaka.annualChart(from: birth, context: context)
        let varsha = try Tajaka.varshaPravesh(from: birth, context: context)
        #expect(annual.kind == .annual(years: 1))
        #expect(varsha.kind == annual.kind)
        #expect(annual.placements.count == 10)
        #expect(annual.sign(of: .lagna) != nil)

        let monthly = try Tajaka.monthlyChart(from: birth, years: 1, months: 2, context: context)
        let maasa = try Tajaka.maasaPravesh(from: birth, years: 1, months: 2, context: context)
        #expect(monthly.kind == .monthly(years: 1, months: 2))
        #expect(maasa.kind == monthly.kind)

        let sixtyHour = try Tajaka.sixtyHourChart(from: birth, years: 1, months: 1, count: 2, context: context)
        #expect(sixtyHour.kind == .sixtyHour(years: 1, months: 1, count: 2))

        let chart = VedicChart(VedicCalc().generate(for: birth))
        #expect(try chart.tajakaAnnualChart().placements.count == 10)
        #expect(try chart.tajakaVarshaPravesh().placements.count == 10)
        #expect(chart.tajakaMunthaSign(yearsFromBirth: 1) != nil)
    }

    @Test("Tajaka deeptamsa helpers match golden ranges")
    func deeptamsa() {
        #expect(Tajaka.deeptamsaRange(planet: 0, longitudeInSign: 10) == (-5.0...25.0))

        let placements = [
            Tajaka.Placement(graha: .sun, sign: .aries, longitudeInSign: 10),
            Tajaka.Placement(graha: .moon, sign: .aries, longitudeInSign: 11),
            Tajaka.Placement(graha: .mars, sign: .aries, longitudeInSign: 26),
            Tajaka.Placement(graha: .mercury, sign: .aries, longitudeInSign: 10),
            Tajaka.Placement(graha: .jupiter, sign: .aries, longitudeInSign: 18),
            Tajaka.Placement(graha: .rahu, sign: .aries, longitudeInSign: 10),
        ]

        let poorna = Tajaka.withinDeeptamsa(placements: placements, planet1: 0, planet2: 1)
        #expect(poorna.matches)
        #expect(poorna.type == .poorna)

        let bhavishya = Tajaka.withinDeeptamsa(placements: placements, planet1: 3, planet2: 4)
        #expect(bhavishya.matches)
        #expect(bhavishya.type == .bhavishya)

        let excluded = Tajaka.withinDeeptamsa(placements: placements, planet1: 0, planet2: 7)
        #expect(!excluded.matches)
        #expect(excluded.type == .none)
    }

    @Test("Tajaka lord candidates and selector use aspect stages")
    func lordCandidatesAndSelector() {
        let chart = Tajaka.Chart(
            kind: .annual(years: 2),
            moment: Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace),
            divisionalChart: .rasi,
            placements: [
                Tajaka.Placement(graha: .lagna, sign: .aries, longitudeInSign: 0),
                Tajaka.Placement(graha: .sun, sign: .leo, longitudeInSign: 0),
                Tajaka.Placement(graha: .moon, sign: .cancer, longitudeInSign: 0),
                Tajaka.Placement(graha: .mars, sign: .virgo, longitudeInSign: 0),
                Tajaka.Placement(graha: .mercury, sign: .taurus, longitudeInSign: 0),
            ]
        )

        let candidates = Tajaka.lordCandidates(
            chart: chart,
            natalLagnaSign: 1,
            yearsFromBirth: 2,
            nightTimeBirth: false
        )
        #expect(candidates == [0, 2, 3])
        #expect(Tajaka.lordOfChart(candidates: candidates, chart: chart) == 0)
    }

    @Test("Tajaka lord facades return planet ids")
    func lordFacades() throws {
        let chart = VedicChart(Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace))
        let lordOfYear = try chart.tajakaLordOfYear(yearsFromBirth: 1)
        let lordOfMonth = try chart.tajakaLordOfMonth(yearsFromBirth: 1, monthsFromBirth: 1)

        #expect(lordOfYear.map { (0...6).contains($0) } ?? false)
        #expect(lordOfMonth.map { (0...6).contains($0) } ?? false)
    }
}
