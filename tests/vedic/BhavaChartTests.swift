import Testing
@testable import Mastrology

@Suite("Bhava chart — house-cusp projection")
struct BhavaChartTests {
    @Test("Body is projected to the sign of its occupied house cusp")
    func bodyUsesOccupiedHouseCuspSign() {
        let moment = Moment(2000, 1, 1, 12, 0, 0, Places.defaultPlace)
        let house = ZodiacHouse(1, lower: Degree(30), upper: Degree(60))

        var horoscope = Horoscope(moment: moment, ctx: VedicContext())
        horoscope.houses = [house]

        var sun = VedicGraha(.sun, tropical: Position(longitude: 10), sidereal: Position(longitude: 10))
        sun.sidereal.set(house: house)
        horoscope.add(sun)

        let chart = VedicChart(horoscope)
        #expect(chart.bhavaSign(forHouse: 1) == 2)
        #expect(chart.bhavaSign(of: .sun) == 2)
        #expect(chart.bhavaChart()[.sun] == .taurus)
        #expect(BhavaChart(horoscope).sign(of: .sun) == .taurus)
    }
}
