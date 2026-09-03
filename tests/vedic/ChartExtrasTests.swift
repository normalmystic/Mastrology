import Testing
@testable import Mastrology

@Suite("Vedic chart extras")
struct ChartExtrasTests {
    @Test("Chart conditions classify grahas")
    func conditions() {
        let chart = VedicChart(Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace))
        let conditions = chart.conditions()
        let classified = Set(conditions.benefics + conditions.malefics)

        #expect(classified == Set([.sun, .moon, .mars, .mercury, .jupiter, .venus, .saturn, .rahu, .kethu]))
        #expect(conditions.combust.allSatisfy { [.moon, .mars, .mercury, .jupiter, .venus, .saturn].contains($0) })
        #expect(chart.speed(of: .jupiter) != nil)
        #expect(chart.retrogradeGrahas() == conditions.retrograde)
        #expect(chart.stationaryGrahas() == conditions.stationary)
        #expect(chart.grahaYuddhaPairs().count == conditions.grahaYuddhaPairs.count)
    }

    @Test("Ayanamsa registry and node mode options are surfaced")
    func ephemerisOptionSurfaces() {
        #expect(AyanamshaType.fromJHoraKey("TRUE_PUSHYA") == .TruePushya)
        #expect(AyanamshaType.fromJHoraKey("KP-SENTHIL") == .krishnamurti_new)
        #expect(AyanamshaType.supportedModes.contains { $0.type == .galacticEquatorFiorenza })

        let moment = Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace)
        let trueOptions = VedicCalculationOptions()
        trueOptions.bodies.lunarNodesPositionType = .True
        let meanOptions = VedicCalculationOptions()
        meanOptions.bodies.lunarNodesPositionType = .mean

        let trueNode = VedicChart(VedicCalc(options: trueOptions).generate(for: moment)).longitude(of: .rahu)
        let meanNode = VedicChart(VedicCalc(options: meanOptions).generate(for: moment)).longitude(of: .rahu)

        #expect(trueNode != nil)
        #expect(meanNode != nil)
        #expect(abs((trueNode?.value ?? 0) - (meanNode?.value ?? 0)) > 0.001)
    }

    @Test("Mixed and custom divisional charts are surfaced")
    func mixedAndCustomDivisionalCharts() {
        let chart = VedicChart(Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace))
        let mixed = chart.mixedDivisionalChart(first: .navamsa, second: .navamsa)
        let d81 = chart.divisionalChart(.navamsaNavamsa).asSignNumbers
        let custom = chart.customDivisionalChart(divisions: 9, baseSign: 1)

        #expect(mixed[.sun]?.rawValue == d81[.sun])
        #expect(custom.count == VedicChart.standardBodies.count)
        #expect(custom.values.allSatisfy { (1...12).contains($0.rawValue) })
    }

    @Test("Varga bala helpers return scores and qualifying charts")
    func vargaBalas() {
        let chart = VedicChart(Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace))
        let vimsopaka = chart.vimsopakaBala(.shadvarga)
        let vaiseshikamsa = chart.vaiseshikamsaBala(.sapthavarga)

        #expect(vimsopaka.count == 9)
        #expect(vaiseshikamsa.count == 9)
        #expect(vimsopaka[.sun].map { $0.score >= 0 } ?? false)
        #expect(vaiseshikamsa[.moon].map { $0.count >= 0 } ?? false)
    }

    @Test("All four JHora Varnada methods return a twelve-house map")
    func varnadaMethods() {
        let chart = VedicChart(Moment(2024, 1, 1, 12, 0, 0, Places.defaultPlace))

        for method in VarnadaMethod.allCases {
            let signs = chart.varnadaSigns(method: method)
            #expect(signs.count == 12)
            #expect(signs.values.allSatisfy { (1...12).contains($0.rawValue) })
            #expect(chart.varnadaSign(method: method, houseIndex: 1) == signs[1])
        }
    }
}
