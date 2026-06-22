import Testing
@testable import Mastrology

@Suite("Sudarshana Chakra — three-wheel chart")
struct SudarshanaChakraTests {

    private func gandhiChart() -> VedicChart {
 // Mahatma Gandhi, 1869-10-02 (used as a golden chart elsewhere).
        VedicChart(VedicCalc().generate(for: Moment(1869, 10, 2, 7, 11, 0, Places.defaultPlace)))
    }

    @Test("Each wheel's 1st house is its reference body's sign")
    func referenceSignsMatchBodies() {
        let chart = gandhiChart()
        let chakra = chart.sudarshanaChakra()

        #expect(chakra.firstHouseSign(of: .lagna) == chart.sign(of: .lagna))
        #expect(chakra.firstHouseSign(of: .chandra) == chart.sign(of: .moon))
        #expect(chakra.firstHouseSign(of: .surya) == chart.sign(of: .sun))
    }

    @Test("Reference body sits in the 1st house of its own wheel")
    func referenceBodyIsInFirstHouse() {
        let chakra = gandhiChart().sudarshanaChakra()
        #expect(chakra.house(of: .lagna, in: .lagna) == 1)
        #expect(chakra.house(of: .moon, in: .chandra) == 1)
        #expect(chakra.house(of: .sun, in: .surya) == 1)
    }

    @Test("House <-> sign numbering round-trips for every wheel")
    func houseSignRoundTrips() {
        let chakra = gandhiChart().sudarshanaChakra()
        for wheel in SudarshanaChakra.Wheel.allCases {
            for house in 1...12 {
                let sign = chakra.sign(forHouse: house, in: wheel)
                #expect(sign != nil)
                #expect(chakra.house(ofSign: sign!, in: wheel) == house)
            }
        }
    }

    @Test("All standard bodies appear in exactly one sign across the chakra")
    func occupantsCoverAllStandardBodies() {
        let chart = gandhiChart()
        let chakra = chart.sudarshanaChakra()

        for id in VedicChart.standardBodies {
            guard let expected = chart.sign(of: id) else { continue }
            #expect(chakra.sign(of: id) == expected)
            #expect(chakra.grahas(inSign: expected).contains(id))
 // The graha must also surface in the matching house of every wheel.
            for wheel in SudarshanaChakra.Wheel.allCases {
                let house = chakra.house(ofSign: expected, in: wheel)!
                #expect(chakra.grahas(inHouse: house, in: wheel).contains(id))
            }
        }
    }
}
